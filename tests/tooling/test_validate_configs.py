"""Check the offline installation fixture validator and representative failures."""

import json
from pathlib import Path
from typing import Any

import pytest
import yaml

from scripts.validate_configs import (
    BLANK,
    LIBRARY,
    PRESET,
    FixtureError,
    validate,
    validate_blank,
    validate_equipment,
    validate_profiles,
)

ROOT = Path(__file__).resolve().parents[2]


@pytest.fixture
def abuja() -> tuple[dict[str, Any], dict[str, Any]]:
    """Load independent copies of the preset and profile data."""
    profile = yaml.safe_load((ROOT / PRESET).read_text(encoding="utf-8"))
    library = json.loads((ROOT / LIBRARY).read_text(encoding="utf-8"))
    return profile, library


def test_canonical_fixtures() -> None:
    """The checked-in artifacts and engineering assumptions agree."""
    validate(ROOT)


def test_blank_rejects_site_values() -> None:
    """A blank template cannot inherit a site identity from a preset."""
    template = yaml.safe_load((ROOT / BLANK).read_text(encoding="utf-8"))
    template["site"]["site_code"] = "DEMO-SITE"
    with pytest.raises(FixtureError, match="site-specific values"):
        validate_blank(template)


def test_missing_solar_profile_is_rejected(
    abuja: tuple[dict[str, Any], dict[str, Any]],
) -> None:
    """Alternative profile IDs also need entries in the local library."""
    site, library = abuja
    site["simulation_profile"]["alternative_solar_profile_ids"].append("missing")
    with pytest.raises(FixtureError, match="Solar profile references"):
        validate_profiles(site, library, validate_equipment(site))


def test_incomplete_series_is_rejected(
    abuja: tuple[dict[str, Any], dict[str, Any]],
) -> None:
    """An incomplete day must fail before energy integration."""
    site, library = abuja
    profile_id = site["simulation_profile"]["demand_profile_id"]
    library["load_profiles"][profile_id]["hourly_total_kw"].pop()
    with pytest.raises(FixtureError, match="power samples"):
        validate_profiles(site, library, validate_equipment(site))


def test_invalid_generator_rating_is_rejected(
    abuja: tuple[dict[str, Any], dict[str, Any]],
) -> None:
    """Generator real power must account for power factor."""
    site, _ = abuja
    generator = next(
        asset for asset in site["assets"] if asset["asset_type"] == "DIESEL_GENERATOR"
    )
    generator["ratings"]["rated_real_power_kw"] = generator["ratings"][
        "rated_apparent_power_kva"
    ]
    with pytest.raises(FixtureError, match="Generator rated kW"):
        validate_equipment(site)
