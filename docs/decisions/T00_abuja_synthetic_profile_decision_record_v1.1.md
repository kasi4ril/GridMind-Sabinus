# SabiGrid EMS — Abuja Synthetic Installation Decision Record

**Version:** 1.1 (documentation/reference-link correction)  
**Decision date:** 2026-12-04  
**T00-A:** APPROVED — installation-independent dynamic configuration architecture.  
**T00-B:** APPROVED FOR SIMULATION ONLY — initial Abuja synthetic commercial microgrid profile.  
**Physical installation status:** NONE; no premises or equipment has been surveyed or commissioned.

## 0. Version 1.1 correction record

Version 1.1 corrects documentation and reference integrity only; it does not change any owner-approved equipment rating, load curve, tariff/fuel assumption, operating policy, scenario or solver boundary. The corrections are:

- Reconciled six load-group average-demand figures in the decision table to the profile-derived values in the approved synthetic profile library.
- Set `simulation_profile.weather_profile_id` to `null` because the MVP profile library contains no independent weather time-series collection. Seasonal conditions are represented directly by the three synthetic net-AC PV archetypes. The metadata now explicitly prohibits inferring irradiance or ambient temperature from PV power curves.
- Recomputed the canonical profile hash and updated the validation report.

The original v1.0 source is retained for audit history. Version 1.1 is the canonical T01 fixture.

## 1. Owner direction recorded

The project owner asked SabiGrid EMS to use engineering judgement to prepare the initial synthetic installation profile for Abuja, while retaining dynamic, installation-relative configuration. The owner also directed that the next project work be implementation rather than another round of design questions.

Accordingly, this record approves the configuration model and the specific Abuja synthetic baseline for the simulation MVP. It does **not** certify any physical installation, manufacturer limit, utility connection, tariff, fuel quote, protection setting, or field performance.

## 2. Selected synthetic site

- **Site code:** `ABJ-COMM-SIM-001`
- **Display name:** Abuja Synthetic Commercial Microgrid
- **Location:** generic Abuja, FCT reference area; not a physical premises
- **Timezone:** `Africa/Lagos` (Nigeria local time)
- **Environment:** `SIMULATION_ONLY`
- **Data classification:** `SYNTHETIC_NOT_MEASURED`
- **Random seed:** `20261204`
- **Time step:** 15 minutes
- **Forecast horizon:** 180 minutes (12 steps)

## 3. Approved simulation equipment baseline

| Asset | Selected profile value | Basis and limitation |
|---|---:|---|
| PV array | 100 kWp DC | Owner's earlier 100 kW concept interpreted as 100 kWp DC for the demo; synthetic assumption |
| PV inverter | 90 kWac | Selected DC/AC ratio 1.111; synthetic assumption |
| LFP battery | 200 kWh nominal | Usable capacity and OEM model unknown; simulator uses nominal energy state with 20–95% policy window |
| Battery PCS | 100 kW bidirectional | Synthetic continuous rating; charge/discharge efficiency 97.5% each way |
| Diesel generator | 150 kVA, PF 0.8, 120 kW | 120 kW is derived from assumed 0.8 PF; 150 kVA is not 150 kW |
| Utility import | 150 kW cap | Contractual simulation cap, not a confirmed transformer/PCC rating |
| Facility load | 135 kW coincident peak | Owner's earlier design value; group peaks sum exactly to 135 kW |
| Load composition | 54 kW critical + 81 kW non-critical at coincident peak | Synthetic initial profile only; never hard-code this 40/60 ratio for other sites |

### 3.1 Battery modelling interpretation

The profile uses nominal energy 200 kWh as the state equation basis because no OEM usable-energy curve was supplied. The operating SoC window is 20–95%, initial SoC is 60%, charging efficiency is 0.975 and discharging efficiency is 0.975. The derived round-trip efficiency is 0.950625 (95.0625%). At 60% initial SoC, energy above the 20% floor is 80 kWh DC; idealised AC-deliverable energy at 97.5% discharge efficiency is 78 kWh. At a constant 54 kW critical peak this is about 1.44 hours, before any additional auxiliary/AC losses or dynamic constraints. This is a model calculation, not UPS autonomy or a guaranteed uptime claim.

### 3.2 Generator modelling interpretation

The synthetic generator is 150 kVA at assumed PF 0.8, yielding 120 kW. Minimum loading is provisionally 30% (36 kW). Fuel curve points are 13.5 L/h at 36 kW, 20 L/h at 60 kW, 29 L/h at 90 kW and 39 L/h at 120 kW. Linear interpolation is allowed only between tabulated points; extrapolation outside 30–100% is prohibited. The fuel curve, tank capacity (500 L), initial fuel fraction (65%), startup fuel (1.5 L) and timing values are synthetic. Replace them with selected generator OEM data before making equipment-specific claims.

### 3.3 Solar profile interpretation

Three hourly net-AC reference archetypes are provided: dry-clear 480 kWh/day, Harmattan-haze 390 kWh/day and wet-cloudy 320 kWh/day for the 100 kWp array. The hourly series is already net AC at the PV inverter output; do not apply an additional blanket PV system-loss/performance-ratio multiplier. These daily targets are synthetic scenario values, not measured Abuja irradiance or a bankable PV yield estimate. No independent hourly weather/irradiance series is supplied in this MVP: `weather_profile_id` is intentionally null because the provided solar profiles are direct net-AC power archetypes. The simulator must not derive or claim ambient temperature/irradiance from these curves.

### 3.4 Tariff and fuel price

The synthetic flat utility tariff is ₦220/kWh and synthetic delivered diesel price is ₦1,500/L, effective from 2026-12-04 in the demo dataset only. AEDC is used only as Abuja distribution-company context; no actual feeder, band, customer account or tariff is asserted. The prices must be configurable per site and effective-dated. They support simulated cost comparisons only.

## 4. Load groups

| Group | Priority | Critical? | Peak kW | Average kW | Shed policy |
|---|---|---:|---:|---:|---|
| Servers, network and control systems | P1 | Yes | 24 | 13.66 | Not shed |
| Security/emergency lighting/access | P1 | Yes | 12 | 6.83 | Not shed |
| Essential pumps | P2 | Yes | 18 | 10.24 | Not shed |
| General HVAC/cooling | P3 | No | 50 | 28.46 | Shed/shift allowed |
| Office/general plug loads | P4 | No | 20 | 11.38 | Shed/shift allowed |
| Non-essential pumps/discretionary loads | P4 | No | 11 | 6.26 | Shed/shift allowed |

Weekday aggregate demand is a synthetic hourly profile with 35 kW overnight minimum, 135 kW peak and 1,844 kWh daily energy. Weekend profile retains 95% of critical load and 62% of non-critical load. Both are synthetic assumptions, not a building audit.

## 5. Grid outage and scenario setup

Baseline synthetic utility availability target is 98%, with 0.5 expected outage events/day and a 60-minute mean event duration (bounded to 15–180 minutes). A separate stressed profile uses 95% target availability, one expected event/day and a 72-minute mean duration (bounded to 30–240 minutes). Deterministic demonstration scenarios include 90-minute grid blackout, 60-minute 50% PV cloud drop, 60-minute 20% non-critical demand surge and low-fuel alert at 20% tank fraction. These are test scenarios, not claims about AEDC reliability.

## 6. Islanding assumptions and explicit limitations

For the simulation only, the 100 kW battery PCS is assumed grid-forming and island-capable, with a synthetic transfer controller. PV is curtailed in island mode in the first MVP, which avoids claiming PV inverter compatibility. Generator/BESS coordinated operation is an abstract dispatch assumption. The model does not simulate sub-second transfer, UPS ride-through, synchronisation transients, protection coordination, short-circuit levels, relay settings, cable/breaker sizing or black-start certification. No physical control is authorised.

## 7. Configuration approval and activation

T00-A and T00-B are approved for the simulation MVP by the owner's instruction on 2026-12-04. The YAML profile carries `status: APPROVED` and `approval_status: APPROVED` as an approved seed artifact. `profile_id`, `site_configuration_version_id`, `readiness`, validation summary and runtime activation are still assigned/computed by the Go application. The Go configuration validator must recompute readiness and the canonical hash on import; the profile file must not force itself to `ACTIVE` or `READY_FOR_SIMULATION`.

The site is eligible for solver execution only after Go validates and activates the imported immutable configuration version. The Go validator must at minimum verify required assets/loads, dimensional consistency, load sum, generator kVA × PF = kW, battery energy/power and SoC constraints, tariff/fuel schedule validity, generator curve monotonicity/nonnegative values, PV profile compatibility, synthetic data labels and island-mode limitation flags.

## 8. Configuration artefacts and hashes

- Site profile: `T00_abuja_synthetic_site_profile_v1.1.yaml`
- Synthetic time-series profile library: `T00_abuja_synthetic_profiles_v1.0.json`
- Canonical JSON SHA-256 of profile content (excluding file formatting): `e8b8fdce9e45c4926e709782db41734aac7bf8ede70d791b63c408a216bdc08d`
- Synthetic profile library file SHA-256: `7225c09d37b5f273010b6f57601fc9d288723d268ef88f5d800a9a7df055ccd7`
- Existing Lagos v0.2 candidate: retained as historical/archive only; not the initial demo and not a default.
- Profile YAML file SHA-256: `552419bd496f8a789aa9ba2c044de10cdaeb68332c5400fb6edd3c3868a944de`

## 9. Next step — implementation only

T00-A and T00-B are closed for the simulation baseline. The next task is **T01 — repository, build tooling and CI**. Do not reopen equipment-profile questions or ask the owner for further site-value approvals during T01. If an implementation exposes a schema or engineering contradiction, stop only that affected task, record an ADR/change request and continue unrelated T01 work where safe. After T01, proceed T02 through T24 in the approved order. T03 must prove the selected managed PostgreSQL provider supports PostgreSQL, TimescaleDB and pgvector together before production-like deployment; local development can use a pinned Docker image with both extensions.
