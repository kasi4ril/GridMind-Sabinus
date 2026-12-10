"""Run the same versioned JSON contract fixtures as the Go suite."""

from pathlib import Path
from typing import Any

import pytest
import yaml
from jsonschema import Draft202012Validator, FormatChecker, ValidationError
from referencing import Registry, Resource
from referencing.jsonschema import DRAFT202012

from scripts.validate_configs import SCHEMA, decode_json_document

ROOT = Path(__file__).resolve().parents[2]
COMPUTE = ROOT / "contracts/python-compute/v1"
MANIFEST = ROOT / "contracts/fixtures/v1/cases.json"
FIXTURES = decode_json_document(MANIFEST.read_text(encoding="utf-8"))
EXAMPLES = decode_json_document(
    (COMPUTE / "fixtures/examples.json").read_text(encoding="utf-8")
)


@pytest.fixture(scope="module")
def local_registry() -> Registry[Any]:
    """Resolve relative references and declared IDs from the checkout."""
    paths = [
        ROOT / "api/openapi.yaml",
        ROOT / SCHEMA,
        *sorted(COMPUTE.glob("*.schema.json")),
    ]
    resources = []
    for path in paths:
        text = path.read_text(encoding="utf-8")
        document = (
            yaml.safe_load(text)
            if path.suffix == ".yaml"
            else decode_json_document(text)
        )
        resource = Resource.from_contents(document, default_specification=DRAFT202012)
        resources.append((path.as_uri(), resource))
        if "$id" in document:
            resources.append((document["$id"], resource))
    return Registry().with_resources(resources)


def fixture_instance(case: dict[str, Any]) -> Any:
    """Select the base value and replace complete object members where specified."""
    assert ("payload" in case) != ("example" in case)
    if "payload" in case:
        value = FIXTURES["payloads"][case["payload"]]
    else:
        operation, direction = case["example"]
        value = EXAMPLES[operation][direction]
    if overrides := case.get("overrides"):
        assert isinstance(value, dict)
        return value | overrides
    return value


@pytest.mark.parametrize("case", FIXTURES["cases"], ids=lambda case: case["name"])
def test_contract_fixture_parity(
    case: dict[str, Any], local_registry: Registry[Any]
) -> None:
    """Require the declared decision from the authoritative schema."""
    assert isinstance(case["valid"], bool)
    path, marker, fragment = case["schema"].partition("#")
    uri = (ROOT / path).as_uri() + marker + fragment
    validator = Draft202012Validator(
        {"$ref": uri}, registry=local_registry, format_checker=FormatChecker()
    )
    instance = fixture_instance(case)
    if case["valid"]:
        validator.validate(instance)
    else:
        with pytest.raises(ValidationError):
            validator.validate(instance)
