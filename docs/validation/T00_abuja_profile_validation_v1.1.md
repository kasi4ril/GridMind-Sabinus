# T00 Abuja Synthetic Profile v1.1 — Validation Report

**Profile:** `T00_abuja_synthetic_site_profile_v1.1.yaml`  
**Status:** `APPROVED_FOR_SIMULATION_ONLY`  
**Schema:** `site_installation_configuration.schema.json` v1.0  
**Profile library:** `T00_abuja_synthetic_profiles_v1.0.json`  
**Validation scope:** artefact-level only; does not establish Go runtime readiness or physical installation compliance.

## JSON Schema validation
**PASS — zero schema errors for both the blank installation template and the Abuja synthetic profile.**

## Cross-field and engineering consistency checks

- [x] **Site is explicitly simulation-only:** SIMULATION_ONLY
- [x] **Owner approval is limited to synthetic baseline:** Approved seed artifact for simulation only; not physical installation certification.
- [x] **PV DC/AC ratio is internally consistent:** 100 kWp / 90 kWac = 1.111
- [x] **Generator apparent-to-real power relationship is consistent:** 150 kVA × 0.8 PF = 120.0 kW
- [x] **Critical peak sums to 54 kW:** 54.0 kW
- [x] **Non-critical peak sums to 81 kW:** 81.0 kW
- [x] **Total load peak equals 135 kW:** 135.0 kW
- [x] **Battery round-trip efficiency is derived correctly:** 0.975 × 0.975 = 0.950625
- [x] **All operational assets retain synthetic provenance:** All seven assets are design assumptions; no OEM claim.
- [x] **PV archetypes are net AC and not double-derated:** PV profiles represent net AC at inverter output; no second generic performance-ratio multiplier.
- [x] **Physical protection fields remain outside model scope:** Transfer controller is simulation-only; no protection study.
- [x] **All solar profiles contain 24 hourly points:** Three solar archetypes × 24 hourly mean-power values.
- [x] **All demand profiles contain 24 hourly points:** Weekday and weekend profiles each contain 24 hourly mean-power values.
- [x] **Demand energy integrates to the declared daily totals:** Weekday 1844.000 kWh; weekend 1386.688 kWh.
- [x] **All profile references resolve or are explicitly absent:** Demand, weekend demand, PV, alternative PV, grid outage and load-group references resolve; independent weather_profile_id is null by design.
- [x] **Average demand matches profile for LOAD-P1-IT:** configured=13.66 kW; calculated=13.66 kW
- [x] **Average demand matches profile for LOAD-P1-SECURITY:** configured=6.83 kW; calculated=6.83 kW
- [x] **Average demand matches profile for LOAD-P2-ESSENTIAL-PUMPS:** configured=10.24 kW; calculated=10.24 kW
- [x] **Average demand matches profile for LOAD-P3-HVAC:** configured=28.46 kW; calculated=28.46 kW
- [x] **Average demand matches profile for LOAD-P4-OFFICE:** configured=11.38 kW; calculated=11.38 kW
- [x] **Average demand matches profile for LOAD-P4-NONESSENTIAL-PUMPS:** configured=6.26 kW; calculated=6.26 kW
- [x] **Every solar profile remains within PV inverter rating:** All seasonal hourly means are below 90 kWac inverter nameplate.
- [x] **Every demand sample respects group aggregate:** All six group profiles sum to total facility demand at each hourly sample.

## Derived summary
- Critical peak: **54.0 kW**
- Non-critical peak: **81.0 kW**
- Coincident facility peak: **135.0 kW**
- Weekday daily energy: **1844.0 kWh**
- Weekend daily energy: **1386.688 kWh**
- Battery round-trip efficiency: **95.0625%**
- Generator rated real power assumption: **120.0 kW**
- Profile canonical JSON SHA-256: `e8b8fdce9e45c4926e709782db41734aac7bf8ede70d791b63c408a216bdc08d`
- Profile YAML file SHA-256: `552419bd496f8a789aa9ba2c044de10cdaeb68332c5400fb6edd3c3868a944de`
- Synthetic profile library file SHA-256: `7225c09d37b5f273010b6f57601fc9d288723d268ef88f5d800a9a7df055ccd7`

## v1.1 correction from v1.0
- The unprovided `weather_profile_id` is explicitly null. Seasonal conditions are encoded by direct net-AC solar archetypes; there is no independent weather time-series library in the MVP.
- The decision-record load-group average figures have been reconciled to the source profile values.
- No owner-approved equipment rating, tariff, fuel price, load curve, operating policy or scenario value was changed.

## Important limitations
- Structural schema and cross-field checks do not replace the Go runtime configuration validator.
- Readiness, canonical persisted hash and runtime activation must be computed by Go after import.
- The profile is synthetic and is not a physical installation record.
- No vendor model, transformer/PCC rating, protection settings, UPS autonomy or measured tariff/fuel quote is claimed.
- No simulator or application code has been executed as part of this configuration preparation.

## Result
**PASS**
