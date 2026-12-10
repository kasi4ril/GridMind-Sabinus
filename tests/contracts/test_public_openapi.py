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


def test_state_cursor_and_stream_reconnect_contract(
    contract: dict[str, Any], schema_registry: Registry[Any]
) -> None:
    """A client can open the stream even before the site has produced observations."""
    stream = contract["paths"][f"{API}/stream"]["get"]
    assert {"$ref": "#/components/parameters/After"} in stream["parameters"]
    assert {"$ref": "#/components/parameters/LastEventId"} in stream["parameters"]
    responses = contract["components"]["responses"]
    assert set(responses["SiteEventStream"]["content"]) == {"text/event-stream"}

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
