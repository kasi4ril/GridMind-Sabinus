"""Validate private compute wire examples and the schema-enforced boundaries."""

from collections.abc import Iterator
from copy import deepcopy
from itertools import product
from pathlib import Path
from typing import Any

import pytest
from jsonschema import Draft202012Validator, FormatChecker, ValidationError
from referencing import Registry, Resource

from scripts.validate_configs import SCHEMA, decode_json_document

ROOT = Path(__file__).resolve().parents[2]
CONTRACT = ROOT / "contracts/python-compute/v1"
OPERATIONS = (
    "forecast-predict",
    "optimization-solve",
    "rag-ingest",
    "rag-retrieve",
    "copilot-answer",
)
DIRECTIONS = ("request", "response")
EXAMPLES = decode_json_document(
    (CONTRACT / "fixtures/examples.json").read_text(encoding="utf-8")
)
OMIT = object()


@pytest.fixture(scope="module")
def schemas() -> dict[str, Any]:
    """Load the versioned compute schemas and their approved installation dependency."""
    paths = sorted(CONTRACT.glob("*.schema.json")) + [ROOT / SCHEMA]
    return {
        path.name: decode_json_document(path.read_text(encoding="utf-8"))
        for path in paths
    }


@pytest.fixture(scope="module")
def registry(schemas: dict[str, Any]) -> Registry:
    """Resolve schema IDs from the checkout for offline validation."""
    return Registry().with_resources(
        (schema["$id"], Resource.from_contents(schema)) for schema in schemas.values()
    )


@pytest.fixture(scope="module")
def validators(
    schemas: dict[str, Any], registry: Registry
) -> dict[tuple[str, str], Draft202012Validator]:
    """Build strict validators for the two message directions of each operation."""
    return {
        (operation, direction): Draft202012Validator(
            schemas[f"{operation}.{direction}.schema.json"],
            registry=registry,
            format_checker=FormatChecker(),
        )
        for operation, direction in product(OPERATIONS, DIRECTIONS)
    }


def schema_references(node: object) -> Iterator[str]:
    """Yield reference targets, including those used only in optional branches."""
    if isinstance(node, dict):
        if "$ref" in node:
            yield node["$ref"]
        for member in node.values():
            yield from schema_references(member)
    elif isinstance(node, list):
        for member in node:
            yield from schema_references(member)


def test_schemas_are_draft_2020_12_and_references_resolve(
    schemas: dict[str, Any], registry: Registry
) -> None:
    """Require a unique ID for every schema and resolve each reference locally."""
    assert len(registry) == len(schemas)
    for schema in schemas.values():
        assert schema["$schema"] == Draft202012Validator.META_SCHEMA["$id"]
        Draft202012Validator.check_schema(schema)
        resolver = registry.resolver(base_uri=schema["$id"])
        for reference in schema_references(schema):
            assert resolver.lookup(reference).contents


@pytest.mark.parametrize(
    ("operation", "direction"), tuple(product(OPERATIONS, DIRECTIONS))
)
def test_reference_payloads(
    validators: dict[tuple[str, str], Draft202012Validator],
    operation: str,
    direction: str,
) -> None:
    """Validate a complete, synthetic request and response for each private route."""
    validators[operation, direction].validate(EXAMPLES[operation][direction])


@pytest.mark.parametrize("operation", OPERATIONS)
def test_compute_outcome_echoes_go_workflow_identifiers(
    validators: dict[tuple[str, str], Draft202012Validator], operation: str
) -> None:
    """Private outcomes retain the immutable request UUID and workflow trace UUID."""
    example = EXAMPLES[operation]
    for field in ("contract_version", "request_id", "correlation_id"):
        assert example["request"][field] == example["response"][field]
    for direction in DIRECTIONS:
        invalid = example[direction] | {"correlation_id": "unverified-client-text"}
        assert not validators[operation, direction].is_valid(invalid)


PRIVATE_HTTP_ERRORS = {
    "INVALID_REQUEST": (400, False),
    "VALIDATION_ERROR": (400, False),
    "UNAUTHENTICATED": (401, False),
    "FORBIDDEN": (403, False),
    "REQUEST_ID_CONFLICT": (409, False),
    "BODY_TOO_LARGE": (413, False),
    "UNSUPPORTED_MEDIA_TYPE": (415, False),
    "RATE_LIMITED": (429, True),
    "INTERNAL_ERROR": (500, False),
    "SERVICE_UNAVAILABLE": (503, True),
    "DEADLINE_EXCEEDED": (504, False),
}


def test_private_http_error_codes_and_retry_eligibility(
    schemas: dict[str, Any], registry: Registry
) -> None:
    """Check private status mappings and limit retries to transient refusals."""
    schema = schemas["transport-error.schema.json"]
    codes = schema["properties"]["error"]["properties"]["code"]["oneOf"]
    assert len(codes) == len(PRIVATE_HTTP_ERRORS)
    assert {
        code["const"]: (code["x-http-status"], code.get("x-retryable", False))
        for code in codes
    } == PRIVATE_HTTP_ERRORS

    validator = Draft202012Validator(schema, registry=registry)
    for code in PRIVATE_HTTP_ERRORS:
        validator.validate(
            {
                "contract_version": "v1",
                "error": {"code": code, "message": "Call failed."},
            }
        )


def test_private_http_error_rejects_untrusted_fields_and_compute_outcomes(
    schemas: dict[str, Any], registry: Registry
) -> None:
    """Transport rejection stands alone even when a request cannot be decoded."""
    validator = Draft202012Validator(
        schemas["transport-error.schema.json"], registry=registry
    )
    error = {"code": "INVALID_REQUEST", "message": "Invalid request identifiers."}
    payload = {"contract_version": "v1", "error": error}
    validator.validate(payload)
    assert not validator.is_valid(payload | {"contract_version": "v2"})
    assert not validator.is_valid(payload | {"request_id": "unverified-client-text"})
    assert not validator.is_valid(payload | {"result": {}})
    assert not validator.is_valid(payload | {"error": error | {"stack": "diagnostic"}})
    assert not validator.is_valid(payload | {"error": error | {"code": "INFEASIBLE"}})


@pytest.mark.parametrize("operation", OPERATIONS)
def test_structured_service_error(
    validators: dict[tuple[str, str], Draft202012Validator], operation: str
) -> None:
    """An accepted call can fail with correlation and a sanitised error."""
    payload = deepcopy(EXAMPLES[operation]["response"])
    payload.update(
        status="ERROR",
        error={"code": "COMPUTE_FAILED", "message": "The computation failed."},
    )
    if operation == "optimization-solve":
        del payload["candidate"]
        del payload["achieved_relative_gap"]
        payload["diagnostics"] = [payload["error"]]
    else:
        del payload["result"]
    validators[operation, "response"].validate(payload)

    del payload["error"]
    with pytest.raises(ValidationError):
        validators[operation, "response"].validate(payload)


def test_pv_forecast(
    validators: dict[tuple[str, str], Draft202012Validator],
) -> None:
    """The AC PV target carries an inverter limit and can carry exogenous weather."""
    request = deepcopy(EXAMPLES["forecast-predict"]["request"])
    request.update(
        target_code="PV_AVAILABLE_KW",
        pv_inputs={
            "inverter_limit_ac_kw": 20,
            "array_capacity_dc_kw": 25,
            "system_loss_fraction": 0.1,
        },
        weather_inputs=[
            {
                "forecast_time": request["horizon"]["horizon_start"],
                "weather": {"irradiance_w_m2": 400, "air_temperature_celsius": 24},
            }
        ],
    )
    validators["forecast-predict", "request"].validate(request)

    request["target_code"] = "FACILITY_DEMAND_KW"
    with pytest.raises(ValidationError):
        validators["forecast-predict", "request"].validate(request)


@pytest.mark.parametrize("status", ["OPTIMAL", "FEASIBLE_LIMIT"])
def test_solver_statuses_with_candidate(
    validators: dict[tuple[str, str], Draft202012Validator], status: str
) -> None:
    """Each feasible status requires a candidate and permits an omitted gap."""
    payload = deepcopy(EXAMPLES["optimization-solve"]["response"])
    payload["status"] = status
    del payload["achieved_relative_gap"]
    validators["optimization-solve", "response"].validate(payload)

    del payload["candidate"]
    with pytest.raises(ValidationError):
        validators["optimization-solve", "response"].validate(payload)


@pytest.mark.parametrize(
    "status", ["INFEASIBLE", "UNBOUNDED", "TIME_LIMIT_NO_SOLUTION"]
)
def test_solver_statuses_without_candidate(
    validators: dict[tuple[str, str], Draft202012Validator], status: str
) -> None:
    """Non-solution outcomes require diagnostic data and exclude dispatch records."""
    payload = deepcopy(EXAMPLES["optimization-solve"]["response"])
    payload["status"] = status
    candidate = payload.pop("candidate")
    del payload["achieved_relative_gap"]
    payload["diagnostics"] = [{"code": status, "message": "No candidate was returned."}]
    validators["optimization-solve", "response"].validate(payload)

    invalid_payloads = (
        payload | {"candidate": candidate},
        payload | {"diagnostics": []},
    )
    for invalid in invalid_payloads:
        with pytest.raises(ValidationError):
            validators["optimization-solve", "response"].validate(invalid)


def test_technical_solve_without_economics(
    validators: dict[tuple[str, str], Draft202012Validator],
) -> None:
    """Technical runs represent missing or unused economic inputs explicitly."""
    request = deepcopy(EXAMPLES["optimization-solve"]["request"])
    request["economics"] = None
    validators["optimization-solve", "request"].validate(request)


@pytest.mark.parametrize("status", ["OCR_REQUIRED", "INCOMPLETE_EXTRACTION"])
def test_ingestion_review_of_incomplete_extraction(
    validators: dict[tuple[str, str], Draft202012Validator], status: str
) -> None:
    """An unresolved extraction reports review issues without staged evidence."""
    payload = deepcopy(EXAMPLES["rag-ingest"]["response"])
    result = payload["result"]
    chunks = result.pop("chunks")
    result["extraction_status"] = status
    result["issues"] = [
        {"code": status, "message": "A source page requires manual review."}
    ]
    validators["rag-ingest", "response"].validate(payload)

    result["chunks"] = chunks
    with pytest.raises(ValidationError):
        validators["rag-ingest", "response"].validate(payload)


def test_retrieval_with_no_evidence(
    validators: dict[tuple[str, str], Draft202012Validator],
) -> None:
    """An empty search result is a valid completed retrieval."""
    payload = deepcopy(EXAMPLES["rag-retrieve"]["response"])
    payload["result"]["matches"] = []
    validators["rag-retrieve", "response"].validate(payload)


def test_copilot_abstains(
    validators: dict[tuple[str, str], Draft202012Validator],
) -> None:
    """An intentional abstention has evidence status and a safe explanation."""
    payload = deepcopy(EXAMPLES["copilot-answer"]["response"])
    payload["result"].update(
        answer=None,
        evidence_status="INSUFFICIENT_EVIDENCE",
        citations=[],
        limitations=["The supplied sources do not establish a value."],
    )
    validators["copilot-answer", "response"].validate(payload)


@pytest.mark.parametrize(
    ("operation", "direction", "path", "value"),
    [
        pytest.param(
            "forecast-predict", "request", ("contract_version",), "v2", id="version"
        ),
        pytest.param(
            "forecast-predict",
            "request",
            ("request_id",),
            "not-a-uuid",
            id="request-id",
        ),
        pytest.param(
            "forecast-predict", "request", ("deadline_at",), OMIT, id="deadline"
        ),
        pytest.param(
            "forecast-predict",
            "request",
            ("deadline_at",),
            "2026-01-15T08:00:00+01:00",
            id="utc-required",
        ),
        pytest.param(
            "forecast-predict",
            "request",
            ("input", "source_time"),
            "2026-02-30T08:00:00Z",
            id="impossible-calendar-date",
        ),
        pytest.param(
            "forecast-predict",
            "request",
            ("input", "configuration_schema_version"),
            "2.0",
            id="installation-version",
        ),
        pytest.param(
            "forecast-predict",
            "request",
            ("target_code",),
            "PV_AVAILABLE_KW",
            id="pv-target-requires-pv-inputs",
        ),
        pytest.param(
            "forecast-predict",
            "response",
            ("result", "input", "synthetic"),
            OMIT,
            id="synthetic-provenance",
        ),
        pytest.param(
            "forecast-predict",
            "response",
            ("result", "points", 1, "uncertainty", "upper_bound_kw"),
            OMIT,
            id="paired-uncertainty",
        ),
        pytest.param(
            "forecast-predict",
            "response",
            ("result", "points", 0, "predicted_value_kw"),
            -1,
            id="negative-prediction",
        ),
        pytest.param(
            "optimization-solve",
            "request",
            ("input", "input_snapshot_hash"),
            "bad-digest",
            id="snapshot-hash",
        ),
        pytest.param(
            "optimization-solve",
            "request",
            ("horizon", "interval_hours"),
            0,
            id="interval-hours",
        ),
        pytest.param(
            "optimization-solve",
            "request",
            ("solver", "acceptable_relative_gap"),
            5,
            id="requested-gap-is-fraction",
        ),
        pytest.param(
            "optimization-solve",
            "request",
            ("load_groups", 0, "shed_allowed"),
            True,
            id="critical-load-shedding",
        ),
        pytest.param(
            "optimization-solve",
            "request",
            ("intervals", 1, "grid", 0, "import_limit_kw"),
            10,
            id="grid-outage",
        ),
        pytest.param(
            "optimization-solve",
            "request",
            ("assets", "generators", 0, "initial_state_duration_hours"),
            OMIT,
            id="generator-min-up-state",
        ),
        pytest.param(
            "optimization-solve",
            "request",
            ("assets", "batteries", 0, "charge_efficiency"),
            95,
            id="battery-efficiency-is-fraction",
        ),
        pytest.param(
            "optimization-solve",
            "request",
            ("economics", "grid_tariffs", 0, "effective_from"),
            OMIT,
            id="tariff-effectivity",
        ),
        pytest.param(
            "optimization-solve",
            "response",
            ("candidate", "steps", 0, "batteries", 0, "discharge_kw"),
            1,
            id="simultaneous-charge-and-discharge",
        ),
        pytest.param(
            "optimization-solve",
            "response",
            ("candidate", "steps", 0, "generators", 0, "output_kw"),
            5,
            id="generator-off-with-output",
        ),
        pytest.param(
            "optimization-solve",
            "response",
            ("candidate", "steps", 1, "batteries", 0, "soc_end_pct"),
            105,
            id="soc-range",
        ),
        pytest.param(
            "optimization-solve",
            "response",
            ("candidate", "approved"),
            True,
            id="solver-cannot-approve",
        ),
        pytest.param(
            "rag-ingest",
            "request",
            ("source", "storage_key"),
            "https://example.invalid/example.pdf",
            id="storage-key-cannot-be-url",
        ),
        pytest.param(
            "rag-ingest",
            "request",
            ("embedding", "dimensions"),
            0,
            id="embedding-space",
        ),
        pytest.param(
            "rag-ingest",
            "response",
            ("result", "chunks", 0, "location", "page_end"),
            OMIT,
            id="complete-page-range",
        ),
        pytest.param(
            "rag-ingest",
            "response",
            ("result", "approval_status"),
            "APPROVED",
            id="ingestion-cannot-approve",
        ),
        pytest.param(
            "rag-retrieve", "request", ("collections",), [], id="scoped-retrieval"
        ),
        pytest.param(
            "rag-retrieve",
            "request",
            ("collections", 0, "collection_slug"),
            "other",
            id="collection-slug",
        ),
        pytest.param(
            "rag-retrieve",
            "request",
            ("max_context_tokens",),
            0,
            id="retrieval-token-budget",
        ),
        pytest.param(
            "rag-retrieve",
            "response",
            ("result", "matches", 0, "approved_at"),
            OMIT,
            id="approval-provenance",
        ),
        pytest.param(
            "copilot-answer",
            "request",
            ("operational_context", "facts", 0, "unit_code"),
            OMIT,
            id="operational-fact-has-units",
        ),
        pytest.param(
            "copilot-answer",
            "request",
            ("tools",),
            ["approve_dispatch"],
            id="copilot-has-no-action-tools",
        ),
        pytest.param(
            "copilot-answer",
            "response",
            ("result", "citations"),
            [],
            id="answer-requires-citations",
        ),
        pytest.param(
            "copilot-answer",
            "response",
            ("result", "evidence_status"),
            "INSUFFICIENT_EVIDENCE",
            id="insufficient-evidence-requires-abstention",
        ),
        pytest.param(
            "copilot-answer",
            "response",
            ("result", "citations", 1, "page_start"),
            9,
            id="copilot-cannot-assign-citation-metadata",
        ),
    ],
)
def test_reject_invalid_payload(
    validators: dict[tuple[str, str], Draft202012Validator],
    operation: str,
    direction: str,
    path: tuple[str | int, ...],
    value: object,
) -> None:
    """Change one member in a known valid message and require schema rejection."""
    payload = deepcopy(EXAMPLES[operation][direction])
    parent = payload
    for segment in path[:-1]:
        parent = parent[segment]
    member = path[-1]
    if value is OMIT:
        del parent[member]
    else:
        parent[member] = value
    with pytest.raises(ValidationError):
        validators[operation, direction].validate(payload)
