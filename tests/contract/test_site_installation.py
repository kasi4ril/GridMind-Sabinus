"""Verify the v1 installation schema and canonical JSON fixture bytes."""

from hashlib import sha256
from pathlib import Path
from typing import Any

import pytest
import yaml
from jsonschema import Draft202012Validator, FormatChecker
from referencing import Registry

from scripts.validate_configs import (
    BLANK,
    PRESET,
    SCHEMA,
    FixtureError,
    canonical_json_bytes,
    decode_json_document,
)

ROOT = Path(__file__).resolve().parents[2]
FIXTURE_PATH = ROOT / "contracts/site-installation/v1/fixtures/canonical-json.json"
FIXTURES = decode_json_document(FIXTURE_PATH.read_text(encoding="utf-8"))


@pytest.fixture(scope="module")
def validator() -> Draft202012Validator:
    """Load the same versioned installation schema that OpenAPI references."""
    schema = decode_json_document((ROOT / SCHEMA).read_text(encoding="utf-8"))
    Draft202012Validator.check_schema(schema)
    return Draft202012Validator(
        schema, format_checker=FormatChecker(), registry=Registry()
    )


def test_fixture_index_targets_the_approved_version(
    validator: Draft202012Validator,
) -> None:
    """Bind the portable hash vectors to the schema and both approved YAML files."""
    assert FIXTURES["schema_id"] == validator.schema["$id"]
    assert (
        FIXTURES["schema_version"]
        == validator.schema["properties"]["schema_version"]["const"]
    )
    profiles = {
        case["source_path"]: case["sha256"] for case in FIXTURES["approved_profiles"]
    }
    assert set(profiles) == {BLANK, PRESET}
    manifest = decode_json_document(
        (ROOT / "docs/validation/T01_FIXTURE_MANIFEST.json").read_text(encoding="utf-8")
    )
    assert profiles[PRESET] == manifest["canonical_profile_json_sha256"]


@pytest.mark.parametrize(
    "case", FIXTURES["approved_profiles"], ids=lambda case: case["name"]
)
def test_approved_profile_digest(
    validator: Draft202012Validator, case: dict[str, Any]
) -> None:
    """Validate the imported document and reproduce its expected UTF-8 digest."""
    source = ROOT / case["source_path"]
    document = yaml.safe_load(source.read_text(encoding="utf-8"))
    validator.validate(document)
    canonical = canonical_json_bytes(document)
    assert len(canonical) == case["byte_length"]
    assert sha256(canonical).hexdigest() == case["sha256"]
    assert (
        canonical_json_bytes(decode_json_document(canonical.decode("utf-8")))
        == canonical
    )


@pytest.mark.parametrize(
    "case", FIXTURES["json_documents"], ids=lambda case: case["name"]
)
def test_canonical_json_vectors(case: dict[str, str]) -> None:
    """Check the exact bytes before testing their hash for cross-language parity."""
    document = decode_json_document(case["input_json"])
    result = canonical_json_bytes(document)
    assert result == case["canonical_json"].encode("utf-8")
    assert sha256(result).hexdigest() == case["sha256"]


@pytest.mark.parametrize(
    "case", FIXTURES["rejected_json"], ids=lambda case: case["name"]
)
def test_noncanonical_inputs_are_rejected(case: dict[str, str]) -> None:
    """Reject ambiguous input before it can acquire a configuration hash."""
    with pytest.raises(ValueError):
        canonical_json_bytes(decode_json_document(case["input_json"]))


@pytest.mark.parametrize(
    ("document", "error"),
    [
        ({"operating_policy": {1: None}}, "string names"),
        ({"operating_policy": {"samples": (1, 2)}}, "only JSON values"),
    ],
)
def test_yaml_values_cannot_be_coerced_by_the_encoder(
    document: dict[str, Any], error: str
) -> None:
    """A richer parsed value cannot silently acquire a different JSON type."""
    with pytest.raises(FixtureError, match=error):
        canonical_json_bytes(document)


def test_installation_schema_rejects_another_version(
    validator: Draft202012Validator,
) -> None:
    """A consumer must select the matching schema for the requested version."""
    template = yaml.safe_load((ROOT / BLANK).read_text(encoding="utf-8"))
    error = next(validator.iter_errors(template | {"schema_version": "2.0"}))
    assert list(error.path) == ["schema_version"]


def test_installation_schema_rejects_negative_import_capacity(
    validator: Draft202012Validator,
) -> None:
    """The import limit in kW must be nonnegative when a site supplies it."""
    template = yaml.safe_load((ROOT / BLANK).read_text(encoding="utf-8"))
    template["utility_connection"]["import_capacity_kw"] = -1
    error = next(validator.iter_errors(template))
    assert list(error.path) == ["utility_connection", "import_capacity_kw"]
