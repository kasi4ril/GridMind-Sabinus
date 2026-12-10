"""Validate the T00 installation fixtures and their canonical JSON hashes.

These checks cover seed-file integrity and engineering consistency. The Go
configuration service owns validation and activation of runtime site versions.
"""

import hashlib
import json
import sys
from math import fsum, isclose, isfinite
from pathlib import Path
from statistics import fmean
from typing import Any, Never

import yaml
from jsonschema import Draft202012Validator, FormatChecker
from jsonschema.exceptions import SchemaError
from referencing import Registry

SCHEMA = "contracts/site-installation/v1/schema.json"
BLANK = "config/site-installation.template.yaml"
PRESET = "config/presets/abuja-synthetic-demo.yaml"
LIBRARY = "data/synthetic_profiles/abuja_commercial_v1.json"
CANONICAL_IMPORTS = {
    "site_installation_configuration.schema.json": SCHEMA,
    "T00_installation_profile_template_v1.0.yaml": BLANK,
    "T00_abuja_synthetic_site_profile_v1.1.yaml": PRESET,
    "T00_abuja_synthetic_profiles_v1.0.json": LIBRARY,
    "T00_abuja_synthetic_profile_decision_record_v1.1.md": (
        "docs/decisions/T00_abuja_synthetic_profile_decision_record_v1.1.md"
    ),
    "T00_abuja_profile_validation_v1.1.md": (
        "docs/validation/T00_abuja_profile_validation_v1.1.md"
    ),
}
Document = dict[str, Any]


class FixtureError(ValueError):
    """An approved configuration fixture failed an integrity check."""


def require(condition: bool, message: str) -> None:
    """Reject a failed fixture invariant with a diagnostic for maintainers."""
    if not condition:
        raise FixtureError(message)


def _unique_members(pairs: list[tuple[str, Any]]) -> Document:
    """Stop duplicate members before the decoder can discard an earlier value."""
    document: Document = {}
    for key, value in pairs:
        require(key not in document, "Duplicate JSON object member")
        document[key] = value
    return document


def _reject_constant(token: str) -> Never:
    raise FixtureError(f"Non-finite JSON constant: {token}")


def decode_json_document(text: str) -> Document:
    """Decode a JSON object with unique names and distinct numeric kinds.

    Integer tokens retain exact integer values. Fraction and exponent tokens
    use Python binary64 floats, with finite values enforced during encoding.
    """
    document = json.loads(
        text, object_pairs_hook=_unique_members, parse_constant=_reject_constant
    )
    require(isinstance(document, dict), "The JSON document must contain an object")
    return document


def _check_json_value(value: object) -> None:
    """Reject richer YAML values before the JSON encoder can coerce them."""
    if value is None or isinstance(value, str | bool | int | float):
        return
    if isinstance(value, list):
        for item in value:
            _check_json_value(item)
        return
    if isinstance(value, dict):
        for key, member in value.items():
            require(isinstance(key, str), "JSON object members require string names")
            _check_json_value(member)
        return
    raise FixtureError("Canonical JSON accepts only JSON values")


def canonical_json_bytes(document: Document) -> bytes:
    """Encode the supplied object using the T00 digest representation.

    Compact UTF-8 and sorted keys remove formatting differences. Preserving
    integer and float representations reproduces the approved seed digest.
    """
    _check_json_value(document)
    return json.dumps(
        document,
        allow_nan=False,
        ensure_ascii=False,
        sort_keys=True,
        separators=(",", ":"),
    ).encode("utf-8")


def validate_blank(template: Document) -> None:
    """Check that the blank seed contains only generic commissioning defaults."""
    for collection in (
        "assets",
        "load_groups",
        "tariff_schedules",
        "fuel_price_schedules",
    ):
        require(template[collection] == [], f"Blank template contains {collection}")
    for group, allowed in (
        ("site", {"country_code", "environment"}),
        ("utility_connection", {"evidence_refs"}),
        ("operating_policy", {"provenance"}),
        (
            "simulation_profile",
            {
                "data_mode",
                "time_step_minutes",
                "forecast_horizon_minutes",
                "scenario_parameters",
                "synthetic_data_label_required",
            },
        ),
    ):
        require(
            all(
                value is None
                for key, value in template[group].items()
                if key not in allowed
            ),
            f"Blank template contains site-specific values in {group}",
        )
    require(
        template["simulation_profile"]["scenario_parameters"] == {}
        and template["utility_connection"]["evidence_refs"] == []
        and template["operating_policy"]["provenance"] == {}
        and template["provenance_registry"] == [],
        "Blank template contains scenario or installation evidence",
    )


def validate_equipment(site: Document) -> float:
    """Check the synthetic equipment assumptions and return the PV AC limit in kW."""
    assets = {asset["asset_type"]: asset for asset in site["assets"]}
    require(
        all(
            asset["specification_status"] == "DESIGN_ASSUMPTION"
            for asset in site["assets"]
        ),
        "Every demo asset must be labelled as a design assumption",
    )
    pv_dc_kwp = assets["PV_ARRAY"]["ratings"]["dc_capacity_kwp"]
    inverter = assets["PV_INVERTER"]
    pv_ac_kw = inverter["ratings"]["rated_real_power_kw"]
    require(
        0 < pv_dc_kwp and 0 < pv_ac_kw == inverter["parameters"]["max_ac_output_kw"],
        "PV ratings must be positive and the inverter rating must match the AC limit",
    )
    require(
        assets["PV_ARRAY"]["parameters"]["pv_profile_output_basis"]
        == "NET_AC_AT_PV_INVERTER_OUTPUT"
        and inverter["parameters"]["inverter_efficiency_embedded_in_pv_profile"]
        is True,
        "PV profiles already include inverter losses and must be interpreted as net AC",
    )
    generator = assets["DIESEL_GENERATOR"]["ratings"]
    require(
        0 < generator["power_factor"] <= 1
        and isclose(
            generator["rated_apparent_power_kva"] * generator["power_factor"],
            generator["rated_real_power_kw"],
        ),
        "Generator rated kW must equal rated kVA multiplied by power factor",
    )
    battery = assets["BATTERY"]["parameters"]
    require(
        0 < battery["charge_efficiency"] <= 1
        and 0 < battery["discharge_efficiency"] <= 1
        and isclose(
            battery["charge_efficiency"] * battery["discharge_efficiency"],
            battery["derived_round_trip_efficiency"],
        ),
        "Battery round-trip efficiency must equal charge times discharge efficiency",
    )
    policy = site["operating_policy"]
    minimum = policy["battery_min_soc_pct"]
    maximum = policy["battery_max_soc_pct"]
    require(
        0 <= minimum < maximum <= 100
        and minimum <= policy["initial_battery_soc_pct"] <= maximum
        and minimum <= policy["battery_reserve_soc_pct"] <= maximum,
        "Initial and reserve battery SoC must lie within the configured percent bounds",
    )
    transfer = assets["OTHER"]["parameters"]
    require(
        transfer["function"] == "SIMULATION_ONLY_SOURCE_TRANSFER_AND_COORDINATION"
        and transfer["transfer_time_seconds"] is None
        and transfer["real_protection_logic_modelled"] is False,
        "The simulated transfer controller cannot declare physical protection settings",
    )
    return float(pv_ac_kw)


def samples(values: list[float], count: int, label: str) -> list[float]:
    """Return a complete day of finite, nonnegative AC mean-power samples in kW."""
    require(
        isinstance(values, list)
        and len(values) == count
        and all(
            type(value) in (int, float) and isfinite(value) and value >= 0
            for value in values
        ),
        f"{label} must have {count} finite, nonnegative power samples",
    )
    return values


def validate_loads(
    site: Document, library: Document, count: int, interval_hours: float
) -> None:
    """Check coincidence, daily kWh and hourly load-group reconciliation."""
    simulation = site["simulation_profile"]
    scenario = simulation["scenario_parameters"]
    groups = {group["load_code"]: group for group in site["load_groups"]}
    load_profiles = library["load_profiles"]
    require(
        {simulation["demand_profile_id"], simulation["weekend_demand_profile_id"]}
        == load_profiles.keys(),
        "Weekday and weekend demand references must match the library",
    )
    critical_peak = fsum(
        group["peak_demand_kw"] for group in groups.values() if group["critical"]
    )
    other_peak = fsum(
        group["peak_demand_kw"] for group in groups.values() if not group["critical"]
    )
    require(
        isclose(critical_peak, scenario["critical_peak_kw"])
        and isclose(other_peak, scenario["noncritical_peak_kw"])
        and isclose(critical_peak + other_peak, scenario["demand_weekday_peak_kw"]),
        "Coincident group peaks must match the configured critical and facility peaks",
    )
    for day, reference in (
        ("weekday", simulation["demand_profile_id"]),
        ("weekend", simulation["weekend_demand_profile_id"]),
    ):
        profile = load_profiles[reference]
        totals = samples(profile["hourly_total_kw"], count, reference)
        critical = samples(
            profile["hourly_critical_kw"], count, f"{reference} critical"
        )
        other = samples(
            profile["hourly_noncritical_kw"], count, f"{reference} noncritical"
        )
        require(
            isclose(max(totals), profile["peak_total_kw"])
            and isclose(max(critical), profile["critical_peak_kw"])
            and isclose(max(other), profile["noncritical_peak_kw"])
            and isclose(fsum(totals) * interval_hours, profile["daily_energy_kwh"]),
            f"{reference} must match its declared peaks and daily energy in kWh",
        )
        if day == "weekday":
            require(
                isclose(max(totals), critical_peak + other_peak)
                and isclose(
                    profile["daily_energy_kwh"],
                    scenario["demand_weekday_daily_energy_kwh"],
                ),
                "Weekday demand must match the configured peak kW and daily kWh",
            )
        require(
            profile["hourly_group_kw"].keys() == groups.keys(),
            f"{reference} load groups differ",
        )
        group_series = []
        for code, group in groups.items():
            profile_id = group["profile_id"]
            require(
                profile_id in library["load_group_profiles"],
                f"Missing load profile for {code}",
            )
            group_profile = library["load_group_profiles"][profile_id]
            series = samples(
                group_profile[f"{day}_hourly_mean_kw"], count, group["profile_id"]
            )
            require(
                group_profile["load_code"] == code
                and series == profile["hourly_group_kw"][code],
                f"{reference} samples do not match the referenced profile for {code}",
            )
            if day == "weekday":
                require(
                    round(fmean(series), 2) == group["average_demand_kw"],
                    f"Weekday mean kW does not match the configured average for {code}",
                )
            group_series.append(series)
        for index, total in enumerate(totals):
            # The group values and total are rounded independently to 0.001 kW.
            rounding_kw = (len(group_series) + 1) * 0.0005
            require(
                isclose(critical[index] + other[index], total, abs_tol=0.001)
                and isclose(
                    fsum(series[index] for series in group_series),
                    total,
                    abs_tol=rounding_kw,
                ),
                f"{reference} group power does not balance at sample {index}",
            )


def validate_profiles(site: Document, library: Document, pv_ac_kw: float) -> None:
    """Check the library identity, reference targets, sampling and net AC solar data."""
    simulation = site["simulation_profile"]
    scenario = simulation["scenario_parameters"]
    require(
        library["site_code"] == site["site"]["site_code"]
        and library["timezone"] == site["site"]["timezone"]
        and library["data_classification"] == "SYNTHETIC_NOT_MEASURED"
        and scenario["profile_data_file"] == LIBRARY,
        "The forecast input library must match the synthetic site and its time zone",
    )
    require(
        simulation["weather_profile_id"] is None,
        "Independent weather series is unavailable",
    )
    grid_profiles = library["grid_outage_profiles"]
    require(
        site["utility_connection"]["outage_profile_id"]
        == scenario["grid_outage_profile_id"]
        and scenario["grid_outage_profile_id"] in grid_profiles
        and scenario["stress_grid_outage_profile_id"] in grid_profiles,
        "Baseline and stress grid outage references must resolve",
    )
    sampling = library["sampling"]
    minutes = sampling["source_resolution_minutes"]
    require(
        type(minutes) is int
        and minutes > 0
        and (24 * 60) % minutes == 0
        and sampling["target_simulation_resolution_minutes"]
        == simulation["time_step_minutes"]
        and sampling["power_unit"] == "kW"
        and sampling["energy_unit"] == "kWh",
        "The profile must use complete daily kW samples and the configured timestep",
    )
    count = (24 * 60) // minutes
    interval_hours = minutes / 60
    validate_loads(site, library, count, interval_hours)
    solar_profiles = library["solar_profiles"]
    pv_ids = [
        simulation["solar_profile_id"],
        *simulation["alternative_solar_profile_ids"],
    ]
    require(
        set(pv_ids) == solar_profiles.keys(),
        "Solar profile references must match the library",
    )
    for profile_id in pv_ids:
        profile = solar_profiles[profile_id]
        power_kw = samples(profile["hourly_mean_pv_kw_ac"], count, profile_id)
        energy_kwh = fsum(power_kw) * interval_hours
        require(
            profile["basis"] == "SYNTHETIC_NET_AC_PROFILE"
            and max(power_kw) <= pv_ac_kw
            and isclose(max(power_kw), profile["peak_hourly_mean_kw_ac"])
            and isclose(energy_kwh, profile["calculated_daily_energy_kwh"])
            and isclose(energy_kwh, profile["daily_energy_target_kwh"])
            and isclose(
                energy_kwh,
                scenario["daily_pv_energy_targets_kwh"][
                    profile["season_archetype"].lower()
                ],
            ),
            f"{profile_id} AC power must meet the inverter limit and daily kWh",
        )


def validate(root: Path) -> None:
    """Validate the six approved imports and their structural and numeric invariants."""
    manifest = decode_json_document(
        (root / "docs/validation/T01_FIXTURE_MANIFEST.json").read_text(encoding="utf-8")
    )
    hashes = {entry["source"]: entry["sha256"] for entry in manifest["artifacts"]}
    require(
        hashes.keys() == CANONICAL_IMPORTS.keys(), "Unexpected fixture manifest entries"
    )
    for source, path in CANONICAL_IMPORTS.items():
        checksum = hashlib.sha256((root / path).read_bytes()).hexdigest()
        require(
            checksum == hashes[source],
            f"SHA-256 differs from the approved import for {path}",
        )

    schema = decode_json_document((root / SCHEMA).read_text(encoding="utf-8"))
    try:
        Draft202012Validator.check_schema(schema)
    except SchemaError as error:
        raise FixtureError("The canonical installation schema is invalid") from error
    # An empty registry prevents remote reference downloads during validation.
    validator = Draft202012Validator(
        schema, format_checker=FormatChecker(), registry=Registry()
    )
    template, site = (
        yaml.safe_load((root / name).read_text(encoding="utf-8"))
        for name in (BLANK, PRESET)
    )
    for path, document in ((BLANK, template), (PRESET, site)):
        error = next(validator.iter_errors(document), None)
        if error is not None:
            raise FixtureError(f"{path} does not match its schema at {error.json_path}")

    require(
        hashlib.sha256(canonical_json_bytes(site)).hexdigest()
        == manifest["canonical_profile_json_sha256"],
        "Canonical JSON SHA-256 differs from the approved Abuja preset",
    )
    validate_blank(template)
    require(
        site["site"]["environment"] == "SIMULATION_ONLY"
        and site["status"] == site["approval_status"] == "APPROVED"
        and site["simulation_profile"]["synthetic_data_label_required"] is True
        and all(
            site.get(field) is None
            for field in (
                "readiness",
                "profile_id",
                "site_configuration_version_id",
                "configuration_hash",
            )
        ),
        "The Abuja fixture must remain an approved synthetic seed awaiting activation",
    )
    library = decode_json_document((root / LIBRARY).read_text(encoding="utf-8"))
    validate_profiles(site, library, validate_equipment(site))


def main() -> int:
    """Run the offline check from any working directory."""
    try:
        validate(Path(__file__).resolve().parents[1])
    except (OSError, KeyError, TypeError, ValueError, yaml.YAMLError) as error:
        print(f"Configuration fixture validation failed: {error}", file=sys.stderr)
        return 1
    print(
        "Verified 6 canonical imports and both installation documents against schema."
    )
    print("Abuja profile references, energy checks, and synthetic boundaries passed.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
