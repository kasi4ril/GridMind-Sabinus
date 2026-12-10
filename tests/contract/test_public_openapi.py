"""Check the public contract and the boundary cases a caller must handle."""

import json
from collections.abc import Iterator
from pathlib import Path
from typing import Any

import pytest
import yaml
from jsonschema import Draft202012Validator, FormatChecker
from openapi_spec_validator import OpenAPIV31SpecValidator, validate
from referencing import Registry, Resource
from referencing.jsonschema import DRAFT202012

ROOT = Path(__file__).resolve().parents[2]
OPENAPI = ROOT / "api" / "openapi.yaml"
INSTALLATION_SCHEMA = ROOT / "contracts" / "site-installation" / "v1" / "schema.json"
API = "/api/v1"
PROBES = {"/healthz", "/readyz", "/health/live", "/health/ready"}
SITE_ID = "00000000-0000-4000-8000-000000000001"


@pytest.fixture(scope="module")
def contract() -> dict[str, Any]:
    """Read the same document that operators and Go handler authors review."""
    return yaml.safe_load(OPENAPI.read_text(encoding="utf-8"))


@pytest.fixture(scope="module")
def schema_registry(contract: dict[str, Any]) -> Registry[Any]:
    """Resolve public schema examples locally, including the installation schema."""
    installation = json.loads(INSTALLATION_SCHEMA.read_text(encoding="utf-8"))
    return Registry().with_resources(
        [
            (
                OPENAPI.as_uri(),
                Resource.from_contents(contract, default_specification=DRAFT202012),
            ),
            (INSTALLATION_SCHEMA.as_uri(), Resource.from_contents(installation)),
        ]
    )


def _references(node: object) -> Iterator[str]:
    """Find declared references before passing the contract to a URI resolver."""
    if isinstance(node, dict):
        if "$ref" in node:
            yield node["$ref"]
        for value in node.values():
            yield from _references(value)
    elif isinstance(node, list):
        for value in node:
            yield from _references(value)


def _schema(registry: Registry[Any], name: str) -> Draft202012Validator:
    return Draft202012Validator(
        {"$ref": f"{OPENAPI.as_uri()}#/components/schemas/{name}"},
        registry=registry,
        format_checker=FormatChecker(),
    )


def test_openapi_is_valid_with_only_local_references(contract: dict[str, Any]) -> None:
    """Validate the OpenAPI 3.1 structure using only local schema references."""
    assert contract["openapi"] == "3.1.0"
    assert {ref for ref in _references(contract) if not ref.startswith("#")} == {
        "../contracts/site-installation/v1/schema.json"
    }
    validate(contract, base_uri=OPENAPI.as_uri(), cls=OpenAPIV31SpecValidator)


def test_approved_operations_are_documented(contract: dict[str, Any]) -> None:
    """Keep the operation inventory aligned with plan sections 10.5 and 23.12.9."""
    version = "/sites/{site_id}/configuration/versions"
    expected_api = {
        "/state": {"get"},
        "/sites": {"get", "post"},
        "/sites/{site_id}": {"get", "patch"},
        "/sites/{site_id}/assets": {"get"},
        "/sites/{site_id}/configuration": {"get"},
        version: {"get", "post"},
        f"{version}/{{version_id}}": {"put"},
        f"{version}/{{version_id}}/validate": {"post"},
        f"{version}/{{version_id}}/submit": {"post"},
        f"{version}/{{version_id}}/approve": {"post"},
        f"{version}/{{version_id}}/activate": {"post"},
        "/admin/sites/{site_id}/configuration": {"patch"},
        "/admin/users": {"get"},
        "/admin/users/{user_id}/roles": {"patch"},
        "/simulation/start": {"post"},
        "/simulation/pause": {"post"},
        "/simulation/step": {"post"},
        "/simulation/reset": {"post"},
        "/simulation/scenarios": {"post"},
        "/dispatch/current": {"get"},
        "/dispatch/history": {"get"},
        "/stream": {"get"},
        "/approvals": {"get"},
        "/approvals/{approval_id}/approve": {"post"},
        "/approvals/{approval_id}/reject": {"post"},
        "/knowledge/collections": {"get"},
        "/knowledge/documents": {"get", "post"},
        "/knowledge/documents/{document_id}": {"get"},
        "/knowledge/documents/{document_id}/approve": {"post"},
        "/knowledge/documents/{document_id}/reprocess": {"post"},
        "/knowledge/search": {"post"},
        "/copilot/ask": {"post"},
    }
    expected = {path: {"get"} for path in PROBES}
    expected.update({f"{API}{path}": methods for path, methods in expected_api.items()})
    assert {
        path: set(methods) for path, methods in contract["paths"].items()
    } == expected


def test_permissions_are_declared_on_every_operational_route(
    contract: dict[str, Any],
) -> None:
    """Check public probes and application permissions on operational routes."""
    permissions = {
        "telemetry:read",
        "simulation:read",
        "simulation:control",
        "dispatch:read",
        "approval:read",
        "approval:decide",
        "knowledge:read",
        "knowledge:upload",
        "knowledge:approve",
        "admin:users",
        "admin:configuration",
    }
    assert contract["x-authentication-required"] is True
    for path, methods in contract["paths"].items():
        for operation in methods.values():
            if path in PROBES:
                assert operation["x-authentication-required"] is False
                assert operation["security"] == []
                continue
            required = operation["x-required-permissions"]
            assert required and set(required) <= permissions, path
            assert operation.get("x-authentication-required", True) is True, path
            assert operation.get("security") != [], path
            assert {"401", "403"} <= operation["responses"].keys(), path


@pytest.mark.parametrize(
    ("path", "permission"),
    [
        ("/simulation/step", "simulation:control"),
        ("/approvals/{approval_id}/approve", "approval:decide"),
        ("/approvals/{approval_id}/reject", "approval:decide"),
        (
            "/sites/{site_id}/configuration/versions/{version_id}/activate",
            "admin:configuration",
        ),
        ("/knowledge/documents/{document_id}/approve", "knowledge:approve"),
    ],
)
def test_action_contract_records_permission_and_retry_key(
    contract: dict[str, Any], path: str, permission: str
) -> None:
    """A retry must identify the action and must satisfy the same authorisation."""
    operation = contract["paths"][f"{API}{path}"]["post"]
    assert operation["x-required-permissions"] == [permission]
    assert {"$ref": "#/components/parameters/IdempotencyKey"} in operation["parameters"]
    assert "409" in operation["responses"]
    key = contract["components"]["parameters"]["IdempotencyKey"]
    assert (key["in"], key["name"], key["required"]) == (
        "header",
        "Idempotency-Key",
        True,
    )


ERROR_RESPONSES = {
    "400": (
        "InvalidRequest",
        {"INVALID_REQUEST", "VALIDATION_ERROR", "INVALID_IDEMPOTENCY_KEY"},
    ),
    "401": ("Unauthenticated", {"UNAUTHENTICATED"}),
    "403": ("Forbidden", {"FORBIDDEN"}),
    "404": ("NotFound", {"NOT_FOUND"}),
    "409": (
        "Conflict",
        {"STATE_CONFLICT", "IDEMPOTENCY_CONFLICT", "IDEMPOTENCY_IN_PROGRESS"},
    ),
    "413": ("BodyTooLarge", {"BODY_TOO_LARGE"}),
    "415": ("UnsupportedMediaType", {"UNSUPPORTED_MEDIA_TYPE"}),
    "429": ("TooManyRequests", {"RATE_LIMITED"}),
    "500": ("InternalError", {"INTERNAL_ERROR"}),
    "502": ("BadGateway", {"INVALID_DEPENDENCY_RESPONSE"}),
    "503": ("Unavailable", {"SERVICE_UNAVAILABLE"}),
    "504": ("GatewayTimeout", {"DEPENDENCY_TIMEOUT"}),
}
RETRY_AFTER_STATUSES = {"409", "429", "503"}


def test_operational_routes_publish_shared_error_responses(
    contract: dict[str, Any],
) -> None:
    """All operational routes use the declared JSON response for each failure."""
    for path, methods in contract["paths"].items():
        if path in PROBES:
            continue
        for operation in methods.values():
            responses = operation["responses"]
            assert {"401", "403", "429", "500", "503"} <= responses.keys(), path
            if operation.get("parameters") or "requestBody" in operation:
                assert "400" in responses, path
            if "requestBody" in operation:
                assert {"413", "415"} <= responses.keys(), path
            if operation["operationId"] in {"searchKnowledge", "askCopilot"}:
                assert {"502", "504"} <= responses.keys(), path

            key = {"$ref": "#/components/parameters/IdempotencyKey"}
            if key in operation.get("parameters", []):
                assert "409" in responses, path

            for status, response in responses.items():
                if status.startswith(("4", "5")):
                    name, _ = ERROR_RESPONSES[status]
                    assert response == {"$ref": f"#/components/responses/{name}"}


@pytest.mark.parametrize("status", ERROR_RESPONSES)
def test_public_error_code_matches_its_http_response(
    contract: dict[str, Any], schema_registry: Registry[Any], status: str
) -> None:
    """A status-specific code and the HTTP attempt ID identify each failure."""
    name, codes = ERROR_RESPONSES[status]
    response = contract["components"]["responses"][name]
    headers = {"X-Request-ID": {"$ref": "#/components/headers/RequestId"}}
    if status in RETRY_AFTER_STATUSES:
        headers["Retry-After"] = {"$ref": "#/components/headers/RetryAfter"}
    assert response["headers"] == headers
    assert contract["components"]["headers"]["RequestId"]["required"] is True

    response_uri = f"{OPENAPI.as_uri()}#/components/responses/{name}"
    validator = Draft202012Validator(
        {"$ref": f"{response_uri}/content/application~1json/schema"},
        registry=schema_registry,
    )
    for code in codes:
        validator.validate(
            {"success": False, "error": {"code": code, "message": "Request failed."}}
        )

    mismatched_code = "STATE_CONFLICT" if status == "400" else "VALIDATION_ERROR"
    assert not validator.is_valid(
        {
            "success": False,
            "error": {"code": mismatched_code, "message": "Request failed."},
        }
    )


def test_public_error_body_has_only_safe_fields(
    schema_registry: Registry[Any],
) -> None:
    """Structured validation failures keep the existing Go envelope shape."""
    validator = _schema(schema_registry, "ErrorResponse")
    detail = {"field": "site_id", "message": "A site ID is required."}
    error = {
        "code": "VALIDATION_ERROR",
        "message": "One or more fields failed validation",
        "details": [detail],
    }
    envelope = {"success": False, "error": error}
    validator.validate(envelope)
    assert not validator.is_valid(envelope | {"success": True})
    assert not validator.is_valid(envelope | {"data": {}})
    assert not validator.is_valid(envelope | {"error": error | {"cause": "diagnostic"}})
    assert not validator.is_valid(envelope | {"error": error | {"message": "  "}})
    assert not validator.is_valid(
        envelope | {"error": error | {"details": [detail | {"value": "raw input"}]}}
    )


def test_retry_after_is_optional_whole_seconds(contract: dict[str, Any]) -> None:
    """A server can provide a minimum wait when it knows the retry delay."""
    retry_after = contract["components"]["headers"]["RetryAfter"]
    assert not retry_after.get("required", False)
    validator = Draft202012Validator(retry_after["schema"])
    validator.validate(0)
    validator.validate(10)
    assert not validator.is_valid(-1)
    assert not validator.is_valid(1.5)


def test_idempotency_key_accepts_one_bounded_ascii_token(
    contract: dict[str, Any],
) -> None:
    """Syntax keeps empty, joined or unsafe header values out of the retry scope."""
    key = contract["components"]["parameters"]["IdempotencyKey"]
    validator = Draft202012Validator(key["schema"])
    for value in (SITE_ID, "Retry_1.a~-", "a" * 128):
        validator.validate(value)
    for value in ("", " ", "a b", "a,b", "a\n", "café", "a" * 129, 15):
        assert not validator.is_valid(value)


def test_state_cursor_and_stream_reconnect_contract(
    contract: dict[str, Any], schema_registry: Registry[Any]
) -> None:
    """A client can open the stream even before the site has produced observations."""
    stream = contract["paths"][f"{API}/stream"]["get"]
    assert {"$ref": "#/components/parameters/After"} in stream["parameters"]
    assert {"$ref": "#/components/parameters/LastEventId"} in stream["parameters"]
    parameters = contract["components"]["parameters"]
    for name in ("After", "LastEventId"):
        # The handler must be able to recover malformed cursors after authorisation.
        assert parameters[name]["schema"] == {"type": "string"}
    responses = contract["components"]["responses"]
    content = responses["SiteEventStream"]["content"]
    assert set(content) == {"text/event-stream"}
    assert content["text/event-stream"]["schema"] == {"type": "string"}
    assert content["text/event-stream"]["x-sse-data-schema"] == {
        "$ref": "#/components/schemas/SiteStreamMessage"
    }

    state = {
        "site": {
            "id": SITE_ID,
            "site_code": "CONTRACT-TEST",
            "display_name": "Contract test installation",
            "country_code": "NG",
            "timezone": "Africa/Lagos",
            "currency_code": "NGN",
            "environment": "SIMULATION_ONLY",
        },
        "event_cursor": f"{SITE_ID}:0",
        "simulation": None,
        "telemetry": None,
        "forecast": None,
    }
    validator = _schema(schema_registry, "SiteState")
    validator.validate(state)
    assert not validator.is_valid(state | {"event_cursor": None})


@pytest.mark.parametrize(
    "sequence", ["0", "1", "9007199254740993", "9223372036854775807"]
)
def test_state_replay_cursor_preserves_bigint(
    schema_registry: Registry[Any], sequence: str
) -> None:
    """Snapshot cursors carry the full range of per-site sequences as text."""
    _schema(schema_registry, "EventCursor").validate(f"{SITE_ID}:{sequence}")


@pytest.mark.parametrize(
    "cursor",
    [
        "5",
        "unscoped:5",
        f"{SITE_ID}:-1",
        f"{SITE_ID}:00",
        f"{SITE_ID}:1e3",
        f"{SITE_ID}:92233720368547758070",
        f"{SITE_ID}:1\n",
    ],
)
def test_issued_replay_cursor_has_canonical_syntax(
    schema_registry: Registry[Any], cursor: str
) -> None:
    """The state endpoint only issues a UUID followed by canonical decimal text."""
    assert not _schema(schema_registry, "EventCursor").is_valid(cursor)


@pytest.fixture(scope="module")
def sse_examples(contract: dict[str, Any]) -> dict[str, str]:
    """Read the actual stream examples from the public response contract."""
    content = contract["components"]["responses"]["SiteEventStream"]["content"]
    return {
        name: example["value"]
        for name, example in content["text/event-stream"]["examples"].items()
    }


def _decode_example_frame(frame: str) -> tuple[dict[str, str], dict[str, Any]]:
    """Join SSE data lines so the examples can be checked as decoded JSON."""
    assert frame.endswith("\n\n")
    fields: dict[str, str] = {}
    data: list[str] = []
    for line in frame.removesuffix("\n\n").splitlines():
        name, value = line.split(": ", 1)
        if name == "data":
            data.append(value)
        else:
            assert name not in fields
            fields[name] = value
    return fields, json.loads("\n".join(data))


@pytest.fixture(scope="module")
def site_event(sse_examples: dict[str, str]) -> dict[str, Any]:
    """Supply a valid durable event as the basis for payload and rejection cases."""
    return _decode_example_frame(sse_examples["replayedStep"])[1]


def test_sse_examples_preserve_cursor_and_frame_reset(
    schema_registry: Registry[Any], sse_examples: dict[str, str]
) -> None:
    """A durable frame has a matching ID and the final reset consumes no sequence."""
    validator = _schema(schema_registry, "SiteStreamMessage")
    fields, event = _decode_example_frame(sse_examples["replayedStep"])
    validator.validate(event)
    assert fields == {
        "id": f"{event['site_id']}:{event['event_seq']}",
        "event": event["event_type"],
    }
    _schema(schema_registry, "EventCursor").validate(fields["id"])

    fields, reset = _decode_example_frame(sse_examples["resetRequired"])
    validator.validate(reset)
    assert fields == {"event": "stream.reset_required"}
    assert reset["event_type"] == fields["event"]
    assert reset["site_id"] == event["site_id"]
    assert reset["reason"] == "CURSOR_EXPIRED"
    validator.validate(reset | {"reason": "INVALID_CURSOR"})
    assert not validator.is_valid(reset | {"event_seq": event["event_seq"]})
    assert not validator.is_valid(reset | {"event_cursor": f"{SITE_ID}:0"})


@pytest.mark.parametrize(
    ("event_type", "aggregate_type", "payload", "permissions"),
    [
        (
            "simulation.run.updated",
            "SIMULATION_RUN",
            {"status": "PAUSED"},
            {"simulation:read"},
        ),
        (
            "simulation.step.completed",
            "SIMULATION_RUN",
            {"step_index": 0, "telemetry_snapshot_id": SITE_ID},
            {"simulation:read"},
        ),
        (
            "telemetry.snapshot.created",
            "TELEMETRY_SNAPSHOT",
            {"quality_status": "GOOD", "synthetic": True},
            {"telemetry:read"},
        ),
        (
            "forecast.run.completed",
            "FORECAST_RUN",
            {"input_snapshot_id": SITE_ID},
            {"telemetry:read", "simulation:read"},
        ),
        (
            "dispatch.plan.created",
            "DISPATCH_PLAN",
            {"plan_status": "CANDIDATE", "safety_status": "NOT_CHECKED"},
            {"dispatch:read"},
        ),
        (
            "dispatch.plan.updated",
            "DISPATCH_PLAN",
            {"plan_status": "VALIDATED", "safety_status": "PASSED"},
            {"dispatch:read"},
        ),
        (
            "approval.pending",
            "APPROVAL",
            {"dispatch_plan_id": SITE_ID, "status": "PENDING"},
            {"approval:read"},
        ),
        (
            "approval.updated",
            "APPROVAL",
            {"dispatch_plan_id": SITE_ID, "status": "APPROVED"},
            {"approval:read"},
        ),
        (
            "alarm.created",
            "ALARM",
            {"code": "GRID_OUTAGE", "severity": "WARNING"},
            {"telemetry:read", "simulation:read"},
        ),
    ],
)
def test_event_types_require_matching_payload_and_resource_permissions(
    contract: dict[str, Any],
    schema_registry: Registry[Any],
    site_event: dict[str, Any],
    event_type: str,
    aggregate_type: str,
    payload: dict[str, Any],
    permissions: set[str],
) -> None:
    """Each event uses its own resource type, compact values and permission codes."""
    event = site_event | {
        "event_type": event_type,
        "aggregate_type": aggregate_type,
        "payload": payload,
    }
    validator = _schema(schema_registry, "SiteEvent")
    validator.validate(event)
    assert not validator.is_valid(event | {"aggregate_type": "SITE"})
    assert not validator.is_valid(event | {"payload": {}})
    assert not validator.is_valid(event | {"payload": payload | {"details": "extra"}})

    branches = contract["components"]["schemas"]["SiteEvent"]["oneOf"]
    (branch,) = (
        branch
        for branch in branches
        if Draft202012Validator(branch["properties"]["event_type"]).is_valid(event_type)
    )
    assert set(branch["x-required-permissions"]) == permissions


@pytest.mark.parametrize(
    "override",
    [
        pytest.param({"event_type": "simulation.unknown"}, id="unknown-event-type"),
        pytest.param({"schema_version": 2}, id="unknown-payload-version"),
        pytest.param({"event_seq": 1}, id="number-can-lose-precision"),
        pytest.param({"event_seq": "0"}, id="zero-is-only-a-cursor"),
        pytest.param({"event_seq": "01"}, id="canonical-decimal"),
        pytest.param({"event_seq": "1\n"}, id="newline-in-sequence"),
        pytest.param({"occurred_at": "2026-01-15T09:15:00+01:00"}, id="utc-time"),
        pytest.param({"trace_id": "client-trace"}, id="go-issued-trace-id"),
    ],
)
def test_durable_event_envelope_rejects_invalid_fields(
    schema_registry: Registry[Any], site_event: dict[str, Any], override: dict[str, Any]
) -> None:
    """Validate the version, sequence and clock rules of an outbox event."""
    assert not _schema(schema_registry, "SiteStreamMessage").is_valid(
        site_event | override
    )


@pytest.mark.parametrize(
    ("event_type", "status"),
    [
        ("approval.pending", "APPROVED"),
        ("approval.updated", "PENDING"),
        ("approval.updated", "REVALIDATED"),
    ],
)
def test_approval_event_only_reports_the_matching_persisted_state(
    schema_registry: Registry[Any],
    site_event: dict[str, Any],
    event_type: str,
    status: str,
) -> None:
    """The approval stream uses the same lifecycle as the REST approval model."""
    event = site_event | {
        "event_type": event_type,
        "aggregate_type": "APPROVAL",
        "payload": {"dispatch_plan_id": SITE_ID, "status": status},
    }
    assert not _schema(schema_registry, "SiteEvent").is_valid(event)


@pytest.mark.parametrize(
    "server_metadata",
    [
        {"status": "ACTIVE"},
        {"site_configuration_version_id": SITE_ID},
        {"configuration_hash": "a" * 64},
        {"readiness": "READY_FOR_SIMULATION"},
    ],
)
def test_draft_body_cannot_claim_server_metadata(
    schema_registry: Registry[Any], server_metadata: dict[str, str]
) -> None:
    """The draft overlay accepts the blank template and protects Go-owned state."""
    template = yaml.safe_load(
        (ROOT / "config" / "site-installation.template.yaml").read_text(
            encoding="utf-8"
        )
    )
    validator = _schema(schema_registry, "DraftConfigurationDocument")
    validator.validate(template)
    assert not validator.is_valid(template | server_metadata)


def test_dispatch_interval_enforces_battery_modes_and_units(
    schema_registry: Registry[Any],
) -> None:
    """Published intervals respect physical sign conventions and the SoC range."""
    step = {
        "step_index": 0,
        "target_time": "2026-01-01T12:00:00Z",
        "solar_used_kw": 2,
        "solar_curtailed_kw": 0,
        "grid_import_kw": 0,
        "diesel_kw": 0,
        "battery_charge_kw": 1,
        "battery_discharge_kw": 0,
        "noncritical_shed_kw": 0,
        "soc_start_pct": 20,
        "soc_end_pct": 21,
    }
    validator = _schema(schema_registry, "DispatchStep")
    validator.validate(step)
    assert not validator.is_valid(step | {"battery_discharge_kw": 1})
    assert not validator.is_valid(step | {"soc_end_pct": 101})
    assert not validator.is_valid(step | {"grid_import_kw": -1})


def test_approval_revalidation_stays_in_the_audit_history(
    schema_registry: Registry[Any],
) -> None:
    """Revalidation is auditable evidence outside the persisted approval state enum."""
    approval = {
        "id": SITE_ID,
        "dispatch_plan_id": SITE_ID,
        "telemetry_snapshot_id": SITE_ID,
        "site_configuration_version_id": SITE_ID,
        "configuration_hash": "a" * 64,
        "plan_version": 1,
        "action_type": "SIMULATED_GENERATOR_START",
        "reason": "The test action requires an operator decision.",
        "expected_impact": {"critical_energy_not_served_kwh": 0},
        "status": "APPROVED",
        "requested_at": "2026-01-01T12:00:00Z",
        "expires_at": "2026-01-01T12:15:00Z",
    }
    validator = _schema(schema_registry, "Approval")
    validator.validate(approval)
    assert not validator.is_valid(approval | {"status": "REVALIDATED"})
    assert not validator.is_valid(
        approval | {"expected_impact": {"expected_operating_cost": 1}}
    )


def test_t01_probe_payloads_fit_the_contract(schema_registry: Registry[Any]) -> None:
    """Preserve the actual JSON emitted by the accepted T01 probe handlers."""
    _schema(schema_registry, "Liveness").validate(
        {"status": "ok", "service": "gridmind-api"}
    )
    _schema(schema_registry, "FoundationReadiness").validate(
        {"status": "ready", "service": "gridmind-api"}
    )
