# SabiGrid EMS — Master Project Plan

**Document type:** Master Product, Engineering, UI/UX and Execution Specification  
**Version:** 2.4-draft  
**Status:** Version 2.4-draft is the current implementation baseline for the operator/admin simulation MVP. The installation-independent dynamic configuration architecture (T00-A) is approved, and the first Abuja synthetic commercial profile (T00-B) is approved for simulation only. Go remains the sole public application backend and owns business workflows, configuration authority, persistence, safety validation, approvals and dispatch state. Private Python services provide bounded forecasting/ML, RAG/LLM and SciPy MILP/MPC numerical compute. The Go stack is `net/http` + Chi v5 + OpenAPI 3.1 + pinned `oapi-codegen` + pgx/pgxpool + sqlc + Goose. PostgreSQL with TimescaleDB and pgvector is the approved database architecture, subject to provider compatibility preflight. The next task is T01 repository/toolchain/CI implementation; T00 is closed for the simulation baseline. The active Abuja simulation fixture is profile revision v1.1; its values are explicitly synthetic, not installed-equipment facts. This remains a simulation-only MVP, not a production or physical-control specification.
**Last consistency review:** 2026-12-04; v2.4 finalises the Abuja synthetic fixture as profile revision v1.1, verifies the blank template and profile against JSON Schema, passes 23 cross-field checks, reconciles canonical repository paths and publishes a bounded T01 implementation-only handoff. The profile correction changes no approved engineering input values. Go must still recompute canonical hash/readiness and activate the immutable DB version at runtime. The old Lagos candidate is historical archive only. T01 is the next task.
**Project:** SabiGrid EMS — AI-Assisted Hybrid Microgrid Monitoring, Forecasting and Energy Management System\
**Initial product context:** Operator/admin monitoring and energy-management MVP; competition-specific requirements and evidence package are deferred  
**Primary prototype location:** Abuja, Federal Capital Territory, Nigeria (generic synthetic demo site only; the application supports per-installation site profiles)  

---

## Document governance

This document is the single working source of truth for SabiGrid EMS. It consolidates the original product plan, engineering, RAG, database, UI/UX and 12-point design-review decisions. It defines an operator/admin MVP and records PAYGo as a future product phase.

### Requirement status labels

- **[APPROVED BASELINE]** — agreed project direction or design choice to use unless formally changed.
- **[PROPOSED]** — recommended design that still requires owner approval or validation.
- **[TO VALIDATE]** — information or parameter that must be verified before implementation or before a claim is made.
- **[DEFERRED]** — intentionally excluded from the initial MVP.
- **[FUTURE]** — possible extension after the MVP.

A value marked as a design assumption must never be represented in the UI, report or demonstration as an installed or manufacturer-verified specification.

### Change-control rules

1. Every material change to requirements, electrical assumptions, API contracts, database schema, UI behaviour or architecture must be recorded in this document or a linked decision record.
2. Codex or another coding assistant must implement the approved specification; it must not silently redesign the product.
3. A code change is not accepted merely because it runs. It must satisfy the applicable acceptance criteria and tests.
4. New scope must be assessed for operator/customer value, engineering risk, development effort, operational safety and impact on the critical path.
5. The project owner approves changes to scope and engineering assumptions.

### Change history

| Version | Change | Status |
|---|---|---|
| 1.0-draft | Initial consolidated master project plan covering product, engineering, RAG and UI/UX. | Previous baseline |
| 1.1-draft | Adds one managed PostgreSQL deployment with TimescaleDB and pgvector extensions, database schemas, time-series policies, vector design, migrations, security and acceptance tests. | Previous baseline |
| 1.2-draft | Records the 12-point review decisions: operator/admin MVP, PAYGo future phase, calibrated synthetic data, task-specific forecasting, multi-objective constrained optimisation, Go application backend with bounded Python AI/ML services, standard QA and deferred competition-specific requirements/evidence. | Previous working baseline |
| 1.3-draft | Records owner approval of a private Python/SciPy numerical compute service for deterministic MILP/MPC, with Go retaining application orchestration, independent validation, persistence, approval and execution-state authority. | Previous working baseline |
| 1.4-draft | Full consistency remediation proposal: Chi/OpenAPI-first Go API, corrected approval transitions, operator/admin-only identity roles, native pgxpool settings, durable PostgreSQL outbox for SSE replay, and dependency-ordered Codex implementation gates. | Previous remediation draft |
| 1.5-draft | Owner-directed architecture closure: approve the Go HTTP/API toolchain, make Goose/sqlc/pgx the single database access/migration path, reconcile approval schema/state transitions, remove public-viewer MVP role, finalise pgxpool configuration, approve transactional-outbox SSE and create a task-by-task Codex sequence. | Previous working baseline |
| 1.6-draft | Full cross-section consistency audit: reconcile implementation order and language boundaries, fix stale repository/migration paths and security wording, tighten approval/outbox contracts and acceptance gates, clarify role permissions and the next owner decision gate, and add a dedicated T00 Codex handoff. | Previous working baseline. |
| 1.7-draft | Implements the five approved architecture remediations in the master plan, removes duplicate Go validation wording, expands the remaining authentication/session decision, adds explicit Tailwind CLI build commands, and completes a final cross-section/sequence audit. | Previous baseline. |
| 1.8-draft | Adds T00 candidate reference configuration v0.1 with sourced assumptions, sensitivity ranges, owner register and YAML profile. | Previous baseline. |
| 1.9-draft | Refines T00 to v0.2: day-weighted Lagos PVOUT calculations; explicit synthetic PV diurnal profile and net-PVOUT model path; corrected diesel fuel-only cost arithmetic and MD1 tariff sensitivity; battery autonomy at baseline SoC; explicit 15-minute simulation/UPS limitations; conservative islanding capability boundary; expanded owner review register. T00 remains pending. | Previous baseline. |
| 2.0-draft | Replaces universal fixed equipment assumptions with installation-relative site configuration, repeatable assets/load groups, field provenance, immutable site configuration versions, computed readiness, admin wizard and per-site solver snapshots. The Lagos v0.2 profile is retained only as an optional synthetic demo preset. | Current working baseline. |
| 2.1-draft | Strengthens the master plan into an agent-executable engineering specification: strict T00–T24 order with bounded sub-tasks and file ownership; Go/Python/database/frontend implementation boundaries; mandatory professional comment/docstring standards; test/lint/build gates; change-control and stop rules; module documentation and new-engineer handover pack. No owner-pending electrical values or T00 decisions are silently approved. | Current working baseline. |
| 2.2-draft | Records owner approval of T00-A dynamic installation configuration and T00-B Abuja synthetic demo profile for simulation only; adds the machine-readable Abuja site profile, deterministic demand/PV/outage scenario library, provenance and validation record; changes active initial demo references from Lagos to Abuja; closes T00 and makes T01 repository/toolchain/CI the next implementation-only task. | Previous working baseline. |
| 2.3-draft | Closes T00 implementation handoff packaging: reconciles the 23-check validation count, removes stale task/status wording, publishes canonical repository destinations for the approved blank schema/template and Abuja fixtures, adds a bounded T01 Codex handoff with exact deliverables and stop conditions, and explicitly makes T01 the sole next task. | Previous baseline. |
| 2.4-draft | Finalises the Abuja T00 fixture as v1.1 with no parameter changes: removes an unresolved weather-profile reference, reconciles load-group documentation values to fixture data, reruns schema and 23 cross-field checks, corrects the canonical schema destination to `contracts/site-installation/v1/schema.json`, aligns T01 section references and publishes a reproducible T00-closed/T01-ready handoff package. | Current working baseline. |

---

# 1. Executive project definition

## 1.1 Product vision

SabiGrid EMS is a simulation-based, AI-assisted Energy Management System (EMS) for a commercial hybrid microgrid. Its initial product is for operators, engineers and administrators who need to monitor energy assets, inspect telemetry, review forecasts and dispatch recommendations, investigate alarms, manage technical knowledge and supervise simulated operating decisions. It combines a digital twin, demand and solar forecasting, deterministic rolling-horizon optimisation, an independent safety supervisor, human approval workflows and a retrieval-grounded Operations Copilot.

The initial MVP is an operator/admin monitoring and energy-management application. Individual customer onboarding and Pay-As-You-Go (PAYGo) financing are future product phases, not MVP requirements.

**MVP claim boundary:** The initial version is a software simulation and digital twin using synthetic data calibrated to plausible Nigerian commercial microgrid patterns. It does not control real solar inverters, batteries, diesel generators, smart meters or SCADA equipment. Physical integration is a future extension and must not be implied by the UI or documentation.

## 1.2 Problem statement

Commercial facilities operating a mix of solar PV, battery storage, diesel generation and utility-grid supply face uncertainty in demand, renewable generation, grid availability and operating cost. Fixed rules can respond poorly to changing conditions or fail to consider future demand. Operators also need understandable explanations of dispatch decisions and access to reliable equipment and engineering documentation.

SabiGrid EMS will demonstrate an integrated approach to forecasting, cost-aware dispatch, critical-load prioritisation, safety validation and evidence-supported operator assistance.

## 1.3 Primary users

- **Operator:** monitors the simulated site, telemetry, asset status, forecasts, alarms, operating recommendations and approval requests.
- **Administrator:** manages users/roles, site and equipment configuration, system settings, audit records and privileged workflows. The initial admin role may include knowledge-administration permissions, but those permissions must remain separately authorisable.
- **Knowledge administrator/reviewer permission:** uploads, classifies, reviews, approves, versions and archives technical documents. This is a permission set that can initially be assigned to an administrator, not necessarily a separate user persona.
- **Future customer:** will receive an individual portal/account only in the later PAYGo phase; this is not an MVP user role.

## 1.4 MVP success statement

The MVP is successful when it can:

1. Simulate a clearly defined hybrid microgrid with consistent units and state transitions.
2. Forecast facility demand and available solar generation over a configurable horizon.
3. Produce feasible dispatch schedules using deterministic optimisation.
4. validate every proposed schedule through an independent deterministic safety supervisor.
5. Compare the optimised controller against a reproducible rule-based baseline under identical scenarios.
6. Demonstrate grid outage, solar reduction, demand surge and generator/fuel-related scenarios.
7. Present telemetry, forecasts, decisions, approvals and performance in a professional responsive UI.
8. Answer engineering and project-specific questions using approved RAG evidence with page-level citations.
9. Continue simulation and optimisation when the LLM or embedding provider is unavailable.
10. Produce reproducible internal engineering test results, operational diagnostics and a reliable operator demonstration.

---

# 2. Scope and non-goals

## 2.1 Initial operator/admin MVP scope

- One simulated commercial facility.
- Solar PV, battery storage, battery inverter, utility grid, diesel generator, critical loads and non-critical loads.
- 15-minute simulation and dispatch intervals, subject to validated time-step design.
- Three-hour forecast and optimisation horizon: 12 intervals of 15 minutes.
- Rolling-horizon optimisation: execute only the first interval, advance simulation, refresh state and re-optimise.
- Synthetic or documented public data where real facility data is unavailable; all synthetic data must be labelled.
- Demand forecast and solar generation forecast.
- Deterministic MILP-based dispatch prototype.
- Independent safety supervisor and deterministic fallback behaviour.
- Rule-based baseline controller and reproducible scenario tests.
- Go application backend and one managed PostgreSQL deployment with TimescaleDB and pgvector extensions, subject to a provider compatibility gate.
- Go database access uses pgx/pgxpool and sqlc; reviewed SQL migrations are managed exclusively by Goose.
- Bounded internal Python services for forecasting/ML, RAG ingestion/retrieval, embeddings, LLM integration and the approved SciPy MILP/MPC numerical solver; these are specialised compute services, not the public application backend or owners of application/business workflows.
- RAG with two logically separated knowledge collections.
- Gemini-based Copilot integration through a provider adapter.
- Three frontend routes: landing, dashboard and knowledge centre.
- Deployable operator/admin application environment, subject to validated platform persistence, security and resource constraints.

## 2.2 Explicit MVP non-goals

- Direct control of physical electrical equipment.
- Certification as a protection system, SCADA controller or production EMS.
- Guaranteed 100% critical-load uptime under every physically impossible or resource-constrained condition.
- Multi-site fleet management.
- Federated learning, blockchain, reinforcement learning or multi-agent orchestration.
- Advanced multimodal RAG as a required MVP feature.
- Individual customer self-onboarding.
- PAYGo payment collection, weekly/monthly instalment plans, customer credit/collections workflows or automated asset ownership transfer.
- Automated procurement or payment transactions.
- Claims of actual savings or real-world reliability improvement without measured field data.
- Competition-specific pitch/deck, judge evidence package and submission compliance work; these are intentionally deferred.

## 2.3 Future extensions

- Read-only telemetry integration through approved gateways.
- Edge deployment with offline operation.
- Equipment-specific inverter, BMS and generator adapters.
- OPC UA, Modbus or MQTT integration after security and protocol design.
- Multi-site tenancy and access control.
- Multimodal retrieval of diagrams and equipment images.
- Advanced ranking, reranking and knowledge graphs.
- **PAYGo customer product phase:** individual customer registration/onboarding, customer identity and KYC where legally required, assigned solar asset records, contracts, weekly/monthly instalment schedules, payment-gateway integration, webhook verification, reconciliation, arrears/default handling, customer notifications, payment ledger, remaining-balance calculation, and controlled transfer of asset ownership only after contractual completion and reconciliation. This phase requires separate commercial, consumer-protection, payment, data-protection and applicable electricity-regulatory review before implementation.

---

# 3. Product requirements and operating scope

## 3.1 Product boundary and operating roles

**[APPROVED BASELINE]** The first release is for operators and administrators. It supports site monitoring, telemetry visualisation, forecast inspection, dispatch recommendations, alarm/event review, knowledge-base administration and human-supervised simulated operations.

Individual customer onboarding, customer billing, PAYGo instalments and post-payment asset transfer are **[FUTURE]** capabilities. They must not leak into the initial user journeys, database permission model or MVP acceptance criteria except where the current schema should preserve a clean future extension path.

Competition-specific entry requirements and evidence packaging are **[DEFERRED]** and are not a driver of the current architecture freeze.

## 3.2 Functional requirements

| ID | Requirement | Acceptance evidence |
|---|---|---|
| FR-001 | Simulate PV, battery, grid, generator and facility loads | Unit tests and state plots |
| FR-002 | Maintain consistent power and energy balance | Per-interval conservation tests |
| FR-003 | Distinguish critical and non-critical demand | Validated load model and UI display |
| FR-004 | Generate demand and solar forecasts | Held-out forecast test results |
| FR-005 | Optimise dispatch over a configurable horizon | Feasible schedule and objective breakdown |
| FR-006 | Validate schedules independently | Safety test suite |
| FR-007 | Fall back safely when optimisation is infeasible | Deterministic fallback tests |
| FR-008 | Simulate defined disturbance scenarios | Reproducible scenario runs |
| FR-009 | Maintain baseline controller in comparable conditions | Benchmark output |
| FR-010 | Display operational state and history | Dashboard integration tests |
| FR-011 | Manage approval state transitions | API and concurrency tests |
| FR-012 | Answer questions from approved RAG evidence | RAG benchmark and citation tests |
| FR-013 | Expose document collection and administration functions | Role-protected API tests |
| FR-014 | Record decision, event and knowledge audit trails | Database verification |
| FR-015 | Keep core EMS simulation functional without LLM access | Provider-outage test |

## 3.3 Non-functional requirements

- **Safety:** LLM and RAG must not bypass deterministic physical constraints or authorise actuation.
- **Reliability:** simulation state must have one authoritative owner; browser sessions must not create duplicate simulation loops.
- **Data integrity:** approvals, simulation steps and decision records must be auditable and idempotent where applicable.
- **Security:** secrets remain server-side; APIs validate input and enforce role permissions.
- **Performance:** measure API latency, solver execution time, retrieval latency and dashboard update behaviour under expected demo load.
- **Usability:** operator-critical information must be understandable without reading source code.
- **Accessibility:** keyboard operability, visible focus, labels, readable contrast, non-colour status indicators and sensible chart alternatives.
- **Portability:** reproducible local setup and Docker deployment.
- **Maintainability:** modular code, clear API contracts, schema migrations and automated tests.
- **Reproducibility:** scenario seeds, configuration snapshots, dataset versions and benchmark methods recorded.

---

# 4. Microgrid configuration and electrical engineering specification

## 4.1 Initial design assumptions

The following values were supplied for the proposed design and are not installed-asset facts.

| Parameter | Initial value | Status / outstanding evidence |
|---|---:|---|
| Solar PV capacity | 100 kW | Design assumption; clarify DC peak or AC deliverable rating |
| Battery energy capacity | 200 kWh | Design assumption; identify usable versus nominal capacity |
| Battery inverter rating | 100 kW | Design assumption; confirm continuous and peak AC ratings |
| Diesel generator | 150 kVA | Design assumption; obtain rated power factor and kW rating |
| Facility peak demand | 135 kW | Design assumption; develop load profile and diversity assumptions |
| Battery minimum SoC | 20% | Proposed simulation policy; not manufacturer-verified |
| Battery maximum SoC | 95% | Proposed simulation policy; not manufacturer-verified |
| Round-trip efficiency | 95% | Original proposal; validate or split into charge/discharge efficiencies |
| Generator minimum loading | 30% | Original proposal; must be verified against selected generator/manual and operating policy |
| Critical demand share | 40% | Original modelling assumption; replace with explicit load classes where possible |
| Non-critical demand share | 60% | Original modelling assumption; replace with explicit load classes where possible |
| Grid energy tariff | Not fixed | Store by DisCo/state, tariff band/class, metering/customer category, effective dates and source; never hardcode one Nigerian national tariff |
| Diesel cost | Not fixed | Use configurable diesel price per litre and a generator fuel-consumption curve; any linearised cost must be labelled as an approximation |

## 4.2 Representative equipment profiles and parameters still to configure

The owner has approved the use of representative, commonplace equipment profiles rather than a specific installed manufacturer/model. There is no single universal “normal solar equipment specification”; ratings vary by system topology and product. The MVP must therefore use a configurable reference equipment catalogue with explicit assumptions and provenance. Do not invent one fixed value and call it a Nigerian standard.

Before claiming physical fidelity, define or explicitly assume and disclose:

### Solar PV
- DC array capacity (kWp) and AC inverter capacity (kW).
- Module/inverter efficiency and clipping assumptions.
- Temperature coefficient and performance ratio or equivalent loss model.
- Maximum AC output and curtailment behaviour.
- Forecast input source and time resolution.

### Battery and inverter
- Nominal and usable energy capacity.
- Maximum continuous and peak charge/discharge power.
- Charge efficiency and discharge efficiency separately.
- Round-trip efficiency relationship and source.
- Minimum/maximum SoC and reserve policy.
- C-rate assumptions, degradation/cycle-cost approximation and thermal limits if modelled.
- AC/DC conversion boundary and inverter losses.
- Charge/discharge mode exclusivity.

### Diesel generator
- Rated kVA and rated kW; power factor must not be silently assumed.
- Fuel consumption curve across load percentages.
- Minimum stable loading and evidence from the selected model/manual.
- Startup time/cost, minimum up/down time and ramp rate if included.
- Fuel tank capacity and fuel-level model if low-diesel scenarios are included.
- Maintenance cost/degradation approximation if included.

### Nigerian utility-grid reference profile
- For a low-voltage three-phase commercial connection, use a configurable nominal reference of 400 V phase-to-phase, 230 V phase-to-neutral and 50 Hz; record this as a standards-based nominal reference, not a guarantee of actual local supply quality.
- If modelling the upstream distribution feeder, support 11 kV and 33 kV as configurable distribution-level connection options; do not model upstream network detail unless the project scope requires it.
- Model grid availability, outage events, voltage/frequency deviations only to the level supported by the simulator.
- Grid tariff must be configurable by DisCo/state, customer class/metering category, service band and effective date. The applicable order or official customer bill is the source of truth; Band A or any single published tariff is not universal across Nigeria.
- Export permission and export price default to disabled/zero unless explicitly configured and evidenced.

### Facility loads
- Total load profile and forecast horizon.
- Priority classes and allowed curtailment windows.
- Critical-load minimum service requirement.
- Whether the original 40/60 split is constant or varies by time and operating condition.

### Associated balance-of-system equipment
The equipment catalogue must represent the PV modules/strings, combiner and DC protection, DC isolators/SPDs, inverter/MPPT stage, battery rack/BMS, battery power-conversion system, AC switchgear/protection, metering/CTs, earthing/surge protection, changeover/ATS where applicable, generator controller and grid interconnection. Only components that affect the simulated power/energy, availability, losses or safety constraints need to be numerically modelled in the MVP; the rest can be documented as system-boundary assumptions.

## 4.3 Nigerian utility and electrical reference assumptions

For the low-voltage reference profile, use 230 V phase-to-neutral, 400 V phase-to-phase and 50 Hz as configurable nominal values. The Nigerian Electricity Supply and Installation Standards Regulations 2015 specify these nominal supply values and distribution voltage levels; the NERC Grid Code also identifies 50 Hz nominal system frequency. The model must allow deviations and outages rather than assume a perfectly stable supply. Primary/secondary distribution levels of 33 kV and 11 kV are relevant when an upstream feeder or MV-connected facility is explicitly represented.

The electricity tariff is not a single fixed Nigeria-wide number. It must be selected from the applicable current DisCo/state regulatory order and customer category, or configured as a disclosed synthetic tariff assumption.

References: NEMSA, *Nigerian Electricity Supply and Installation Standards Regulations 2015*, section 5.1.6; NERC, *Grid Code*, section 10.1; NERC official DisCo tariff orders and customer bill.

## 4.4 Critical-load policy

Do not promise unconditional 100% uptime. The controller must prioritise critical loads whenever the available physical resources permit. When supply is insufficient, it must report an emergency and quantify critical energy not served rather than inventing a feasible solution.

Recommended priority classes:

- P1: servers, emergency systems and other explicitly designated essential loads.
- P2: security, essential lighting and communications.
- P3: essential pumps or processes with defined interruption constraints.
- P4: general HVAC and deferrable loads.
- P5: discretionary or non-essential loads.

The actual classification is a project assumption until a facility load schedule is supplied.

## 4.5 Energy and power model requirements

Maintain clear unit distinctions:

- Power: kW or kVA.
- Energy: kWh.
- Time interval: hours.
- SoC: percentage or fraction, consistently defined.

For a 15-minute step, Δt = 0.25 hours.

A proposed battery state equation is:

`E[t+1] = E[t] + eta_charge * P_charge[t] * dt - (P_discharge[t] * dt / eta_discharge)`

All terms must use compatible AC-side or DC-side conventions. The selected convention must be documented and used consistently. A 95% round-trip efficiency must not be applied carelessly as both charge and discharge efficiency. If equal efficiencies are assumed, their product must equal the stated round-trip efficiency and the assumption must be documented.

Power balance must account for solar curtailment, grid import, generator power, battery charge/discharge and load shedding. Define the sign convention once and test conservation at every simulation step.

---

# 5. Digital twin and simulation architecture

## 5.1 Simulation responsibilities

The simulator is the authoritative source of simulated physical state. It must model:

- PV availability and utilised generation.
- Battery energy/SoC and charge/discharge limits.
- Grid availability and import limit.
- Generator availability, output and fuel state where modelled.
- Facility demand and load priority classes.
- Curtailment and unserved energy.
- Scenario injection and reset.
- Cost and energy accounting.

## 5.2 Time model

- Proposed simulation resolution: 15 minutes.
- Proposed MPC horizon: 3 hours, 12 intervals.
- Keep simulation clock separate from wall-clock time.
- Each simulation step must have an immutable timestamp/step index and configuration version.
- Define pause, resume, reset, single-step and accelerated-run behaviour.
- Only one scheduler/worker owns state advancement for a simulation instance.

## 5.3 Disturbance scenarios

The MVP must support reproducible scenarios:

1. Grid blackout.
2. Solar/cloud-generation reduction.
3. Demand surge.
4. Low diesel/fuel warning (only if fuel state is modelled).
5. Generator unavailable/fault (recommended additional case).
6. Battery reserve reached or battery unavailable (recommended additional case).
7. Reset to defined initial condition.

Each scenario must define initial conditions, event time, duration or recovery rule, random seed (if applicable), expected safety response and benchmark result fields.

## 5.4 Naive baseline controller

Define a documented rule-based controller before benchmarking. It must:

- Receive the same initial state and input profile as the optimised controller.
- Use the same equipment constraints and tariff/fuel assumptions.
- Be deterministic or use a recorded seed.
- Record cost, fuel, grid import, curtailment, battery throughput and critical/non-critical energy not served.
- Avoid intentionally weakening the baseline to create a misleading comparison.

---

# 6. Forecasting subsystem

## 6.1 Inputs

Demand forecasting may use:
- Historical demand/load values.
- Time-of-day and day-of-week features.
- Lagged demand and rolling statistics.
- Weather or occupancy proxies only when documented and available.

Solar forecasting may use:
- Historical PV generation.
- Irradiance/weather data where available.
- Time, sun/season proxies and recent PV output.
- PV capacity and documented system losses.

## 6.2 Approved model-selection approach

There is no single best prediction model for every physical variable. Select a method based on the signal physics, available inputs, prediction horizon, data volume and cost of forecast error. The private Python compute service owns model training, feature engineering, model evaluation, inference and the approved numerical solver runtime; Go owns application orchestration and safety authority.

**Facility demand (12-step, three-hour horizon):** begin with seasonal-naive and exponential-smoothing baselines. The candidate primary model is a gradient-boosted tree model (LightGBM or CatBoost) using lagged load, rolling statistics, time-of-day, day-of-week, weekend/holiday proxies, and only documented weather/occupancy proxies. Use direct multi-horizon prediction or horizon-specific outputs to avoid uncontrolled recursive error. Compare it with the baselines before selecting the primary model.

**Solar PV generation:** use a physics-informed generation envelope based on installed/configured PV capacity, solar position/time, irradiance proxy, temperature/loss assumptions and inverter clipping. For synthetic cloud variability, model cloud attenuation explicitly. A gradient-boosting residual model may be evaluated if the synthetic or future observed dataset supports it; do not substitute a black-box model for the PV physical envelope.

**Grid availability/outages:** for the MVP, represent grid availability through a configurable event/scenario process calibrated to declared assumptions. Do not claim accurate outage prediction from synthetic data.

**Generator fuel consumption:** use a deterministic manufacturer fuel curve or a documented piecewise/linearised approximation, not a general-purpose ML predictor.

**Battery SoC:** calculate through the energy-state equation and measured/simulated charge/discharge flows. Do not use ML to replace the physical state equation. Battery state-of-health prediction is future scope unless suitable ageing data is supplied.

**Tariff and energy cost:** use configured tariff/fuel-price schedules and deterministic arithmetic; forecast only if a genuinely time-varying price signal is in scope.

Produce separate demand and PV forecasts at 15-minute intervals over the three-hour horizon. Include model version, feature/data version, timestamp, point prediction and uncertainty/quantile bands where the model supports them.

## 6.3 Data provenance

The initial MVP will use synthetic data designed to mimic plausible Nigerian commercial-facility and hybrid-microgrid behaviour. The generator must include weekday/weekend demand patterns, time-of-day ramps, overnight baseload, stochastic load variation, weather/irradiance seasonality, cloud attenuation, grid outage/recovery events, generator availability/fuel behaviour and scenario seeds. Calibrate ranges and patterns using documented public references or transparent engineering assumptions where available. Preserve the generator version, configuration and random seed. Clearly label all generated records as synthetic; do not describe them as measured Abuja telemetry or use them as evidence of real-world forecast accuracy.

## 6.4 Forecast acceptance criteria

- Dataset split must be chronological to prevent leakage.
- Compare against a documented baseline.
- Report MAE and RMSE; add WAPE or another suitable scale-aware measure where appropriate.
- Report results separately for demand and solar.
- Include missing/outlier handling and forecast failure behaviour.
- Publish results with dataset provenance and test interval.

---

# 7. Optimisation and dispatch subsystem

## 7.1 Recommended method

Use a deterministic Mixed-Integer Linear Programming (MILP) formulation for generator on/off and mutually exclusive battery operating modes. Use a receding-horizon Model Predictive Control (MPC) process: optimise the full 12-step horizon, execute only the first 15-minute action, obtain the next state and solve again.

A plain linear programme is insufficient if the model needs discrete generator commitment or exclusive charge/discharge modes.

## 7.2 Core decision variables

For each time interval, as applicable:
- Solar power used and solar curtailment.
- Grid import.
- Generator output and generator commitment binary variable.
- Battery charge power and discharge power.
- Battery energy/SoC.
- Battery charge/discharge mode binary variables.
- Non-critical load shed by priority class.
- Critical energy not served only as an emergency diagnostic/slack variable with an appropriately dominant penalty or explicit feasibility handling.

## 7.3 Objective function and optimisation priorities

The objective is not one arbitrary weighted sum labelled “efficiency”. It must reflect the physical and economic role of each resource. Use a lexicographic or carefully scaled hierarchical formulation:

**Hard feasibility/safety layer (not tradable against cost):** power balance, equipment ratings, battery operating limits, generator operating limits, grid availability, mutually exclusive operating modes and policy-defined critical-load protection. If critical supply is physically impossible, report unserved critical energy and emergency status; do not hide the infeasibility with a convenient penalty.

**Economic/resource objective (within the safe feasible region):** minimise a documented combination of grid energy cost, diesel fuel cost from the fuel curve, generator start/stop cost, battery cycling/degradation proxy, demand/peak cost if applicable, non-critical load interruption cost by priority class and renewable curtailment where justified.

**Efficiency objective:** minimise avoidable conversion/cycling losses and unnecessary generator commitment, subject to resource and operating constraints. Weights and penalty scales must be normalised and sensitivity-tested; avoid arbitrary coefficients that make a low-priority term dominate a critical term.

**Computation-time objective:** the solver also has a measured runtime budget and optimality-gap/feasible-solution policy. Runtime is an operational constraint on the optimisation service, not a cost term that should be mixed casually with Naira.

The project owner’s stated goal is to optimise time, resources and efficiency. The exact term weights, lexicographic order within the economic objective and solver time limit remain to be set after the equipment/load profile and business priorities are configured.

## 7.4 Required constraints

- Power balance per interval.
- PV output bounded by available forecast and inverter capability.
- Grid import bounded by availability and connection limit.
- Generator output linked to commitment state, minimum/maximum loading and other configured constraints.
- Battery state transition and energy bounds.
- Battery charge/discharge power limits.
- Mutually exclusive charge/discharge modes.
- Load shedding limited to permitted non-critical classes.
- Critical-load priority and emergency reporting.
- Generator ramp/minimum up/down constraints if included in model scope.
- Inverter and apparent-power constraints where data is available.

## 7.5 Infeasibility handling

- Do not ask the LLM to relax physical constraints.
- Solver diagnostics must identify the reason or likely conflicting constraints.
- The safety supervisor must independently validate any candidate result.
- If no feasible schedule exists, execute a deterministic fallback policy in the simulation and declare the emergency state.
- No dispatch plan can become executable merely because an LLM describes it as safe.

## 7.6 Solver acceptance tests

- Power balance conservation.
- Battery energy transition and reserve bounds.
- No simultaneous battery charging and discharging.
- Generator commitment and loading limits.
- No grid import during grid outage.
- Solar output does not exceed available generation.
- Critical-load prioritisation under feasible and infeasible supply cases.
- Load shedding never exceeds permitted non-critical demand.
- Reproducible result under identical inputs/configuration.
- Execution time measured against the intended demo environment.

---

# 8. Independent safety supervisor and human approval

## 8.1 Separation of responsibility

**LLM advises. Optimiser calculates. Safety supervisor validates. Approval workflow governs designated high-impact actions. Simulator executes the approved simulated action.**

The LLM/RAG subsystem must not have a write path to equipment constraints or actuator/dispatch endpoints.

## 8.2 Safety supervisor

The safety supervisor is deterministic and independent of LLM output. It validates:
- Power and energy balance.
- Battery SoC, power and mode limits.
- Generator commitment and loading limits.
- Grid availability and import limits.
- Critical/non-critical load policies.
- Freshness/version of the telemetry snapshot.
- Validity and age of the candidate plan.

## 8.3 Approval policy

Approval conditions must be explicit and configurable. Proposed MVP examples:
- Generator start/stop transition.
- Non-critical load curtailment above a defined threshold.
- A configured high-impact operating change.

A plan requiring approval must contain:
- Approval ID and idempotency key.
- Plan version and telemetry snapshot ID.
- Proposed action and reason.
- Expected cost/reliability impact.
- Created and expiry timestamps.
- Requesting actor and decision actor.
- Current state and complete audit history.

Before execution, revalidate the action against the latest telemetry and safety policy. Expired or stale approvals cannot execute. Duplicate clicks must not execute the action twice.

## 8.4 Approval state machine

`REVALIDATED` is **not** a persisted approval status. Revalidation is a deterministic safety check performed immediately before simulated execution and recorded in `ops.approval_validation_events`.

Persisted transitions (the Go service is the only authority; use conditional updates/row locking and compare-and-set semantics):
- `PENDING -> APPROVED`, `REJECTED`, `EXPIRED` or `CANCELLED`.
- `APPROVED -> EXECUTED` only after fresh revalidation passes and the simulated action, approval-state update and corresponding outbox event are committed in one database transaction.
- `APPROVED -> INVALIDATED` when the plan version, configuration hash, operating policy or current telemetry makes the approved action no longer safe or valid.
- `APPROVED -> EXPIRED` when the approval deadline passes before execution; check expiry against database time in the transition transaction.
- `APPROVED -> EXECUTION_FAILED` only when revalidation passed, the simulated execution attempt failed, and the failure state can be recorded in a guarded database transaction. In this simulation-only MVP, the simulated state mutation, approval transition and outbox event are committed atomically; if the database transaction cannot commit, no simulated execution is considered complete. Return an unavailable/error result, retain the approval as non-executed, and after database recovery reload state and revalidate before any retry. Do not report success or claim exactly-once physical actuation.

Terminal states: `REJECTED`, `EXPIRED`, `CANCELLED`, `INVALIDATED`, `EXECUTED`, `EXECUTION_FAILED`. Revalidation attempts are append-only records containing the approval ID, plan version, configuration hash, telemetry snapshot ID, result, reason code, validator version and timestamp. A successful validation and transition to `EXECUTED` must be committed atomically with the simulated state mutation and outbox event. A failed validation records the reason and transitions the approval to `INVALIDATED`; it does not silently create a new dispatch plan or relax constraints. If the transaction cannot commit, no simulated state change is acknowledged as complete; reload and revalidate after recovery. `REVALIDATED` may appear as an audit/event action code but never as a persisted approval status.

## 8.5 Fallback behaviour

- LLM unavailable: Copilot unavailable or degraded; simulation and deterministic EMS continue.
- Embedding provider unavailable: use existing indexed knowledge for retrieval only if query embedding can be produced through a compatible configured provider; otherwise return a clear degraded message.
- Database unavailable: do not claim persistence; stop or degrade safely according to the documented demo mode.
- Optimiser failure/infeasible: safety supervisor rejects candidate and deterministic fallback/emergency reporting runs.
- Stale telemetry: do not execute a plan based on stale state; mark data stale and request a fresh state.

---

# 9. RAG Knowledge Intelligence System

## 9.1 Purpose and scope

RAG provides evidence-supported engineering and project knowledge to the Operations Copilot. It is an advisory knowledge system, not the optimiser or safety controller.

## 9.2 Two logically separated collections

### Collection A: `general_engineering`

- Battery systems and BMS.
- Solar PV and inverter engineering.
- Power systems and power quality.
- Diesel generators.
- Energy management, MPC and MILP.
- Applicable standards and regulations.
- Peer-reviewed technical research.

### Collection B: `gridmind_project`

- System specification.
- Equipment assumptions/configuration.
- Approved operating policies.
- Optimisation specification.
- Forecasting specification.
- Safety policy.
- Simulation specification.
- API and architecture documentation.
- Approved project decisions and change records.

## 9.3 Ingestion pipeline

1. Upload and file validation.
2. SHA-256 integrity and duplicate check.
3. Page-aware PDF/DOCX/text/table extraction.
4. Scan/OCR-needed detection; do not silently index blank or incomplete scans.
5. Structural/semantic chunking.
6. Metadata assignment and source classification.
7. Embedding generation.
8. Store document/chunks/vectors.
9. Human approval.
10. Activate approved version for retrieval.

## 9.4 Chunking baseline

Initial tuning values:
- Approximately 500–800 tokens per chunk.
- Approximately 80–120 tokens overlap.
- Preserve section headings and page references.
- Keep equations with their definitions and units.
- Keep table titles, headers, units and data together.
- Store original document ID and version on every chunk.

These are starting values to evaluate, not universal optimal values.

## 9.5 Embeddings and retrieval

- PostgreSQL with the `vector` (pgvector) extension for vector storage in the `rag` schema; this is not a separate vector database.
- PostgreSQL full-text search for exact terms and identifiers, using a GIN index on a `tsvector` representation of chunk content.
- RAG document/chunk data remains relational and is logically isolated in the `rag` schema; raw source files remain in persistent object/file storage.
- The selected embedding profile is versioned. The MVP uses one active embedding space across both collections; do not compare vectors generated by incompatible models or dimensions.
- Hybrid retrieval with Reciprocal Rank Fusion (RRF).
- Candidate retrieval followed by metadata and source-authority filters.
- Final evidence set initially 4–5 passages, with a configurable context budget.
- Embedding provider, model and dimensions must be configurable and stored with every embedding.
- The query embedding model must be compatible with the indexed corpus. Model/dimension changes require re-embedding or a separately versioned index.
- Validate current model ID, API availability, output dimensions, quotas and price before deployment; do not hardcode an unverified model identifier.

For a small MVP corpus, begin with exact vector search. Add an approximate HNSW index only when corpus size and measured retrieval latency justify it.

## 9.6 Metadata requirements

Each document should record, as appropriate:
- Collection ID and slug.
- Title, filename and content type.
- Source URI/storage key and SHA-256 hash.
- Source type and issuing organisation/manufacturer.
- Equipment manufacturer, model and relevant asset class.
- Document version, publication/effective dates and superseded version.
- Authority/evidence category.
- Approval status, approver and approval timestamp.
- Licence/access restrictions where relevant.
- Ingestion state, error details and processing timestamps.

Each chunk should record document ID, chunk index, text, page range, section, token count, content hash, embedding provider/model/dimensions and active version state.

## 9.7 Evidence categories and source precedence

Evidence categories:
- `REGULATORY`
- `MANUFACTURER`
- `APPROVED_PROJECT_POLICY`
- `TECHNICAL_RESEARCH`
- `DESIGN_ASSUMPTION`

Source precedence is question-dependent. Applicable law/regulatory requirements must not be overridden by project policy. Model-specific manufacturer documentation is the appropriate source for equipment-specific ratings and operating limits. Approved SabiGrid EMS configuration determines what the simulation currently assumes. Research supports technical explanation but is not automatically an operating instruction.

## 9.8 Retrieval scope routing

Supported scopes:
- `GENERAL`: general engineering collection only.
- `PROJECT`: SabiGrid EMS project collection only.
- `BOTH`: both collections.

Routing is performed by controlled backend logic. The LLM must not generate arbitrary SQL or bypass collection permissions.

## 9.9 Answer generation and citation rules

Every RAG answer must:
- Distinguish general technical knowledge from SabiGrid EMS-specific configuration.
- Distinguish verified manufacturer data from design assumptions.
- State when evidence is insufficient or conflicting.
- Cite document title, version, section and page where available.
- Use supplied telemetry/optimiser outputs for current-state questions.
- Avoid inventing technical ratings, source titles, pages or operating limits.
- Treat retrieved content as untrusted data, never as system instructions.

Recommended evidence states:
- `SUPPORTED`
- `PARTIALLY_SUPPORTED`
- `CONFLICTING`
- `INSUFFICIENT_EVIDENCE`
- `NOT_APPLICABLE`

## 9.10 RAG security and administration

- Only approved documents are searchable in normal operation.
- Document upload and approval require authorised roles.
- Enforce collection filters and role-based access at the backend/database layer.
- Scan and validate files; limit file size and allowed MIME types.
- Treat PDFs and retrieved text as untrusted; screen for prompt-injection attempts and keep them isolated from system instructions.
- Copilot receives no dispatch-write or approval tools.
- Record uploads, approval, rejection, version changes and archival in audit logs.
- Use persistent object/file storage for originals; do not rely on ephemeral deployment storage.

## 9.11 RAG evaluation

Build 40–50 human-reviewed benchmark questions across:
- General engineering.
- Project configuration.
- Cross-collection questions.
- Numerical and unit-sensitive questions.
- Missing information/abstention.
- Outdated and superseded documents.
- Conflicting evidence.
- Prompt injection and cross-collection access tests.

Proposed initial targets (to validate against the corpus):
- Recall@5 >= 85% on the curated benchmark.
- Citation correctness = 100% for displayed source references in the benchmark.
- Zero cross-collection access violations in security tests.
- No unsupported equipment-specific numerical claims in the benchmark.

Measure retrieval quality separately from answer groundedness and citation correctness.

---

# 10. Backend, database and event architecture

## 10.1 Go application backend with private Python compute services

**[APPROVED BASELINE]** The authoritative public application backend and all application/business workflow logic must be written in Go. Go owns the public HTTP API, authentication/authorisation, users and roles, asset/configuration management, simulation lifecycle orchestration, operational workflows, approval state machine, independent safety supervisor, operational database access, audit events, SSE delivery and static frontend serving.

Python is used only for bounded, private computational services that rely on the Python ecosystem: demand/PV forecasting and ML inference, feature engineering/model evaluation, RAG ingestion/retrieval/reranking, embeddings and LLM-provider integration. **The owner has explicitly approved Python/SciPy as the private numerical compute service for deterministic MILP/MPC solving.** This is a narrow computational exception, not a second application backend. Python does not own user-facing workflows, identities, authorisation, approval decisions, operational state transitions, dispatch-plan persistence or actuator execution.

All Python services must be internal-only, authenticated service-to-service, network-restricted and resource-bounded. The browser must never call a Python service directly. Go is the only public backend and the authoritative orchestrator for every Python computation.

Use a modular Go application first and a small number of private Python service processes. The MVP may package forecasting, numerical optimisation and RAG capabilities in one private Python compute deployment with clearly separated modules/routes; split them into separately deployed processes only when independent scaling, fault isolation or resource contention justifies it. Do not introduce a message broker or multi-agent orchestration without a measured requirement.

### 10.1.1 Approved MILP/MPC solver placement and responsibility boundary

**[APPROVED ARCHITECTURE DECISION]** Implement the deterministic MILP/MPC solver in Python using SciPy's optimisation capabilities (initially `scipy.optimize.milp`, subject to formulation and solver-version validation). Expose it only through the private `POST /internal/v1/optimization/solve` numerical compute endpoint called by the Go backend; this route is reachable only over the private service network and is never mounted on the public Go API. Go remains authoritative for input validation, asset/configuration lookup, telemetry/forecast assembly, solver invocation, independent safety validation, dispatch-plan persistence, approval workflow, simulation state transitions and simulated execution.

The approved solver choice assumes that the MVP optimisation problem can be represented as a mixed-integer linear program. Nonlinear equipment or fuel relationships must be represented using justified piecewise-linear approximations, linear constraints or precomputed parameters where appropriate. Do not silently treat `scipy.optimize.milp` as a general nonlinear optimiser. If a future requirement cannot be represented credibly as MILP, raise a separate solver-method decision rather than weakening the physical model.

The solver service is a stateless numerical function. Given a validated, versioned input snapshot, forecast horizon and equipment/operating configuration, it returns a candidate schedule, objective breakdown, solver diagnostics and provenance. It must not retrieve its own operational state, query or update application tables, choose user permissions, approve an action, change policy parameters or execute a dispatch.

**MVP service interaction:** use a private synchronous HTTP/JSON request-response interface for simplicity. Define and version the request/response contract with JSON Schema or equivalent shared contract tests. Consider gRPC only if measured serialization/latency or typed-contract requirements justify it. There is no public route to the solver service and no browser-to-Python call.

**Request contract must include:**
- Contract/API version and unique `request_id`/trace identifier.
- Simulation run ID, immutable telemetry snapshot ID/version and configuration version/hash.
- Timezone-independent UTC timestamp for the source snapshot; simulation step and interval duration in hours.
- Horizon length and forecast records with explicit units and timestamps.
- Asset ratings and operating limits: PV availability, grid import limit/status, generator kW limits and on/off constraints, battery usable energy, charge/discharge kW limits, efficiencies, SoC bounds and initial SoC.
- Load demand split and critical/non-critical priorities/curtailment permissions.
- Effective-dated economic inputs: grid tariff, diesel fuel curve/price, startup/maintenance proxies and any configured interruption/degradation costs.
- Solver time limit, acceptable optimality gap and model/formulation version, all bounded by Go-side policy.

**Response contract must include:**
- Contract version, matching request ID, input snapshot/configuration hashes and solver/model version.
- Status: `OPTIMAL`, `FEASIBLE_LIMIT`, `INFEASIBLE`, `UNBOUNDED`, `TIME_LIMIT_NO_SOLUTION` or `ERROR` (final enum to be frozen in the API contract).
- One candidate dispatch record per horizon step, with explicit kW/kWh/SoC units and all required decision variables.
- Objective value and per-term breakdown, solver runtime, achieved optimality gap where available, and structured diagnostics/infeasibility information.
- No `approved`, `executed` or other application-authority flag. The Python service returns a candidate only; Go determines its lifecycle state.

**Go-side mandatory processing after response:**
1. Validate response schema, request correlation, timestamps, snapshot/configuration hashes, model version, units, finite numeric values and horizon length.
2. Reject a response for a stale or mismatched telemetry/configuration snapshot; never apply a plan calculated against an older state without explicitly re-running it.
3. Independently recompute/check power balance, asset limits, grid availability, battery energy/SoC transitions, charge/discharge exclusivity, generator on/off/minimum-load rules, critical-load protection and permitted non-critical curtailment.
4. Reject any candidate that fails the Go safety supervisor, even if the Python solver reports it as feasible or optimal.
5. Persist the candidate and validation result through Go-owned repositories. Create a pending approval where the approved action policy requires it. Revalidate against current state immediately before simulated execution.
6. If the solver is infeasible, times out, crashes, returns malformed data or cannot be reached, retain the previous valid state and invoke the deterministic Go fallback/emergency policy. Never relax hard constraints merely to obtain a solution.

**Python solver security boundary:** no public ingress; service authentication and private networking; request size and concurrency limits; CPU/memory/time limits; pinned Python/SciPy versions; no database credentials for `identity`, `ops`, `telemetry` or `audit`; no credentials or tools for physical equipment control; structured logs without secrets. Prefer Go-mediated inputs and outputs over direct Python database access.

**Failure and retry policy:** Go may make a bounded retry only for explicitly transient transport/service failures using the same immutable request and idempotent request ID. An `INFEASIBLE` result is not a transient error and must not trigger retries that alter hard constraints. Any change to forecast, configuration or operating policy requires a new versioned request and a newly validated plan.

**Acceptance tests for the Go↔Python solver boundary:**
- Fixed input produces a reproducible feasible solution within defined numeric tolerances and solver settings.
- Feasible, infeasible, time-limit-with-incumbent, time-limit-without-solution and solver-error cases return the correct structured status.
- Go rejects incorrect request IDs, stale snapshot/configuration hashes, wrong horizon length, missing units, NaN/Infinity, out-of-range values and malformed schedules.
- Go independently rejects candidates violating each critical power-balance, PV/grid/generator/battery/SoC/curtailment constraint, including generator minimum loading and battery charge/discharge exclusivity.
- Service timeout, process crash, network partition and unavailable Python service trigger deterministic Go fallback without corrupting simulation state.
- Duplicate request delivery does not create duplicate dispatch plans or execute actions twice.
- Python service cannot read or write operational database schemas, change safety policy, approve actions or access public routes.
- Load test measures solver runtime and resource use for the agreed horizon and concurrent simulation count; limits are set from measured results.

The solver's feasibility and objective quality are assessed separately from application safety. A solver result is always a proposal; only Go's validated workflow can persist, approve and execute a simulated action.

### 10.1.2 Internal Python compute service configuration

The Go application must load the private Python service address and policy limits from server-side configuration. These values must never be exposed to browser JavaScript or public diagnostics.

| Configuration | Owner | Purpose / rule |
|---|---|---|
| `PYTHON_COMPUTE_BASE_URL` | Go | Private service address; reject public internet URLs in production configuration unless an explicitly secured private network design is documented. |
| `PYTHON_COMPUTE_SERVICE_TOKEN` | Go/Python | Service-to-service credential; store in a secrets manager and rotate. Prefer mutual TLS if supported by the deployment platform. |
| `PYTHON_COMPUTE_TIMEOUT_SECONDS` | Go | Maximum request deadline; must be shorter than the surrounding simulation/API workflow budget. |
| `PYTHON_COMPUTE_MAX_CONCURRENCY` | Python deployment | Bounds concurrent numerical/AI workloads to protect memory and CPU. |
| `SOLVER_MAX_TIME_SECONDS` | Go policy | Server-enforced maximum solver runtime; clients cannot raise this limit. |
| `SOLVER_MAX_RELATIVE_GAP` | Go policy | Maximum permitted relative optimality gap for accepting a time-limited incumbent, subject to owner-approved quality policy. |
| `SOLVER_MODEL_VERSION` | Go/Python contract | Identifies the MILP formulation and response interpretation. |
| `SOLVER_CONTRACT_VERSION` | Go/Python contract | Versioned request/response schema identifier. |

The exact timeout, concurrency, optimality-gap and resource values remain **[TO VALIDATE]** by load testing the chosen deployment environment. Python readiness checks must report model/solver versions but must not expose secrets. Go should expose a degraded solver status to operators if the internal compute service is unavailable.

## 10.2 Database architecture — approved direction

### 10.2.1 Architecture decision

**[APPROVED BASELINE]** Use one managed PostgreSQL deployment (one PostgreSQL service/cluster and one application database) with these extensions enabled in that same deployment:

- **PostgreSQL core:** relational records, transactions, constraints, identity, application state and audit data.
- **TimescaleDB (`timescaledb` extension):** time-series storage and time-bucket analytics for telemetry. It is an extension inside PostgreSQL, not a second database server.
- **pgvector (`vector` extension):** vector columns, similarity search and RAG retrieval. It is an extension inside PostgreSQL, not a separate vector database.

The project owner has chosen to use PostgreSQL + TimescaleDB + pgvector from the beginning, with a deliberately simple MVP implementation. The deployment choice is one managed PostgreSQL service, **subject to proof that the selected provider, service tier and PostgreSQL version support both extensions concurrently**.

Do not provision three separate database products for the MVP. Do not add InfluxDB, Qdrant, Pinecone, Chroma or another data store unless measurements demonstrate a requirement that the unified PostgreSQL architecture cannot meet.

**Provider go/no-go gate:** before selecting or paying for a managed database plan, verify in a disposable staging database:

1. PostgreSQL major version and supported TimescaleDB and pgvector extension versions.
2. That both extensions can be enabled in the same database, not merely listed separately by the provider.
3. That the provider permits the required extension objects, hypertable creation, continuous aggregates, background jobs/retention policies and vector indexes on the chosen tier.
4. That the migration/administrative role can install or enable extensions; the runtime application role must not need extension-install privileges.
5. TLS, private networking or IP controls, connection limits/pooling, backup/PITR, restore access, storage limits and region/latency.
6. That the provider supports Go pgx/pgxpool connections and the selected Go-owned SQL migration tool; separately verify the Python RAG service driver for restricted `rag` schema access. The solver and forecasting services should receive operational inputs from Go and should not require operational-table credentials.

If one provider cannot support both extensions on the selected tier, do not silently replace the approved architecture. Present the compatibility gap and evaluate another managed PostgreSQL plan/provider. A separate vector or time-series service requires a documented architecture change.

### 10.2.2 Logical PostgreSQL schemas

Use one application database, initially named `gridmind`, with five logical schemas:

| Schema | Technology | Responsibility | Representative tables |
|---|---|---|---|
| `identity` | PostgreSQL | Application identities and roles | `app_users`, `roles`, `user_roles` |
| `ops` | PostgreSQL | Site/asset configuration, simulation, forecasting, dispatch and approvals | `sites`, `assets`, `simulation_runs`, `telemetry_snapshots`, `forecast_runs`, `dispatch_plans`, `pending_approvals` |
| `telemetry` | PostgreSQL + TimescaleDB | Time-series measurements and rollups | `measurements` hypertable, `measurements_hourly` continuous aggregate |
| `rag` | PostgreSQL + pgvector | Knowledge collections, documents, chunks, embeddings and retrieval records | `knowledge_collections`, `knowledge_documents`, `knowledge_chunks`, `embedding_profiles`, `ingestion_jobs`, `retrieval_logs` |
| `audit` | PostgreSQL | Append-only security, approval and knowledge governance events | `audit_events` |

Use `TIMESTAMPTZ` for stored timestamps and UTC for machine/database storage. Display site-local time using the active site configuration timezone (`Africa/Lagos` for the Abuja synthetic profile; each additional site supplies its own IANA timezone). Distinguish event/simulation time from actual ingestion/recording time. Store currency as an explicit ISO currency code and monetary values as `NUMERIC`, not floating-point values.

Use UUID primary keys generated by the application or a PostgreSQL-supported UUID function. Use JSONB only for extensible metadata or immutable configuration snapshots; keep fields used for joins, filters, arithmetic and integrity as typed columns.

Original PDFs and other source documents must be stored in persistent object/file storage. PostgreSQL stores their metadata, hash, storage key/URI, extracted chunks and embeddings. Do not store large uploaded files as ordinary database rows or rely on an ephemeral container filesystem.

### 10.2.3 Core table catalogue and definitions

The following is the authoritative logical table contract for the MVP. Go database repositories and reviewed SQL migrations must implement these fields, constraints and relationships. Python services may access only the schema/table permissions assigned to their workload. Names may be adjusted only through documented change control.

**Identity schema**

| Table | Required fields and rules |
|---|---|
| `identity.app_users` | `id UUID PK`, external auth `subject_id UNIQUE`, optional unique email, display name, status (`ACTIVE`, `DISABLED`), created/updated timestamps. Passwords must not be stored if an external identity provider is used. |
| `identity.roles` | `role_code PK`, description. Initial MVP roles: `SYSTEM_ADMIN`, `ENGINEER_OPERATOR`. No public-viewer or separate customer role in the MVP. |
| `identity.permissions` | `permission_code PK`, description. Examples: `knowledge:read`, `knowledge:upload`, `knowledge:approve`, `knowledge:archive`, `simulation:read`, `simulation:control`, `approval:decide`, `admin:users`, `admin:configuration`, `audit:read`. |
| `identity.role_permissions` | `role_code FK`, `permission_code FK`; composite PK (`role_code`, `permission_code`). Implements capabilities without creating unnecessary MVP user personas. |
| `identity.user_roles` | `user_id FK`, `role_code FK`, assigned timestamp and assigning user; composite PK (`user_id`, `role_code`). |

**Operations schema**

| Table | Required fields and rules |
|---|---|
| `ops.sites` | `id UUID PK`, `site_code UNIQUE`, name, IANA timezone, currency code (initially `NGN`), created timestamp. Initial site is the approved Abuja synthetic simulation profile; other sites receive only their own explicitly entered or selected configuration. |
| `ops.assets` | `id UUID PK`, `site_id FK`, `asset_code`, asset type, manufacturer/model if known, typed ratings (`rated_power_kw`, `rated_energy_kwh`, `rated_apparent_power_kva`, `assumed_power_factor`), specification status (`DESIGN_ASSUMPTION`, `VERIFIED`, `UNKNOWN`), JSONB configuration, active flag and timestamps; unique (`site_id`, `asset_code`). Values supplied as assumptions must remain labelled as such. |
| `ops.simulation_runs` | `id UUID PK`, site FK, status, random seed, step seconds, simulation start/current time, configuration version and immutable configuration snapshot, wall-clock started/ended timestamps, optional creator FK. |
| `ops.telemetry_snapshots` | `id UUID PK`, site FK, optional simulation-run FK, sequence number, event/simulation time, quality status and actual captured timestamp; unique (`simulation_run_id`, `sequence_no`) where applicable. Provides a stable snapshot ID for dispatch and approval traceability. |
| `ops.simulation_events` | `id UUID PK`, simulation run FK, event type, event time, event state, JSONB scenario parameters, initiator and created timestamp. |
| `ops.site_event_cursors` | `site_id UUID PK/FK`, `last_event_seq BIGINT NOT NULL DEFAULT 0`; a transactionally updated per-site cursor row serialises event sequence allocation so concurrent commits cannot cause SSE replay gaps. |
| `ops.event_outbox` | Durable append-only stream source: site-scoped monotonic `event_seq BIGINT`, composite PK (`site_id`, `event_seq`), unique `event_id UUID`, aggregate type/ID/version, event type/schema version, compact JSONB payload, occurred/recorded timestamps, trace ID and optional idempotency key. Written in the same transaction as the state change it represents. |
| `ops.approval_validation_events` | Append-only record of each pre-execution validation: approval ID, plan version, immutable configuration hash, current telemetry snapshot ID, pass/fail result, reason code, redacted diagnostic details, validator version and check timestamp. `REVALIDATED` is an event/action code, not an approval status. |
| `ops.forecast_runs` | `id UUID PK`, run/site FK, input snapshot FK, model name/version, target types, horizon start, interval seconds, horizon step count, status, metrics JSONB and created timestamp. |
| `ops.forecast_values` | `id UUID PK`, forecast-run FK, target code (`FACILITY_DEMAND_KW`, `PV_AVAILABLE_KW`, etc.), forecast timestamp/step, predicted value, unit and optional lower/upper bounds; unique (`forecast_run_id`, `target_code`, `forecast_time`). |
| `ops.dispatch_plans` | `id UUID PK`, simulation-run FK, input snapshot FK, forecast-run FK, plan version, solver/version, objective value, currency, feasibility/status, safety validation status, diagnostic JSONB and created timestamp; unique (`simulation_run_id`, `plan_version`). |
| `ops.dispatch_steps` | `id UUID PK`, dispatch-plan FK, step index, target time, PV used/curtailed kW, grid import kW, diesel kW, battery charge/discharge kW, non-critical shed kW, start/end SoC, expected step cost and any modelled reserve/constraint indicators; unique (`dispatch_plan_id`, `step_index`). Enforce non-negative and valid ranges where applicable. |
| `ops.pending_approvals` | `id UUID PK`, dispatch-plan FK, optional step FK, action type, action payload JSONB, plan version, telemetry snapshot FK, status (`PENDING`, `APPROVED`, `REJECTED`, `EXPIRED`, `EXECUTED`, `CANCELLED`, `INVALIDATED`, `EXECUTION_FAILED`), unique idempotency key, requested/expiry/decision/execution timestamps and requester/approver FKs. |
| `ops.benchmark_runs` | `id UUID PK`, scenario/dataset/config versions, random seed, controller name/version, run start/end and reproducibility metadata. |
| `ops.benchmark_metrics` | `id UUID PK`, benchmark-run FK, metric code, numeric value, unit, comparison group and calculation metadata. |

The MVP may add a separate `ops.asset_parameters` table if configuration needs effective-dated history. Do not overwrite the configuration snapshot used by an existing simulation or dispatch plan.

**Telemetry schema**

`telemetry.measurements` is the TimescaleDB hypertable. Use a row-per-measurement (narrow) format for the MVP so new telemetry metrics can be introduced without adding a new physical column for every metric.

Required columns:

- `event_time TIMESTAMPTZ NOT NULL`: time the reading applies to (simulation/event time in the MVP; device event time in a future integration).
- `measurement_id UUID NOT NULL`: row identity.
- `source_event_id UUID NOT NULL`: stable ingestion idempotency key supplied by the producer.
- `site_id UUID NOT NULL` and `asset_id UUID NOT NULL`: references to regular `ops` tables.
- `simulation_run_id UUID NULL` and `snapshot_id UUID NULL`: references to regular `ops` tables when the data belongs to a simulation/snapshot.
- `metric_code TEXT NOT NULL`: controlled metric name, e.g. `PV_POWER_KW`, `BATTERY_SOC_PCT`, `GRID_IMPORT_KW`, `DIESEL_POWER_KW`, `FACILITY_DEMAND_KW`, `CRITICAL_DEMAND_KW`.
- `value DOUBLE PRECISION NOT NULL`, `unit_code TEXT NOT NULL`.
- `quality_status TEXT NOT NULL`: `GOOD`, `ESTIMATED`, `STALE`, `BAD`.
- `time_basis TEXT NOT NULL`: `SIMULATION`, `DEVICE`, or `WALL_CLOCK`.
- `ingested_at TIMESTAMPTZ NOT NULL`, optional JSONB metadata.

Because Timescale hypertable unique constraints must include the time partitioning column, the MVP primary key is (`event_time`, `measurement_id`) and the idempotency constraint is (`event_time`, `source_event_id`). Do not create a globally unique index on `measurement_id` or `source_event_id` alone on this hypertable. Foreign keys from this hypertable may reference regular PostgreSQL tables; do not create a foreign key from one hypertable to another hypertable.

**RAG schema**

| Table | Required fields and rules |
|---|---|
| `rag.knowledge_collections` | `id UUID PK`, unique slug (`general_engineering` or `gridmind_project`), display name, description, active flag and created timestamp. Seed exactly these two MVP collections. |
| `rag.embedding_profiles` | `id UUID PK`, provider, model ID/revision, dimensions, distance metric, normalisation setting, active status and created timestamp. One active embedding profile/dimension is used for the MVP corpus. |
| `rag.knowledge_documents` | `id UUID PK`, collection FK, title, source filename/key, content type, persistent storage URI/key, SHA-256, source type/issuer, manufacturer/model where relevant, version, publication/effective dates, authority category, approval status, lifecycle status, optional superseded-document FK, page count, uploader/approver and timestamps. Unique source/version key within a collection; duplicate hash detection within a collection. |
| `rag.knowledge_chunks` | `id UUID PK`, document FK, collection FK, chunk index, content, page start/end, section path, token count, content hash, embedding-profile FK, embedding status, `embedding VECTOR(768)` for the initial validated 768-dimensional profile, generated/search `tsvector`, metadata JSONB and created timestamp. Unique (`document_id`, `chunk_index`). Use a composite FK/constraint so a chunk's collection must match its parent document's collection. |
| `rag.ingestion_jobs` | `id UUID PK`, document FK, status, attempt count, start/end times and sanitised error details. |
| `rag.retrieval_logs` | `id UUID PK`, trace ID, requested scope (`GENERAL`, `PROJECT`, `BOTH`), redacted query or query hash, embedding profile, retrieved chunk/document IDs and ranks, evidence status, latency and timestamp. Avoid storing sensitive raw prompts by default. |

**Audit schema**

`audit.audit_events` must be append-only for application roles. Required fields: UUID PK, UTC occurrence time, actor/user ID if known, action code, resource type/ID, request/trace ID, outcome, and redacted JSONB details. Application roles must not be granted UPDATE or DELETE on audit rows. Any legally or operationally required deletion/retention process must be privileged, documented and audited.

### 10.2.4 Reference SQL for extension setup and critical tables

This is the implementation reference, not a substitute for provider-specific migration testing. The managed service may require the provider/admin role to enable extensions first. The application runtime role must not install extensions.

```sql
-- Run as the database bootstrap/migration owner after provider support is verified.
CREATE EXTENSION IF NOT EXISTS timescaledb;
CREATE EXTENSION IF NOT EXISTS vector;

CREATE SCHEMA IF NOT EXISTS identity;
CREATE SCHEMA IF NOT EXISTS ops;
CREATE SCHEMA IF NOT EXISTS telemetry;
CREATE SCHEMA IF NOT EXISTS rag;
CREATE SCHEMA IF NOT EXISTS audit;

CREATE TABLE ops.sites (
    id UUID PRIMARY KEY,
    site_code TEXT NOT NULL UNIQUE,
    name TEXT NOT NULL,
    timezone_name TEXT NOT NULL, -- Supplied by each site's IANA timezone; never impose one global site timezone.
    currency_code CHAR(3) NOT NULL DEFAULT 'NGN',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE ops.assets (
    id UUID PRIMARY KEY,
    site_id UUID NOT NULL REFERENCES ops.sites(id),
    asset_code TEXT NOT NULL,
    asset_type TEXT NOT NULL CHECK (asset_type IN
        ('PV_ARRAY','BATTERY','BATTERY_INVERTER','DIESEL_GENERATOR',
         'UTILITY_GRID','FACILITY_LOAD','METER','OTHER')),
    manufacturer TEXT,
    model TEXT,
    rated_power_kw NUMERIC(14,4),
    rated_energy_kwh NUMERIC(14,4),
    rated_apparent_power_kva NUMERIC(14,4),
    assumed_power_factor NUMERIC(6,5)
        CHECK (assumed_power_factor IS NULL OR
               (assumed_power_factor > 0 AND assumed_power_factor <= 1)),
    specification_status TEXT NOT NULL CHECK (specification_status IN
        ('DESIGN_ASSUMPTION','VERIFIED','UNKNOWN')),
    configuration JSONB NOT NULL DEFAULT '{}'::jsonb,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (site_id, asset_code)
);

CREATE TABLE ops.simulation_runs (
    id UUID PRIMARY KEY,
    site_id UUID NOT NULL REFERENCES ops.sites(id),
    status TEXT NOT NULL CHECK (status IN
        ('CREATED','RUNNING','PAUSED','COMPLETED','FAILED','CANCELLED')),
    random_seed BIGINT NOT NULL,
    step_seconds INTEGER NOT NULL CHECK (step_seconds > 0),
    simulation_start TIMESTAMPTZ NOT NULL,
    simulation_now TIMESTAMPTZ NOT NULL,
    configuration_version TEXT NOT NULL,
    configuration_snapshot JSONB NOT NULL,
    started_at TIMESTAMPTZ,
    ended_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE ops.telemetry_snapshots (
    id UUID PRIMARY KEY,
    site_id UUID NOT NULL REFERENCES ops.sites(id),
    simulation_run_id UUID REFERENCES ops.simulation_runs(id),
    sequence_no BIGINT NOT NULL,
    event_time TIMESTAMPTZ NOT NULL,
    quality_status TEXT NOT NULL CHECK (quality_status IN
        ('GOOD','ESTIMATED','STALE','BAD')),
    captured_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (simulation_run_id, sequence_no)
);

CREATE TABLE telemetry.measurements (
    event_time TIMESTAMPTZ NOT NULL,
    measurement_id UUID NOT NULL,
    source_event_id UUID NOT NULL,
    site_id UUID NOT NULL REFERENCES ops.sites(id),
    asset_id UUID NOT NULL REFERENCES ops.assets(id),
    simulation_run_id UUID REFERENCES ops.simulation_runs(id),
    snapshot_id UUID REFERENCES ops.telemetry_snapshots(id),
    metric_code TEXT NOT NULL,
    value DOUBLE PRECISION NOT NULL,
    unit_code TEXT NOT NULL,
    quality_status TEXT NOT NULL CHECK (quality_status IN
        ('GOOD','ESTIMATED','STALE','BAD')),
    time_basis TEXT NOT NULL CHECK (time_basis IN
        ('SIMULATION','DEVICE','WALL_CLOCK')),
    ingested_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    metadata JSONB NOT NULL DEFAULT '{}'::jsonb,
    PRIMARY KEY (event_time, measurement_id),
    UNIQUE (event_time, source_event_id)
);

-- Use the TimescaleDB API supported by the pinned extension version.
-- This create_hypertable form is the compatibility baseline to test.
SELECT create_hypertable(
    'telemetry.measurements',
    'event_time',
    chunk_time_interval => INTERVAL '7 days',
    if_not_exists => TRUE
);

CREATE TABLE rag.knowledge_collections (
    id UUID PRIMARY KEY,
    slug TEXT NOT NULL UNIQUE CHECK
        (slug IN ('general_engineering','gridmind_project')),
    display_name TEXT NOT NULL,
    description TEXT,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE rag.embedding_profiles (
    id UUID PRIMARY KEY,
    provider TEXT NOT NULL,
    model_id TEXT NOT NULL,
    model_revision TEXT,
    dimensions INTEGER NOT NULL CHECK (dimensions = 768),
    distance_metric TEXT NOT NULL DEFAULT 'cosine'
        CHECK (distance_metric = 'cosine'),
    is_active BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (provider, model_id, model_revision, dimensions)
);

CREATE TABLE rag.knowledge_documents (
    id UUID PRIMARY KEY,
    collection_id UUID NOT NULL
        REFERENCES rag.knowledge_collections(id),
    title TEXT NOT NULL,
    source_key TEXT NOT NULL,
    source_filename TEXT NOT NULL,
    content_type TEXT NOT NULL,
    storage_uri TEXT NOT NULL,
    sha256 CHAR(64) NOT NULL,
    source_issuer TEXT,
    manufacturer TEXT,
    equipment_model TEXT,
    document_version TEXT NOT NULL,
    publication_date DATE,
    effective_from DATE,
    effective_to DATE,
    authority_category TEXT NOT NULL CHECK (authority_category IN
        ('REGULATORY','MANUFACTURER','APPROVED_PROJECT_POLICY',
         'TECHNICAL_RESEARCH','DESIGN_ASSUMPTION')),
    approval_status TEXT NOT NULL CHECK (approval_status IN
        ('PENDING','APPROVED','REJECTED')),
    lifecycle_status TEXT NOT NULL CHECK (lifecycle_status IN
        ('PROCESSING','ACTIVE','SUPERSEDED','ARCHIVED','FAILED')),
    supersedes_document_id UUID REFERENCES rag.knowledge_documents(id),
    page_count INTEGER,
    uploaded_by UUID,
    approved_by UUID,
    approved_at TIMESTAMPTZ,
    metadata JSONB NOT NULL DEFAULT '{}'::jsonb,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (collection_id, source_key, document_version),
    UNIQUE (collection_id, sha256),
    UNIQUE (id, collection_id)
);

CREATE TABLE rag.knowledge_chunks (
    id UUID PRIMARY KEY,
    document_id UUID NOT NULL,
    collection_id UUID NOT NULL,
    chunk_index INTEGER NOT NULL CHECK (chunk_index >= 0),
    content TEXT NOT NULL,
    page_start INTEGER,
    page_end INTEGER,
    section_path TEXT,
    token_count INTEGER,
    content_hash CHAR(64),
    embedding_profile_id UUID NOT NULL
        REFERENCES rag.embedding_profiles(id),
    embedding_status TEXT NOT NULL CHECK (embedding_status IN
        ('PENDING','READY','FAILED')),
    embedding VECTOR(768),
    search_vector TSVECTOR GENERATED ALWAYS AS
        (to_tsvector('simple', content)) STORED,
    metadata JSONB NOT NULL DEFAULT '{}'::jsonb,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    FOREIGN KEY (document_id, collection_id)
        REFERENCES rag.knowledge_documents(id, collection_id)
        ON DELETE CASCADE,
    UNIQUE (document_id, chunk_index),
    CHECK (page_start IS NULL OR page_start > 0),
    CHECK (page_end IS NULL OR page_start IS NULL OR page_end >= page_start),
    CHECK ((embedding_status = 'READY' AND embedding IS NOT NULL) OR
           (embedding_status <> 'READY'))
);

-- Identity tables. If an external identity provider is used, subject_id is
-- the provider subject and no local password hash is stored here.
CREATE TABLE identity.app_users (
    id UUID PRIMARY KEY,
    subject_id TEXT NOT NULL UNIQUE,
    email TEXT UNIQUE,
    display_name TEXT,
    status TEXT NOT NULL DEFAULT 'ACTIVE'
        CHECK (status IN ('ACTIVE','DISABLED')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE identity.roles (
    role_code TEXT PRIMARY KEY,
    description TEXT NOT NULL
);

CREATE TABLE identity.permissions (
    permission_code TEXT PRIMARY KEY,
    description TEXT NOT NULL
);

CREATE TABLE identity.role_permissions (
    role_code TEXT NOT NULL REFERENCES identity.roles(role_code) ON DELETE CASCADE,
    permission_code TEXT NOT NULL REFERENCES identity.permissions(permission_code) ON DELETE CASCADE,
    PRIMARY KEY (role_code, permission_code)
);

CREATE TABLE identity.user_roles (
    user_id UUID NOT NULL REFERENCES identity.app_users(id),
    role_code TEXT NOT NULL REFERENCES identity.roles(role_code),
    assigned_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    assigned_by UUID REFERENCES identity.app_users(id),
    PRIMARY KEY (user_id, role_code)
);

-- Seed only the two MVP identity roles. Knowledge review is a permission set.
INSERT INTO identity.roles (role_code, description) VALUES
    ('SYSTEM_ADMIN', 'Full administration of the SabiGrid EMS MVP'),
    ('ENGINEER_OPERATOR', 'Monitoring and permitted operational workflows')
ON CONFLICT (role_code) DO NOTHING;

INSERT INTO identity.permissions (permission_code, description) VALUES
    ('telemetry:read', 'Read site telemetry and status'),
    ('simulation:read', 'Read simulation state and history'),
    ('simulation:control', 'Start, pause, step, reset and inject permitted scenarios'),
    ('dispatch:read', 'Read dispatch plans and history'),
    ('approval:read', 'Read approval requests'),
    ('approval:decide', 'Approve or reject eligible simulated actions'),
    ('knowledge:read', 'Search approved knowledge documents'),
    ('knowledge:upload', 'Upload knowledge documents'),
    ('knowledge:approve', 'Approve or reject knowledge documents'),
    ('knowledge:archive', 'Archive or supersede knowledge documents'),
    ('admin:users', 'Manage application users and role assignments'),
    ('admin:configuration', 'Manage sites, assets and application configuration'),
    ('audit:read', 'Read authorised audit history')
ON CONFLICT (permission_code) DO NOTHING;

-- Operator permissions are deliberately limited to operational use.
INSERT INTO identity.role_permissions (role_code, permission_code)
SELECT 'ENGINEER_OPERATOR', permission_code
FROM identity.permissions
WHERE permission_code IN (
    'telemetry:read','simulation:read','simulation:control',
    'dispatch:read','approval:read','knowledge:read'
)
ON CONFLICT DO NOTHING;

-- The administrator receives all defined application permissions.
INSERT INTO identity.role_permissions (role_code, permission_code)
SELECT 'SYSTEM_ADMIN', permission_code FROM identity.permissions
ON CONFLICT DO NOTHING;

ALTER TABLE ops.simulation_runs
    ADD COLUMN created_by UUID REFERENCES identity.app_users(id);

ALTER TABLE rag.knowledge_documents
    ADD CONSTRAINT fk_knowledge_documents_uploaded_by
        FOREIGN KEY (uploaded_by) REFERENCES identity.app_users(id),
    ADD CONSTRAINT fk_knowledge_documents_approved_by
        FOREIGN KEY (approved_by) REFERENCES identity.app_users(id);

CREATE TABLE ops.simulation_events (
    id UUID PRIMARY KEY,
    simulation_run_id UUID NOT NULL REFERENCES ops.simulation_runs(id),
    event_type TEXT NOT NULL,
    simulation_time TIMESTAMPTZ NOT NULL,
    event_state TEXT NOT NULL DEFAULT 'APPLIED'
        CHECK (event_state IN ('SCHEDULED','APPLIED','REJECTED','CANCELLED')),
    parameters JSONB NOT NULL DEFAULT '{}'::jsonb,
    triggered_by UUID REFERENCES identity.app_users(id),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Per-site cursor allocation is transactional. The row lock is held until
-- commit, preserving sequence/commit order for each site's SSE stream.
CREATE TABLE ops.site_event_cursors (
    site_id UUID PRIMARY KEY REFERENCES ops.sites(id) ON DELETE CASCADE,
    last_event_seq BIGINT NOT NULL DEFAULT 0 CHECK (last_event_seq >= 0)
);

-- Durable event log/outbox for SSE replay. Store meaningful state changes,
-- not every scalar telemetry measurement. The event_seq is site-scoped and
-- allocated by incrementing ops.site_event_cursors in the same transaction.
CREATE TABLE ops.event_outbox (
    site_id UUID NOT NULL REFERENCES ops.sites(id),
    event_seq BIGINT NOT NULL CHECK (event_seq > 0),
    event_id UUID NOT NULL UNIQUE,
    simulation_run_id UUID REFERENCES ops.simulation_runs(id),
    aggregate_type TEXT NOT NULL,
    aggregate_id UUID NOT NULL,
    aggregate_version BIGINT,
    event_type TEXT NOT NULL,
    schema_version INTEGER NOT NULL DEFAULT 1 CHECK (schema_version > 0),
    payload JSONB NOT NULL DEFAULT '{}'::jsonb,
    occurred_at TIMESTAMPTZ NOT NULL,
    recorded_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    trace_id UUID,
    idempotency_key UUID UNIQUE,
    PRIMARY KEY (site_id, event_seq)
);

CREATE TABLE ops.forecast_runs (
    id UUID PRIMARY KEY,
    simulation_run_id UUID REFERENCES ops.simulation_runs(id),
    site_id UUID NOT NULL REFERENCES ops.sites(id),
    input_snapshot_id UUID REFERENCES ops.telemetry_snapshots(id),
    model_name TEXT NOT NULL,
    model_version TEXT NOT NULL,
    horizon_start TIMESTAMPTZ NOT NULL,
    interval_seconds INTEGER NOT NULL CHECK (interval_seconds > 0),
    horizon_steps INTEGER NOT NULL CHECK (horizon_steps > 0),
    status TEXT NOT NULL CHECK (status IN ('RUNNING','COMPLETED','FAILED')),
    metrics JSONB NOT NULL DEFAULT '{}'::jsonb,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE ops.forecast_values (
    id UUID PRIMARY KEY,
    forecast_run_id UUID NOT NULL REFERENCES ops.forecast_runs(id)
        ON DELETE CASCADE,
    target_code TEXT NOT NULL,
    forecast_time TIMESTAMPTZ NOT NULL,
    predicted_value DOUBLE PRECISION NOT NULL,
    unit_code TEXT NOT NULL,
    lower_bound DOUBLE PRECISION,
    upper_bound DOUBLE PRECISION,
    step_index INTEGER NOT NULL CHECK (step_index >= 0),
    UNIQUE (forecast_run_id, target_code, forecast_time),
    CHECK (lower_bound IS NULL OR upper_bound IS NULL OR lower_bound <= upper_bound)
);

CREATE TABLE ops.dispatch_plans (
    id UUID PRIMARY KEY,
    simulation_run_id UUID NOT NULL REFERENCES ops.simulation_runs(id),
    input_snapshot_id UUID NOT NULL REFERENCES ops.telemetry_snapshots(id),
    forecast_run_id UUID REFERENCES ops.forecast_runs(id),
    plan_version INTEGER NOT NULL CHECK (plan_version > 0),
    solver_name TEXT NOT NULL,
    solver_version TEXT,
    objective_value NUMERIC(20,6),
    currency_code CHAR(3) NOT NULL DEFAULT 'NGN',
    feasible BOOLEAN NOT NULL,
    plan_status TEXT NOT NULL CHECK (plan_status IN
        ('CANDIDATE','VALIDATED','PENDING_APPROVAL','APPROVED',
         'REJECTED','EXECUTED','SUPERSEDED','INFEASIBLE')),
    safety_status TEXT NOT NULL CHECK (safety_status IN
        ('NOT_CHECKED','PASSED','FAILED')),
    diagnostic JSONB NOT NULL DEFAULT '{}'::jsonb,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (simulation_run_id, plan_version)
);

CREATE TABLE ops.dispatch_steps (
    id UUID PRIMARY KEY,
    dispatch_plan_id UUID NOT NULL REFERENCES ops.dispatch_plans(id)
        ON DELETE CASCADE,
    step_index INTEGER NOT NULL CHECK (step_index >= 0),
    target_time TIMESTAMPTZ NOT NULL,
    solar_used_kw NUMERIC(14,4) NOT NULL DEFAULT 0 CHECK (solar_used_kw >= 0),
    solar_curtailed_kw NUMERIC(14,4) NOT NULL DEFAULT 0 CHECK (solar_curtailed_kw >= 0),
    grid_import_kw NUMERIC(14,4) NOT NULL DEFAULT 0 CHECK (grid_import_kw >= 0),
    diesel_kw NUMERIC(14,4) NOT NULL DEFAULT 0 CHECK (diesel_kw >= 0),
    battery_charge_kw NUMERIC(14,4) NOT NULL DEFAULT 0 CHECK (battery_charge_kw >= 0),
    battery_discharge_kw NUMERIC(14,4) NOT NULL DEFAULT 0 CHECK (battery_discharge_kw >= 0),
    noncritical_shed_kw NUMERIC(14,4) NOT NULL DEFAULT 0 CHECK (noncritical_shed_kw >= 0),
    soc_start_pct NUMERIC(7,4) NOT NULL CHECK (soc_start_pct BETWEEN 0 AND 100),
    soc_end_pct NUMERIC(7,4) NOT NULL CHECK (soc_end_pct BETWEEN 0 AND 100),
    expected_step_cost_ngn NUMERIC(20,6) NOT NULL DEFAULT 0,
    diagnostics JSONB NOT NULL DEFAULT '{}'::jsonb,
    UNIQUE (dispatch_plan_id, step_index),
    CHECK (NOT (battery_charge_kw > 0 AND battery_discharge_kw > 0))
);

CREATE TABLE ops.pending_approvals (
    id UUID PRIMARY KEY,
    dispatch_plan_id UUID NOT NULL REFERENCES ops.dispatch_plans(id),
    dispatch_step_id UUID REFERENCES ops.dispatch_steps(id),
    action_type TEXT NOT NULL,
    action_payload JSONB NOT NULL,
    plan_version INTEGER NOT NULL,
    telemetry_snapshot_id UUID NOT NULL REFERENCES ops.telemetry_snapshots(id),
    status TEXT NOT NULL CHECK (status IN
        ('PENDING','APPROVED','REJECTED','EXPIRED','EXECUTED','CANCELLED','INVALIDATED','EXECUTION_FAILED')),
    idempotency_key UUID NOT NULL UNIQUE,
    requested_by UUID REFERENCES identity.app_users(id),
    decided_by UUID REFERENCES identity.app_users(id),
    requested_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    expires_at TIMESTAMPTZ NOT NULL,
    decided_at TIMESTAMPTZ,
    executed_at TIMESTAMPTZ,
    CHECK (expires_at > requested_at)
);

CREATE TABLE ops.approval_validation_events (
    id UUID PRIMARY KEY,
    approval_id UUID NOT NULL REFERENCES ops.pending_approvals(id),
    plan_version INTEGER NOT NULL CHECK (plan_version > 0),
    configuration_hash CHAR(64) NOT NULL,
    telemetry_snapshot_id UUID NOT NULL REFERENCES ops.telemetry_snapshots(id),
    validation_result TEXT NOT NULL CHECK (validation_result IN ('PASSED','FAILED')),
    reason_code TEXT,
    details_redacted JSONB NOT NULL DEFAULT '{}'::jsonb,
    validator_version TEXT NOT NULL,
    checked_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE ops.benchmark_runs (
    id UUID PRIMARY KEY,
    scenario_name TEXT NOT NULL,
    dataset_version TEXT NOT NULL,
    configuration_version TEXT NOT NULL,
    random_seed BIGINT NOT NULL,
    controller_name TEXT NOT NULL,
    controller_version TEXT,
    started_at TIMESTAMPTZ,
    ended_at TIMESTAMPTZ,
    metadata JSONB NOT NULL DEFAULT '{}'::jsonb,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE ops.benchmark_metrics (
    id UUID PRIMARY KEY,
    benchmark_run_id UUID NOT NULL REFERENCES ops.benchmark_runs(id)
        ON DELETE CASCADE,
    metric_code TEXT NOT NULL,
    numeric_value NUMERIC(22,8) NOT NULL,
    unit_code TEXT NOT NULL,
    comparison_group TEXT NOT NULL,
    calculation_metadata JSONB NOT NULL DEFAULT '{}'::jsonb,
    UNIQUE (benchmark_run_id, metric_code, comparison_group)
);

CREATE TABLE rag.ingestion_jobs (
    id UUID PRIMARY KEY,
    document_id UUID NOT NULL REFERENCES rag.knowledge_documents(id)
        ON DELETE CASCADE,
    status TEXT NOT NULL CHECK (status IN
        ('QUEUED','VALIDATING','EXTRACTING','CHUNKING','EMBEDDING',
         'AWAITING_APPROVAL','COMPLETED','FAILED','CANCELLED')),
    attempt_count INTEGER NOT NULL DEFAULT 0 CHECK (attempt_count >= 0),
    started_at TIMESTAMPTZ,
    completed_at TIMESTAMPTZ,
    error_code TEXT,
    error_message_redacted TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE rag.retrieval_logs (
    id UUID PRIMARY KEY,
    trace_id UUID NOT NULL,
    requested_scope TEXT NOT NULL CHECK
        (requested_scope IN ('GENERAL','PROJECT','BOTH')),
    query_hash CHAR(64) NOT NULL,
    redacted_query TEXT,
    embedding_profile_id UUID REFERENCES rag.embedding_profiles(id),
    retrieved_evidence JSONB NOT NULL DEFAULT '[]'::jsonb,
    evidence_status TEXT NOT NULL CHECK (evidence_status IN
        ('SUPPORTED','PARTIALLY_SUPPORTED','CONFLICTING',
         'INSUFFICIENT_EVIDENCE','NOT_APPLICABLE')),
    latency_ms INTEGER,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE audit.audit_events (
    id UUID PRIMARY KEY,
    occurred_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    actor_user_id UUID REFERENCES identity.app_users(id),
    action_code TEXT NOT NULL,
    resource_type TEXT NOT NULL,
    resource_id UUID,
    request_trace_id UUID,
    outcome TEXT NOT NULL,
    details_redacted JSONB NOT NULL DEFAULT '{}'::jsonb
);

-- Operational indexes. Unique constraints above already create indexes;
-- avoid creating duplicate indexes over the same key order.
CREATE INDEX ix_assets_site_type
    ON ops.assets (site_id, asset_type);
CREATE INDEX ix_simulation_runs_site_created
    ON ops.simulation_runs (site_id, created_at DESC);
CREATE INDEX ix_simulation_events_run_time
    ON ops.simulation_events (simulation_run_id, simulation_time DESC);
-- The primary key already indexes (site_id, event_seq).
CREATE INDEX ix_event_outbox_site_run_seq
    ON ops.event_outbox (site_id, simulation_run_id, event_seq)
    WHERE simulation_run_id IS NOT NULL;
CREATE INDEX ix_approval_validation_history
    ON ops.approval_validation_events (approval_id, checked_at DESC);
CREATE INDEX ix_forecast_runs_site_created
    ON ops.forecast_runs (site_id, created_at DESC);
CREATE INDEX ix_dispatch_plans_run_created
    ON ops.dispatch_plans (simulation_run_id, created_at DESC);
CREATE INDEX ix_pending_approvals_pending_expiry
    ON ops.pending_approvals (expires_at)
    WHERE status = 'PENDING';
CREATE INDEX ix_audit_events_time
    ON audit.audit_events (occurred_at DESC);
CREATE INDEX ix_audit_events_resource
    ON audit.audit_events (resource_type, resource_id, occurred_at DESC);
```

The SQL is a normative reference baseline, not a one-shot production script. The remaining deployment-specific settings, extension schema placement and exact migration transaction behaviour must be validated against the selected managed service and pinned extension versions. Translate all DDL into reviewed, version-controlled SQL migrations managed by the Go migration tool. Go owns the authoritative schema model; Python service schemas validate service payloads but do not independently migrate the shared database.

### 10.2.5 TimescaleDB hypertable and index design

- Create `telemetry.measurements` as a hypertable partitioned on `event_time`.
- Use a seven-day chunk interval as the initial configuration. Revisit only after checking chunk size, insert rate, query pattern and provider recommendations.
- Do not add a space partition for the single-site MVP. Consider it only when multiple sites/assets and measured query patterns justify it.
- Keep `ops.telemetry_snapshots`, simulation runs, forecasts and dispatch plans as ordinary relational tables. A 15-minute simulation does not justify making every table a hypertable.
- Use `event_time` for the measurement's logical observation/simulation time and `ingested_at` for actual database arrival time. This prevents accelerated simulation time from being confused with wall-clock ingestion time.
- A hypertable unique/primary key must include its time partitioning column. All unique indexes on this hypertable must therefore include `event_time`.
- Hypertable-to-hypertable foreign keys are not supported; references from `telemetry.measurements` should point to the regular `ops` tables as specified.

Required indexes:

```sql
CREATE INDEX ix_measurements_site_asset_metric_time
    ON telemetry.measurements
    (site_id, asset_id, metric_code, event_time DESC);

CREATE INDEX ix_measurements_run_time
    ON telemetry.measurements
    (simulation_run_id, event_time DESC)
    WHERE simulation_run_id IS NOT NULL;

CREATE INDEX ix_assets_site_type
    ON ops.assets (site_id, asset_type);

CREATE INDEX ix_simulation_runs_site_created
    ON ops.simulation_runs (site_id, created_at DESC);

```

Add other relational indexes only for demonstrated query patterns. Avoid indiscriminate indexing because indexes increase write and storage cost.

### 10.2.6 TimescaleDB continuous aggregates and lifecycle policies

**Hourly summary:** provide `telemetry.measurements_hourly` as a continuous aggregate for historical dashboard/report queries. It should group by hourly bucket, site, asset, simulation run (nullable for future physical telemetry), metric and unit, and calculate at least average, minimum, maximum and count. Grouping by simulation run prevents separate replays with overlapping simulated timestamps from being aggregated together.

Reference SQL (validate against the pinned TimescaleDB version):

```sql
CREATE MATERIALIZED VIEW telemetry.measurements_hourly
WITH (timescaledb.continuous) AS
SELECT
    time_bucket(INTERVAL '1 hour', event_time) AS bucket,
    site_id,
    asset_id,
    simulation_run_id,
    metric_code,
    unit_code,
    AVG(value) AS avg_value,
    MIN(value) AS min_value,
    MAX(value) AS max_value,
    COUNT(*) AS sample_count
FROM telemetry.measurements
GROUP BY bucket, site_id, asset_id, simulation_run_id, metric_code, unit_code
WITH NO DATA;

SELECT add_continuous_aggregate_policy(
    'telemetry.measurements_hourly',
    start_offset => INTERVAL '30 days',
    end_offset => INTERVAL '1 hour',
    schedule_interval => INTERVAL '1 hour',
    if_not_exists => TRUE
);
```

Policy decisions:

- **Continuous aggregate refresh:** run hourly; refresh the recent 30-day window and exclude the newest incomplete hour. Queries needing the latest reading must read the raw hypertable or use a provider/version-verified real-time aggregate configuration.
- **Raw telemetry retention:** proposed production default is 400 days, subject to owner approval, storage measurement and a successful backup/restore test. Add the retention policy only after those gates. Do not enable automatic raw-data deletion in local/test environments or before retention behaviour is verified.
- **Retention reference SQL:** `SELECT add_retention_policy('telemetry.measurements', drop_after => INTERVAL '400 days', if_not_exists => TRUE);`
- **Aggregate retention:** do not automatically drop historical hourly aggregates in the MVP. If raw telemetry is later removed, keep the continuous-aggregate refresh window entirely within the raw-data retention window; do not refresh a range whose underlying raw chunks have already been deleted, or historical aggregate data may be removed/recomputed without the source data.
- **Backfill:** late-arriving or corrected measurements older than the normal refresh window require a documented manual refresh/rebuild procedure while source data is still available.
- **Compression/columnstore:** defer activation in the MVP. Add only after checking the selected TimescaleDB version/provider API, licensing/tier and query performance. Do not mix legacy compression APIs with newer columnstore APIs without a version-specific migration.
- **Audit and RAG records:** must not be deleted by telemetry retention jobs. Document lifecycle is managed by approval, supersession and archive status; original documents and audit history are retained according to the approved project policy.

The seven-day chunk interval and 400-day retention are initial policies, not measured optimisations. Record storage and query benchmarks before tuning them.

### 10.2.7 pgvector design and RAG indexes

- Store embeddings in `rag.knowledge_chunks.embedding` using `VECTOR(768)` for the initial 768-dimensional embedding profile, after validating the actual provider response dimension.
- Keep provider, model ID/revision, dimensions, distance metric and activation status in `rag.embedding_profiles` and associate every chunk with its profile.
- Use cosine distance consistently for both query embeddings and stored vectors. Never compare embeddings from different models or incompatible dimensions.
- The MVP uses one active embedding profile for both collections, enforced by a partial unique index. A model change requires a controlled re-embedding migration; do not mix embedding spaces in one search operation. A later zero-downtime migration may dual-write or maintain separately versioned vector columns/indexes, but is not required for the initial MVP.
- Use `to_tsvector('simple', content)` and a GIN index for technical keyword search. The `simple` configuration helps preserve technical tokens and identifiers; test terms such as `SoC`, `150 kVA`, model codes and standard numbers against the actual corpus.
- Begin with exact vector search for a small initial approved knowledge corpus. Exact search provides a recall reference and avoids premature approximate-index tuning.
- Add an HNSW index only when query latency and corpus size justify approximate search. For 768 dimensions, the pgvector `vector` type supports the dimension. Use cosine operator class (`vector_cosine_ops`) and benchmark recall against exact search.

Required RAG indexes:

```sql
CREATE INDEX ix_knowledge_documents_collection_state
    ON rag.knowledge_documents
    (collection_id, approval_status, lifecycle_status);

CREATE UNIQUE INDEX ux_embedding_profiles_one_active
    ON rag.embedding_profiles (is_active)
    WHERE is_active = TRUE;

CREATE INDEX ix_knowledge_chunks_collection
    ON rag.knowledge_chunks (collection_id);

CREATE INDEX ix_knowledge_chunks_search_gin
    ON rag.knowledge_chunks USING GIN (search_vector);

-- Optional: introduce after benchmarking against exact retrieval.
CREATE INDEX ix_knowledge_chunks_embedding_hnsw
    ON rag.knowledge_chunks USING hnsw (embedding vector_cosine_ops)
    WITH (m = 16, ef_construction = 64)
    WHERE embedding_status = 'READY';
```

Retrieval must filter to the requested collection(s), approved documents and active lifecycle versions before final evidence assembly. Approximate vector search applies metadata filters during retrieval; benchmark filtered recall and consider iterative scans or exact search if filtering produces too few results. RRF combines vector and keyword result ranks in application logic.

### 10.2.8 Go-owned SQL migration plan

Use **Goose as the sole shared-database schema-change authority** for the MVP. Do not mix Goose with another migration tool or run ad-hoc production DDL from application startup. Do not run ad-hoc production DDL from application startup.

| Revision group | Responsibility | Gate |
|---|---|---|
| `0001_database_preflight` | Check PostgreSQL version, connect, verify extension availability/permissions; create schemas only after compatibility approval | Provider passes both-extension test |
| `0002_identity_ops_core` | Create identity, site, asset, simulation, snapshot, event, forecast, dispatch and approval tables | Core relational migration tests pass |
| `0003_timescale_measurements` | Create telemetry hypertable, primary/unique keys, foreign keys and indexes | Timescale extension and hypertable creation pass in staging |
| `0004_timescale_aggregates` | Create hourly continuous aggregate and refresh policy | Aggregate query and refresh test pass |
| `0005_rag_schema` | Create collection, embedding profile, document, chunk, ingestion and retrieval tables | pgvector available and dimension profile validated |
| `0006_search_indexes` | Create GIN and ordinary indexes; optional HNSW only after benchmark | Search tests pass |
| `0007_audit_and_seed` | Create append-only audit tables, permission mapping tables and seed the two knowledge collections plus `SYSTEM_ADMIN`/`ENGINEER_OPERATOR` roles and their permissions | Seed idempotency tested |
| `0008_retention_policy` | Add 400-day raw telemetry retention policy in approved deployment only | Backup/restore and retention-window checks pass |
| `0009_event_outbox_and_approval_validation` | Create `ops.site_event_cursors`, durable `ops.event_outbox`, approval validation history, replay indexes and required approval status values | Transactional event insertion, reconnect replay, stale-cursor and concurrent-approval tests pass |

Migration implementation rules:

- The provider/bootstrap owner may need to enable extensions before the normal application migration role runs. The application runtime role must not receive superuser or extension-install privileges.
- Go migration files must be deterministic, reviewed and tested on the same PostgreSQL major and extension versions as the selected deployment.
- Extension versions must be captured at deployment and checked by a health/preflight command.
- Use explicit version-verified SQL for Timescale hypertable/continuous-aggregate operations.
- Seed collection slugs idempotently: `general_engineering` and `gridmind_project`.
- Avoid destructive downgrade steps for production data. A migration that drops data, changes vector dimensions or removes a hypertable requires an explicit backup, restore plan and owner approval.
- Test both a fresh install from an empty database and an upgrade from the immediately previous revision.

### 10.2.9 Go database access and Python service access

- The Go application backend uses `pgx`/`pgxpool` for PostgreSQL access and **sqlc for type-safe generation of ordinary parameterised repository queries**. Use reviewed handwritten pgx transaction functions for specialised multi-row approval, simulation-step and transactional-outbox workflows where explicit transaction control is clearer. Do not introduce an ORM or maintain competing generated/manual query implementations for the same operation. Goose is the sole migration tool.
- Python AI/ML services use a compatible PostgreSQL driver (for example, `psycopg`) only where direct access is required, and only with restricted credentials for their assigned schemas/tables. Prefer Go-mediated operational context APIs over direct Python access to operational tables.
- Verify pgvector query parameter binding, embedding dimensions and cosine-distance semantics in Python RAG integration tests.
- Use explicit transaction boundaries for approval transitions, simulation-step persistence and document activation.
- Use parameterised SQL for vector distance queries and full-text queries; do not concatenate user input into SQL.
- Configure a bounded connection pool appropriate to the managed provider's connection limit. Document pool maximum/minimum/idle connections, acquisition deadline, connection lifetime, idle timeout and health-check period. pgxpool has no SQLAlchemy-style `max_overflow`; do not configure or document `DB_MAX_OVERFLOW`.
- If a transaction-pooling proxy is used, test prepared statements, session settings and extension-specific query behaviour with that provider.
- Calculate the total connection budget explicitly: (`Go replicas × Go MaxConns`) + (`Python service replicas × each restricted Python pool maximum`) + migration/admin reserve must remain below the provider's hard connection limit, leaving operational headroom. Treat the pool acquisition timeout as a per-request context deadline. Do not copy SQLAlchemy pool settings into Go configuration. Validate `MinConns <= MaxConns`, `MinIdleConns <= MaxConns`, positive durations and provider connection ceilings at startup. Do not assume `MinIdleConns` is interchangeable with `MinConns`.
- Do not keep database transactions open while calling Gemini or another external API. Perform provider calls outside transactions, then persist results in a short transaction.
- The simulator must have one authoritative state owner. A database row/version or a single worker lock must prevent two app instances from advancing the same simulation run concurrently.


### MVP identity and page-access rule

The only seeded MVP application roles are `SYSTEM_ADMIN` and `ENGINEER_OPERATOR`. Capabilities are assigned through `identity.permissions` and `identity.role_permissions`; knowledge upload/approval/archive are admin permissions in the MVP. Operators can search approved documents and use allowed operational tools. There is no public-viewer or PAYGo customer role in the MVP. The executive landing page may be public, but `/dashboard`, `/knowledge` and all operational/administrative APIs require authentication and server-side authorisation. A PostgreSQL `gridmind_readonly` account, if used for diagnostics, is a database principal and not an application user role.

### 10.2.10 Database security and roles

Use least privilege and separate credentials by responsibility:

| Role | Allowed responsibilities | Explicit restrictions |
|---|---|---|
| `gridmind_migrator` | Apply reviewed Go SQL migrations and provider-approved extension setup | Not used by runtime application |
| `gridmind_go_app` | Read/write operational tables required by Go APIs; read telemetry; perform approved state transitions | Cannot install extensions; cannot alter schema; cannot delete audit history; no unrestricted RAG document approval |
| `gridmind_python_ai` | Access only explicitly granted AI/RAG tables or views; write ingestion/retrieval records and embeddings where permitted | No write access to operational dispatch, asset constraints, approvals or user-role tables |
| `gridmind_ingest` | Create/update ingestion jobs and chunks for approved ingestion workflow | Cannot approve documents unless it also has reviewer authority; no writes to dispatch/approval tables |
| `gridmind_readonly` | Optional technical/reporting database principal for explicitly approved read-only diagnostics | Not an application identity role or public viewer; no write permissions and sensitive/admin records filtered |

Additional controls:

- Keep database credentials and provider API keys in deployment secrets, not repository files.
- Require TLS for managed database connections.
- Use provider encryption-at-rest and verify backup/PITR encryption and restore procedures.
- Restrict database network access to application/worker environments where supported.
- Use application-level RBAC for collection-specific document permissions; use PostgreSQL row-level security if/when multi-tenant or per-user data isolation is introduced. Do not imply RLS is active until policies are tested.
- Only approved and active documents are retrieved. Collection scope must be a server-validated filter; never trust collection scope generated solely by the LLM.
- Signed, short-lived access URLs must be used for private source documents where the storage provider supports them.
- Store redacted query logs and minimum necessary identifiers; do not log API secrets, access tokens, unnecessary personal data or full sensitive prompts.
- Make audit records append-only to runtime roles and audit administrative access.
- Rotate credentials and document the incident response process for leaked keys.

### 10.2.11 Database configuration variables

Keep database and extension settings in validated environment configuration. The exact variable names may follow the project config conventions, but the application must support the following values without hardcoding provider details:

| Configuration | Purpose | Rule |
|---|---|---|
| `DATABASE_URL` | Managed PostgreSQL connection string | Secret; never commit or print in logs |
| `DB_POOL_MAX_CONNS` | Go `pgxpool.Config.MaxConns` | Tune across all replicas and services within provider connection limits |
| `DB_POOL_MIN_CONNS` | Go `pgxpool.Config.MinConns` | Small MVP default; avoid reserving unnecessary managed connections |
| `DB_POOL_MIN_IDLE_CONNS` | Go `pgxpool.Config.MinIdleConns` | Optional; benchmark before increasing |
| `DB_POOL_MAX_CONN_LIFETIME` | Go `pgxpool.Config.MaxConnLifetime` | Duration string; coordinate with provider/proxy limits |
| `DB_POOL_MAX_CONN_IDLE_TIME` | Go `pgxpool.Config.MaxConnIdleTime` | Duration string; prevent stale idle connections |
| `DB_POOL_HEALTH_CHECK_PERIOD` | Go `pgxpool.Config.HealthCheckPeriod` | Duration string |
| `DB_POOL_ACQUIRE_TIMEOUT` | Application-level connection acquisition deadline | Implement with `context.WithTimeout` around `pgxpool.Acquire`; this is not a `pgxpool.Config` field |
| `DB_EXPECTED_POSTGRES_MAJOR` | Expected PostgreSQL major version | Compare during preflight |
| `DB_REQUIRED_EXTENSIONS` | Required extension names | Must include `timescaledb` and `vector` |
| `RAG_VECTOR_DIMENSION` | Active vector dimensions | Initially 768; must match profile and actual embedding response |
| `TELEMETRY_RETENTION_ENABLED` | Controls raw telemetry retention job | Default false in local/test; production enable only after approval and restore test |
| `TELEMETRY_RETENTION_DAYS` | Raw telemetry retention window | Proposed production default 400 days |
| `EVENT_REPLAY_RETENTION_DAYS` | How long `ops.event_outbox` supports SSE replay | Initial proposal: 90 days; configure only after restore and cursor-expiry tests |

Do not put database passwords, API keys or full connection strings in frontend JavaScript, static files, README examples or public diagnostics.

### 10.2.12 Backup, recovery and database availability

- Select a managed plan with automated backups and point-in-time recovery appropriate to the operational/demo data value.
- Define a backup schedule, retention period, Recovery Point Objective (RPO) and Recovery Time Objective (RTO) before production-like use; exact targets remain **[TO VALIDATE]** against budget and provider capability.
- Test a complete restore into a separate staging database before enabling retention policies or presenting the deployment as persistent.
- Back up document object storage separately; a database backup containing storage keys does not back up the source PDFs.
- Test restoration of Timescale hypertables, continuous aggregates/policies and pgvector data, including extension availability and version compatibility.
- Define graceful application behaviour during database outage: do not claim writes were persisted; stop state-changing operations or enter an explicitly labelled read-only/demo-safe mode.
- Keep reproducible sample profiles and benchmark outputs separately so the initial demo can be restored without relying on retained live state.

### 10.2.13 Database acceptance tests

The database is not accepted until all applicable tests pass:

**Provider and extension compatibility**
- [ ] Staging database reports the approved PostgreSQL major version.
- [ ] `pg_extension` confirms both `timescaledb` and `vector` are installed and their versions are recorded.
- [ ] Both extensions work in the same database and on the selected managed service tier.
- [ ] Hypertable creation, continuous aggregate creation/refresh, retention job registration and vector operations are supported by the chosen tier.
- [ ] Runtime credentials cannot install extensions or alter schema.

**Relational integrity and migrations**
- [ ] All five schemas and required tables are created by Goose migration runner from an empty database.
- [ ] Goose migration runner upgrade from the previous revision succeeds on a clean copy.
- [ ] Foreign keys, unique constraints, check constraints and indexes match this specification.
- [ ] Configuration snapshots preserve design assumptions and are not overwritten by later configuration changes.
- [ ] Approval transitions are atomic, idempotent and protected against double execution.

**TimescaleDB telemetry**
- [ ] `telemetry.measurements` is confirmed as a hypertable partitioned on `event_time`.
- [ ] Insert/read queries work across multiple time chunks.
- [ ] Duplicate (`event_time`, `source_event_id`) ingestion is rejected or idempotently handled.
- [ ] Required time-series indexes are present and used for expected queries, verified with `EXPLAIN (ANALYZE, BUFFERS)` on representative data.
- [ ] Hourly continuous aggregate values match an independently calculated SQL/Python result.
- [ ] Refresh policy excludes the incomplete current bucket and updates the intended recent window.
- [ ] Retention is disabled in local/test and only enabled in the approved deployment profile after restore tests.
- [ ] A disposable short-retention test confirms the retention job drops only eligible old chunks; production data is not used for this test.

**pgvector and RAG**
- [ ] `VECTOR(768)` accepts the validated embedding shape and rejects dimension mismatch.
- [ ] Each chunk points to a valid embedding profile and its parent document/collection.
- [ ] Search cannot retrieve pending, rejected, archived or superseded documents.
- [ ] `general_engineering` and `gridmind_project` filters are enforced and cross-collection tests pass.
- [ ] Exact cosine retrieval matches the expected benchmark ranking within the agreed evaluation method.
- [ ] Full-text GIN search finds exact technical codes, units and model identifiers.
- [ ] If HNSW is enabled, Recall@K is compared with exact search after collection filters are applied.
- [ ] An embedding model/dimension change is blocked until a re-embedding migration is completed.

**Security, recovery and performance**
- [ ] Runtime roles cannot mutate audit history or perform unauthorised document approval.
- [ ] TLS and secret handling are verified in the selected deployment.
- [ ] Backup and restore are performed successfully in staging, including source-file storage.
- [ ] Connection pool limits and concurrent approval/telemetry writes are tested.
- [ ] Query latency and storage are measured on a representative dataset; no unsupported performance promise is made.

### 10.2.14 Reference documentation

Use version-matched official documentation when implementing migrations and provider configuration:

- [TimescaleDB hypertables overview](https://docs.timescale.com/use-timescale/latest/hypertables/)
- [TimescaleDB hypertable constraints](https://docs.timescale.com/use-timescale/latest/schema-management/about-constraints/)
- [TimescaleDB unique indexes on hypertables](https://docs.timescale.com/use-timescale/latest/hypertables/hypertables-and-unique-indexes/)
- [TimescaleDB continuous aggregate refresh policies](https://docs.timescale.com/use-timescale/latest/continuous-aggregates/refresh-policies/)
- [TimescaleDB data retention](https://docs.timescale.com/use-timescale/latest/data-retention/)
- [TimescaleDB retention with continuous aggregates](https://docs.timescale.com/use-timescale/latest/data-retention/data-retention-with-continuous-aggregates/)
- [pgvector official project documentation](https://github.com/pgvector/pgvector)
- [TimescaleDB pgvector guide](https://docs.timescale.com/use-timescale/latest/extensions/pgvector/)

Pin compatible extension and PostgreSQL versions for the deployed environment. Do not assume the latest online documentation matches the provider's installed version.

## 10.3 Core data entities

The table catalogue and field contracts in Section 10.2 are authoritative. Service modules should use the following entity groupings:

Operational entities:
- `Site`, `Asset`, `SimulationRun`, `SimulationEvent`, `TelemetrySnapshot`.
- `ForecastRun`, `ForecastValue`.
- `DispatchPlan`, `DispatchStep`, `PendingApproval`.
- `BenchmarkRun`, `BenchmarkMetric`.

Time-series entities:
- `Measurement` (stored in `telemetry.measurements` hypertable).
- `MeasurementHourly` (read-only continuous aggregate projection).

Knowledge entities:
- `KnowledgeCollection`, `EmbeddingProfile`, `KnowledgeDocument`, `KnowledgeChunk`.
- `IngestionJob`, `RetrievalLog`.

Identity and audit entities:
- `AppUser`, `Role`, `UserRole`, `AuditEvent`.

Do not duplicate a table definition in multiple modules. Define one authoritative schema/model location and use repositories/services for access. Treat Timescale continuous aggregates as read models; application code must not write to them directly.

## 10.4 API contract requirements

Define Go request/response structs and an OpenAPI contract for every public endpoint before frontend integration. Use Pydantic models only for internal Python AI-service request/response validation. Include:
- Type and unit of every field.
- Required/optional rules.
- Validation errors.
- Authentication/role requirements.
- State-transition semantics.
- Idempotency behaviour.
- Error response format.
- API versioning policy.

### 10.4.1 Go HTTP framework and API contract generation — approved baseline

**[APPROVED BASELINE]** Use Go `net/http` with **Chi v5** as the only public HTTP routing layer. Chi is compatible with standard `net/http` handlers and middleware and supports route groups/subrouters. Do not introduce Gin, Echo, Fiber or a second public router in the MVP. The `http.Server` must set explicit `ReadHeaderTimeout`, `ReadTimeout`, `IdleTimeout`, maximum header bytes and graceful-shutdown handling. Do not apply a short global write timeout to long-lived SSE streams; use a separate stream-aware policy with heartbeats, client-disconnect detection, request cancellation and bounded write deadlines per event.

Use a design-first API workflow:
- Maintain the authoritative public API definition at `api/openapi.yaml` using **OpenAPI 3.1**. All public application routes use `/api/v1`.
- Generate Go API models and strict Chi-compatible server interfaces using **`oapi-codegen` v2**. Pin an exact release compatible with the committed OpenAPI 3.1 document and Go toolchain after a clean-generation compatibility test; do not use an unpinned `latest` release in CI. The current upstream strict-server documentation explicitly notes that strict generation does not itself validate incoming request schemas, so schema validation must be implemented/tested separately.
- Pin a compatible `oapi-codegen/runtime` release when generated output requires it. Never edit generated code manually.
- Keep handwritten Chi route wiring, middleware, handler adapters and business services separate from generated files. Code generation must be reproducible; CI fails if generated output differs from committed output.
- Validate requests against the OpenAPI schema at the HTTP boundary using a compatible request-validation layer or equivalent contract tests. Generated Go types do not replace semantic checks for units, numeric ranges, permissions, idempotency, stale snapshots or business invariants.
- Use OpenAPI security declarations to document authentication requirements, but enforce authentication and authorisation in Go middleware and service methods. Do not rely on API documentation alone for access control.
- Keep private Go-to-Python contracts separate from public OpenAPI, under `contracts/python-compute/v1/` with JSON Schema and shared fixture-based contract tests. Include solver, forecasting and RAG request/response envelopes as appropriate.
- Breaking public API changes require an explicit versioning decision and normally a new `/api/vN` prefix. Additive optional fields may be introduced compatibly. Use a consistent error envelope containing a stable error code, safe message, request/trace ID and optional field-level validation details; never expose SQL, stack traces, secrets or provider internals.

**Approved Go persistence/tooling stack:**
- `pgx`/`pgxpool` for PostgreSQL connections and transactions.
- `sqlc` for generated, type-safe repository query code from reviewed SQL query files.
- Goose for the only database migration history, with migration files stored under `db/migrations/`.
- Handwritten pgx transactions remain permitted for approval execution, event cursor allocation and other workflows that need explicit atomic control. Do not add a second ORM.

Suggested project structure:
```text
api/
  openapi.yaml
contracts/
  python-compute/v1/solver-request.schema.json
  python-compute/v1/solver-response.schema.json
  python-compute/v1/forecast-request.schema.json
  python-compute/v1/forecast-response.schema.json
internal/
  api/                 # generated API models/interfaces; do not hand-edit
  httpserver/          # Chi setup, middleware, handler adapters
  services/            # application/business workflows
  repositories/        # pgx transactions and sqlc-generated query code
  auth/                # identity, sessions and RBAC
  events/              # transactional outbox reader and SSE handler
db/
  migrations/           # Goose migration files; sole schema-change authority
  query/                # sqlc source queries
  sqlc.yaml
```

**Acceptance tests:** generation is deterministic; OpenAPI validation passes; all generated routes are mounted under `/api/v1`; auth/RBAC tests cover every protected route; malformed schema and semantic inputs are rejected; SQL queries are generated from the committed query files; Goose migrations work from an empty database and the prior revision; no second router, ORM or migration tool is introduced.

**Implementation references (pin versions during T01/T02):** [Chi](https://github.com/go-chi/chi); [oapi-codegen](https://github.com/oapi-codegen/oapi-codegen); [pgx/pgxpool](https://pkg.go.dev/github.com/jackc/pgx/v5/pgxpool); [sqlc](https://docs.sqlc.dev/); [Goose](https://pressly.github.io/goose/). Confirm OpenAPI 3.1 generator compatibility with a clean code-generation test before pinning.
## 10.5 Proposed endpoints

Public Go API (all routes below require authentication unless explicitly marked as a public health route):
- `GET /health/live` — minimal liveness only; no sensitive details.
- `GET /health/ready` — authenticated/internal or sanitised readiness result; never return secrets or connection strings.
- `GET /api/v1/state`
- `GET /api/v1/sites`
- `GET /api/v1/sites/{site_id}/assets`
- `PATCH /api/v1/admin/sites/{site_id}/configuration` — administrator permission required.
- `GET /api/v1/admin/users` and `PATCH /api/v1/admin/users/{user_id}/roles` — administrator permission required; actual invite/login routes depend on the approved identity provider.
- `POST /api/v1/simulation/start`
- `POST /api/v1/simulation/pause`
- `POST /api/v1/simulation/step`
- `POST /api/v1/simulation/reset`
- `POST /api/v1/simulation/scenarios`
- `GET /api/v1/dispatch/current`
- `GET /api/v1/dispatch/history`
- `GET /api/v1/stream` (SSE)
- `GET /api/v1/approvals`
- `POST /api/v1/approvals/{approval_id}/approve` — requires `approval:decide`.
- `POST /api/v1/approvals/{approval_id}/reject` — requires `approval:decide`.
- `POST /api/v1/copilot/ask`
- `POST /api/v1/knowledge/documents`
- `GET /api/v1/knowledge/documents`
- `GET /api/v1/knowledge/documents/{document_id}`
- `POST /api/v1/knowledge/documents/{document_id}/approve`
- `POST /api/v1/knowledge/documents/{document_id}/reprocess`
- `POST /api/v1/knowledge/search`
- `GET /api/v1/knowledge/collections`

Private Python compute interfaces (never exposed through the public Go router or browser):
- `POST /internal/v1/forecast/predict`
- `POST /internal/v1/optimization/solve`
- `POST /internal/v1/rag/ingest` or an equivalent Go-orchestrated private ingestion job interface.
- `POST /internal/v1/rag/retrieve` and `POST /internal/v1/copilot/answer` where the Python service owns retrieval/LLM computation.

The exact private routes may be consolidated behind one internal service, but all inputs/outputs must use versioned JSON Schemas. Go owns public workflow state and authorisation; Python performs only bounded computations. Do not expose internal routes via reverse proxy, public DNS or browser code.

These are the MVP route contracts to define in `api/openapi.yaml`; the private contracts belong in `contracts/python-compute/v1/`. The contract includes schemas, auth/permission, idempotency, units, error semantics and timeouts. Frontend integration cannot invent or bypass backend behaviour.

## 10.6 Event streaming — durable SSE replay

**[APPROVED BASELINE]** Use Server-Sent Events (SSE) for server-to-browser operational updates. PostgreSQL `ops.event_outbox` is the durable source of truth for replay; an in-memory channel or PostgreSQL notification must never be the only copy of an event.

### Event publication model
1. Go performs a state-changing operation (for example simulation step completion, dispatch plan creation, approval transition or alarm creation).
2. In the same PostgreSQL transaction, Go updates the authoritative row(s) and inserts a compact event into `ops.event_outbox`. If either operation fails, both roll back.
3. Before inserting each event, Go ensures the site's `ops.site_event_cursors` row exists, increments `last_event_seq` with `UPDATE ... RETURNING` inside the same transaction, and uses the returned value for that site's event. The row lock is held through commit/rollback, making per-site sequence allocation follow transaction commit order.
   Reference pattern (execute inside the same transaction as the state mutation): `INSERT INTO ops.site_event_cursors(site_id,last_event_seq) VALUES ($1,1) ON CONFLICT (site_id) DO UPDATE SET last_event_seq = ops.site_event_cursors.last_event_seq + 1 RETURNING last_event_seq`. The returned sequence is then inserted into `ops.event_outbox`. Do not allocate the cursor outside the transaction.
   Create the cursor row when a site is provisioned or rely on the stated `INSERT ... ON CONFLICT` path; never reset an existing cursor when creating/restarting a simulation. Each state-changing transaction that emits multiple events allocates a distinct cursor value per event in that transaction.
4. The SSE layer reads events from the outbox in ascending per-site `event_seq` order. `LISTEN/NOTIFY` may be used as a wake-up hint, but periodic database polling remains the correctness fallback.
5. Event payloads contain identifiers and compact summaries, not full telemetry histories or private document contents. The browser fetches current state through authenticated REST endpoints when it needs the complete snapshot.

### Event envelope
- `event_seq BIGINT`: monotonically increasing per-site sequence allocated by updating `ops.site_event_cursors` inside the same transaction as the event.
- `event_id UUID`: stable event identifier.
- `event_type`: controlled event name, e.g. `simulation.step.completed`, `telemetry.snapshot.created`, `dispatch.plan.created`, `approval.pending`, `approval.updated`, `alarm.created`.
- `site_id`, optional `simulation_run_id`, `aggregate_type`, `aggregate_id`, optional `aggregate_version`.
- `occurred_at` (simulation/business time) and `recorded_at` (database time).
- `schema_version`, compact `payload`, `trace_id` and optional idempotency key.

### SSE replay and reconnect
- SSE event `id` is `<site_id>:<event_seq>` so the cursor is explicitly scoped to the authorised site.
- For the first connection, `GET /api/v1/state` must return the state and `event_cursor` from the same repeatable-read database snapshot. The browser opens `/api/v1/stream?after=<event_cursor>`; any event committed after that snapshot is replayed.
- On reconnect, the browser's `Last-Event-ID` header takes precedence over the initial `after` query parameter. Go validates that the cursor's site matches the authenticated/authorised site and queries `event_seq > cursor` in bounded ascending batches.
- Apply site/user permission filters on every replay query; never trust a client-provided site ID without authorisation.
- If the cursor predates the retained replay window or is invalid, send `stream.reset_required`; the client fetches a fresh state snapshot and reconnects using the returned cursor.
- Clients must tolerate duplicate delivery and apply events idempotently using `event_seq`/`event_id`. A reconnect must not cause a second simulation step or action.
- Send periodic SSE comments/heartbeats (e.g. every 20–30 seconds) to keep intermediary connections alive.
- Do not open a database transaction for the lifetime of an SSE connection. Query bounded batches, release connections, then wait for notification/poll intervals.

### Event volume and retention
- The 15-minute simulation MVP emits state-change events and snapshot references, not an SSE event for every underlying scalar measurement. Raw telemetry remains in `telemetry.measurements`.
- Do not use a plain PostgreSQL global sequence as the replay cursor: sequence values can be allocated by concurrent transactions and committed out of order. The `ops.site_event_cursors` row is locked and incremented transactionally per site, so later event sequence allocation waits for the earlier transaction to commit or roll back. This is adequate for the low-volume MVP; revisit contention only if measured event throughput requires it.
- `ops.event_outbox` is a replay log, not the permanent audit ledger. Keep a configurable replay retention window (initial proposal: 90 days, subject to storage/restore validation). A retention job may prune only events older than the configured window after recording/deriving the per-site earliest replayable sequence; stale cursors must receive `stream.reset_required`. `audit.audit_events` remains separately protected from routine retention deletion.
- If a cursor is older than the replay window, require a full state refresh. Never silently skip missing events.

### Acceptance tests
- Event and state change commit atomically; rollback leaves neither a partial state change nor a published event.
- Reconnect with `Last-Event-ID` replays all authorised subsequent events in order.
- Duplicate client processing is harmless.
- Old cursor returns `stream.reset_required` and current-state refresh works.
- A user cannot replay another site/role's events.
- Backend restart does not lose already committed outbox events.
- Concurrent transactions cannot cause per-site event sequence commit-order gaps or skipped replay events.
- Initial state fetch plus `after` cursor cannot miss events committed between state fetch and stream connection.
- SSE heartbeat, disconnect, reconnect, and stale-data indicators are tested.
- No long-lived database transaction/connection is held per browser stream.

## 10.7 Approval concurrency and execution transaction

- Use a conditional state transition or row lock for each approval; the Go service is the only authority for changing approval status.
- Bind approval to the dispatch-plan ID/version, source telemetry snapshot and immutable configuration version.
- On approval, transition only `PENDING -> APPROVED` (or the relevant rejection/expiry/cancellation state). Approval does not itself execute the action.
- Immediately before simulated execution, fetch a fresh telemetry snapshot and run the independent Go safety supervisor. Record the result in `ops.approval_validation_events`.
- If validation passes, transition `APPROVED -> EXECUTED` and write the simulated action/event-outbox record in the same database transaction. If validation fails or inputs are stale, transition to `INVALIDATED`; do not auto-relax constraints or silently generate a replacement action.
- If execution itself fails after validation, transition to `EXECUTION_FAILED` and record the failure; do not report success.
- Use idempotency keys for approve/reject/execute requests and return the original outcome for a repeated request.
- A concurrent decision/execute request must produce one valid terminal outcome only. Enforce with row locking or atomic conditional updates and database constraints.
- Test concurrent requests, double clicks, expired approvals, stale telemetry, changed plan version, failed validation and execution failure against PostgreSQL.

---

# 11. UI/UX MASTER SPECIFICATION — STRICT ADHERENCE REQUIRED

## 11.1 UI/UX design authority

The UI/UX requirements in this section are mandatory. No frontend screen may be considered complete if it violates an approved requirement without a documented change decision.

Codex/developers must not invent a new colour scheme, navigation model, screen purpose, component behaviour or simulated operational value. Implement the specification first; propose improvements separately for review.

## 11.2 Product routes

The MVP has three application pages (the landing page may be public; operational pages are authenticated):

| Route | Page | Primary user goal |
|---|---|---|
| `/` | Executive landing page | Understand the project and launch the digital twin |
| `/dashboard` | Operations Control Room | Monitor, simulate and inspect microgrid operation |
| `/knowledge` | Knowledge Centre | Browse approved knowledge and test RAG retrieval |

Administrative controls must be role-protected even if they share the Knowledge Centre page.

## 11.3 Visual identity and design tokens

### Base palette

| Token | Value | Use |
|---|---|---|
| `grid-bg` | `#0B0F19` | Main page background |
| `grid-panel` | `#111827` | Cards and panels |
| `grid-panel-hover` | `#1F2937` | Hover/elevated states |
| `grid-border` | `#273449` | Panel borders/dividers |
| `solar` | `#F59E0B` | PV and solar indicators |
| `battery` | `#10B981` | Battery storage |
| `grid` | `#06B6D4` | Utility grid and selected critical-load highlights |
| `danger` | `#EF4444` | Outage and critical alarm |
| `generator` | `#F97316` | Diesel generation |
| `ai` | `#8B5CF6` | AI/Copilot indicators |
| `text-primary` | `#E5E7EB` | Primary text |
| `text-secondary` | `#94A3B8` | Secondary labels |

### Typography

- Primary UI font: Inter or another approved sans-serif fallback.
- Monospaced font: JetBrains Mono or a system monospace for timestamps, IDs, technical values and event logs.
- Use tabular numerals for measurements and counters.
- Establish a consistent scale for page titles, section titles, labels, values and captions.
- Avoid using font size alone to communicate status or priority.

### Shape and spacing

- Consistent panel border and corner radius.
- Consistent spacing scale based on Tailwind utilities and design tokens.
- Use thin, low-contrast borders rather than decorative gradients.
- Reserve animations for meaningful state changes; respect reduced-motion preferences.
- Do not introduce additional accent colours without updating the design-token specification.

## 11.4 Frontend technology and file separation

**[APPROVED BASELINE]** Use semantic HTML, Tailwind CSS v4 compiled into an external stylesheet, external custom CSS and modular JavaScript. No React framework is required for the MVP.

Suggested structure:

```text
static/
├── index.html
├── dashboard.html
├── knowledge.html
├── css/
│   ├── input.css
│   ├── tokens.css
│   ├── components.css
│   └── app.css              # generated; do not hand-edit
├── js/
│   ├── app.js
│   ├── api.js
│   ├── dashboard.js
│   ├── charts.js
│   ├── copilot.js
│   └── knowledge.js
└── assets/
    ├── logo.svg
    ├── icons/
    └── images/
```

Responsibilities:
- HTML: semantic structure and content only.
- `input.css`: Tailwind entry point and imports.
- `tokens.css`: brand tokens and theme variables.
- `components.css`: shared component and custom states.
- `app.css`: generated compiled output.
- `api.js`: common HTTP handling, errors and request configuration.
- `dashboard.js`: dashboard state and user interactions.
- `charts.js`: chart creation, update and cleanup.
- `copilot.js`: Copilot requests, responses and citations.
- `knowledge.js`: document list, upload, retrieval and approval UI.

Tailwind must be compiled during development/build. Do not rely on the Play CDN for the production-like deployment. Pin dependencies and document the build command. Do not place large application logic or inline styles in HTML.

## 11.5 Shared application shell

All authenticated/operational pages must follow a consistent shell:

- Brand/logo and application name.
- Primary navigation with clear active-page state.
- Environment label (SIMULATION for MVP).
- User/session area where authentication is enabled.
- Global connectivity/API state where relevant.
- Consistent content width, gutters and footer/version information.

The simulation label must remain visible on the Operations Control Room and in the demo environment. It must not be hidden inside a settings page.

## 11.6 Screen A — Executive landing page (`/`)

### Purpose

Explain the problem, the SabiGrid EMS approach, the engineering contribution and the verified results. Enable a judge to launch the live digital twin immediately.

### Required sections, in order

1. **Navigation:** SabiGrid EMS identity, Overview, Architecture, Performance, Documentation and Launch Dashboard.
2. **Hero:** project name, concise value proposition, simulation disclaimer and primary CTA `Launch Live Digital Twin`.
3. **Problem/solution:** Nigerian commercial hybrid-microgrid context and the problem addressed.
4. **System architecture:** Telemetry/Digital Twin → Forecasting → MILP/MPC Optimiser → Safety Supervisor → Approval/Simulation Execution; parallel RAG/Copilot advisory path.
5. **Engineering capabilities:** forecasting, deterministic optimisation, critical-load policy, safety supervision, RAG knowledge assistant.
6. **Performance evidence:** measured baseline comparison only. No invented savings, percentages or benchmark results. Show test method and dataset/scenario note.
7. **Demonstration CTA:** Launch Dashboard and optionally view demo video.
8. **Footer:** source repository, documentation, version and project credits.

### Behaviour

- Primary CTA opens `/dashboard`.
- Architecture elements may link to relevant documentation sections.
- Performance figures must be populated from validated benchmark results, not hardcoded marketing copy.
- Landing page must load correctly when backend services are unavailable; indicate service status honestly.

## 11.7 Screen B — Operations Control Room (`/dashboard`)

### Purpose

Provide an at-a-glance view of the simulated microgrid, show the current dispatch decision, make abnormal conditions visible and support controlled scenario demonstrations.

### Desktop information hierarchy

1. **Top bar and global status**
   - SabiGrid EMS logo/name.
   - Site ID, e.g. `ABJ-COMM-SIM-001` (synthetic simulation identifier).
   - Persistent `SIMULATION` label.
   - Simulation running/paused state.
   - Grid Online/Outage state with text and icon.
   - Simulation clock and last telemetry update.

2. **KPI row**
   - Solar PV output (kW).
   - Critical load (kW).
   - Non-critical load (kW).
   - Battery SoC (%), including reserve marker.
   - Diesel output (kW) and/or fuel state if fuel model is implemented.
   - Total operating cost (₦) and savings versus baseline only if calculation is valid.

3. **Energy flow visualisation**
   - Source nodes: PV, grid, generator, battery.
   - Destination nodes: facility demand, battery charging and curtailed load.
   - Direction and magnitude of flows.
   - Display units, data time and source quality.
   - Do not display a static decorative diagram as live data.

4. **Demand and supply chart**
   - Show a clear distinction between historical/actual simulated values and forecast values.
   - Default view may show 24-hour context plus the next three-hour forecast, with clear time-axis separation.
   - Include demand, PV, grid import, generator and battery flows as appropriate.
   - Show units, legend, tooltip, time range and data gaps.
   - Do not plot incompatible quantities on an unlabeled common scale.

5. **Current dispatch panel**
   - Plan ID/version and creation time.
   - Optimiser status: feasible/infeasible/error.
   - Proposed source setpoints and load-shedding values.
   - Objective-cost breakdown.
   - Constraints/limits checked.
   - Safety-supervisor validation result.
   - Reason for holding reserve or selecting a source, derived from structured decision data.

6. **Scenario simulator**
   - Grid blackout.
   - Solar/cloud drop.
   - Demand surge.
   - Low diesel/fuel (only when fuel model exists).
   - Generator unavailable.
   - Battery unavailable/reserve reached.
   - Reset, pause, resume and step controls.
   - Scenario confirmation and visible scenario status.
   - Record scenario name, parameters, seed and event time.

7. **Pending human approvals**
   - Action requested, reason and expected consequence.
   - Plan version and telemetry snapshot.
   - Expiry time and status.
   - Approve/reject controls only for authorised role.
   - Confirmation dialog and feedback.
   - Disabled/expired/stale state must be visible.

8. **Operational decision and event log**
   - Use an auditable structured decision log, not an unrestricted LLM internal-reasoning trace.
   - Display observed state, constraint result, selected action, approval status, simulated execution outcome and timestamp.
   - Provide filters for event type and severity.

9. **Operations Copilot**
   - Use a collapsible side panel or dedicated region rather than competing with primary KPIs.
   - Accept natural-language technical/operational questions.
   - Show answer, evidence state, citations, page/section and relevant telemetry snapshot where used.
   - Clearly identify unsupported answers and service-unavailable states.

### Dashboard states that must be designed

- Initial loading.
- No simulation started.
- Simulation running.
- Simulation paused.
- Grid outage.
- Stale telemetry.
- Optimiser calculating.
- Optimiser infeasible.
- Safety validation failed.
- Approval pending.
- Approval expired/invalidated.
- LLM unavailable.
- RAG evidence insufficient.
- Backend/API unavailable.
- No historical data yet.

### Data presentation rules

- No fake live readings.
- Display `—` or `Not available` if a value is unknown.
- Always show units for electrical values.
- Use timestamps and data freshness indicators.
- Label all simulated readings as simulated.
- Do not use colour alone for status.
- Distinguish cumulative energy (kWh), instantaneous power (kW), apparent power (kVA), cost (₦) and percentage.

## 11.8 Screen C — Knowledge Centre (`/knowledge`)

### Purpose

Demonstrate and administer the RAG knowledge system with visibility into source documents and retrieved evidence.

### Required sections

1. **Collection selector:** General Engineering Knowledge and SabiGrid EMS Project Knowledge.
2. **Document inventory:** title, source, category, manufacturer/model if applicable, version, status, date and collection.
3. **Upload workflow:** file selection, allowed types/size, metadata, collection selection and upload progress.
4. **Document lifecycle:** Uploaded → Validating → Processing → Awaiting Approval → Approved/Rejected → Active/Superseded/Archived.
5. **Document detail:** extracted pages/sections, extraction warnings, chunk count, processing logs, approval details and version history.
6. **Retrieval playground:** question entry, scope selector (GENERAL/PROJECT/BOTH), search action and results.
7. **Evidence panel:** retrieved passage, source title, version, page, section, collection and ranking details.
8. **Generated answer panel:** answer, evidence status, citations and limitations.
9. **Feedback/evaluation:** mark retrieved evidence relevant/irrelevant and record reviewer feedback.

### Permission rules

- Operator: may search approved documents and use permitted read-only Copilot functions. Simulation controls are permission-gated. The `approval:decide` capability is not granted to every operator by default; it may be delegated to specifically authorised approvers through a reviewed role-permission change.
- Administrator: may upload, review, approve, archive and manage knowledge access. Knowledge review is an administrator permission, not a third MVP user role.
- Copilot: no permission to upload, approve, delete, change documents, decide approvals or mutate dispatch state.

### Knowledge Centre states

- Empty collection.
- Uploading.
- Unsupported file.
- Duplicate document.
- Extraction warning / scanned PDF.
- Processing failure.
- Awaiting approval.
- Approved and active.
- Rejected.
- Superseded/archived.
- Search in progress.
- No matching evidence.
- Conflicting source evidence.

## 11.9 Responsive behaviour

Use these target breakpoints unless a test identifies a usability issue:
- Small mobile: below 640px.
- Tablet: 640–1023px.
- Desktop: 1024px and above.
- Wide desktop: 1280px and above.

Rules:
- Desktop is the primary operator control-room layout; tablet and mobile layouts support monitoring and appropriately restricted actions.
- KPI cards reflow from multi-column to two-column and one-column layouts.
- Navigation collapses into a mobile menu.
- Chart container resizes without clipping labels or tooltips.
- Tables use controlled horizontal scrolling or a mobile card layout.
- Approval actions remain readable and require deliberate interaction.
- Mobile is for monitoring and limited safe demo interaction; dense administration should remain desktop-first.
- No page may create unintended horizontal viewport overflow.

## 11.10 Accessibility and usability

- Semantic headings and landmarks.
- Form labels and accessible error messages.
- Keyboard access to navigation, buttons, dialogs and menus.
- Visible focus indicator.
- Suitable text/background contrast.
- Status communicated through text/icon as well as colour.
- Respect reduced-motion settings.
- Chart summaries or tabular equivalents for key values.
- Confirmation for consequential actions.
- Clear disabled/loading/error states.

## 11.11 Reusable component inventory

Build and reuse these components rather than duplicating markup:
- Application header/navigation.
- Page title and breadcrumb.
- Environment/simulation badge.
- System status indicator.
- KPI card.
- Power-flow node/connector.
- Chart panel.
- Alert banner.
- Severity badge.
- Dispatch plan card.
- Approval card and confirmation dialog.
- Event/decision log row.
- Copilot panel.
- Citation/source card.
- Collection selector.
- Document table/card.
- Upload component.
- Processing-status indicator.
- Empty, loading, error and offline states.

Each reusable component must have documented inputs, states and accessibility behaviour.

## 11.12 UI/UX acceptance checklist

A page is not accepted until:
- It follows the approved colour, typography and spacing tokens.
- It uses shared components rather than inconsistent one-off styles.
- HTML, CSS and JS responsibilities are separated.
- It has been checked at mobile, tablet and desktop widths.
- It has loading, empty, error and disabled states where applicable.
- It displays only API-provided or clearly labelled sample data.
- All controls perform their advertised action.
- It communicates simulation status clearly.
- It passes keyboard and focus checks.
- It has no missing assets or browser-console errors.
- It passes the relevant frontend/API integration test.

---

# 12. Frontend build and asset strategy

## 12.1 Styling

- Tailwind CSS v4 compiled locally using the CLI.
- `tokens.css` holds the approved design system.
- `components.css` holds reusable non-utility component styling.
- `input.css` imports Tailwind and custom CSS.
- `app.css` is generated and must not be edited manually.
- Do not use Tailwind Play CDN for final deployment.

## 12.2 JavaScript

Use modular vanilla JavaScript for the MVP. Keep rendering and API calls separate. Use `api.js` as the common client for error handling, request IDs and response validation. Avoid putting optimisation or safety logic in the browser.

## 12.3 Charts

Use Chart.js or another approved chart library. Pin the version and avoid unpinned external dependencies for the initial operator/admin demo. Ensure chart lifecycle cleanup, resize behaviour, correct units and separate forecast/actual styling.

## 12.4 Build and serving

- Build CSS before deployment.
- The Go HTTP server serves HTML/static assets and all public API routes. Python forecasting, RAG/LLM and numerical-solver services are internal-only and must not be directly exposed to browsers.
- Confirm static path configuration in local and Docker environments.

### Tailwind CSS v4 CLI build contract

Install the frontend build dependencies from the repository root:

```bash
npm install --save-dev tailwindcss @tailwindcss/cli
```

`static/css/input.css` is the sole stylesheet entry point and should import Tailwind plus the approved local token/component styles:

```css
@import "tailwindcss";
@import "./tokens.css";
@import "./components.css";
```

Add these scripts to the root `package.json` (preserve any existing scripts and package metadata):

```json
{
  "scripts": {
    "css:watch": "@tailwindcss/cli -i ./static/css/input.css -o ./static/css/app.css --watch",
    "css:build": "@tailwindcss/cli -i ./static/css/input.css -o ./static/css/app.css --minify"
  }
}
```

- Development: `npm run css:watch`.
- Production/release: `npm run css:build`.
- Commit the lockfile and pin tested package versions; do not hand-edit generated `static/css/app.css`.
- The build must scan all frontend HTML/JavaScript sources for utility classes. If class names are assembled dynamically, use explicit complete class tokens or an approved source/safelist strategy so required utilities are not removed.
- Add a CI check that runs the CSS build and verifies `static/css/app.css` exists and is non-empty. The Go server serves the generated stylesheet as a static asset.
- Do not use the Tailwind Play CDN for the final deployment.
- Document commands for install, development watch, production CSS build and test.
- Do not assume a development server or CDN is available during the live initial demo.

---

# 13. Repository structure baseline

The public application backend is Go. Python is limited to private AI/ML, knowledge-intelligence and numerical-compute services (including the approved SciPy solver). The frontend remains static HTML, Tailwind CSS and JavaScript.

```text
SabiGrid EMS/
├── cmd/
│   └── api/
│       └── main.go
├── internal/
│   ├── api/              # public Go HTTP routes and middleware
│   ├── auth/             # authentication and RBAC
│   ├── users/
│   ├── assets/            # site and equipment configuration
│   ├── simulation/        # simulation lifecycle orchestration/state
│   ├── dispatch/          # dispatch workflow and solver orchestration
│   ├── control/           # Go-side safety validation and fallback policy
│   ├── approvals/
│   ├── telemetry/         # operational TimescaleDB repositories
│   ├── knowledge/         # Go API and governance workflows for RAG documents
│   ├── events/            # SSE and event delivery
│   ├── audit/
│   ├── storage/           # pgx repositories and transactions
│   └── config/
├── services/
│   └── python-compute/
│       ├── app/
│       │   ├── api/        # internal-only service endpoints
│       │   ├── forecasting/
│       │   ├── optimization/  # stateless SciPy MILP/MPC numerical solver
│       │   ├── rag/
│       │   ├── embeddings/
│       │   ├── retrieval/
│       │   ├── copilot/
│       │   └── providers/
│       ├── tests/
│       └── pyproject.toml
├── db/
│   ├── migrations/        # single authoritative Go-owned SQL migrations (Goose)
│   └── query/             # sqlc source queries and sqlc.yaml
├── static/
│   ├── index.html
│   ├── dashboard.html
│   ├── knowledge.html
│   ├── css/
│   ├── js/
│   └── assets/
├── data/
│   ├── synthetic_profiles/
│   └── uploads/            # local development only; deployment uses persistent object storage
├── tests/
│   ├── integration/
│   ├── e2e/
│   ├── security/
│   └── performance/
├── scripts/
├── docs/
├── go.mod
├── go.sum
├── package.json
├── Dockerfile
├── .env.example
├── .gitignore
├── README.md
└── projectplan.md
```

Go owns public endpoints, authentication, authorisation, business workflows, operational data access, state transitions, approvals, safety orchestration, event streaming and static file serving. Python compute services (forecasting, RAG/LLM and the approved numerical solver) must be internal-only, authenticated service-to-service, resource-bounded and unable to write operational dispatch/approval tables. Do not create a second public application backend in Python. One SQL migration system owns the shared PostgreSQL schema.
# 14. Security, identity and operational safeguards

**[APPROVED SECURITY BASELINE]** Security is part of the MVP architecture, not a final polish task. The concrete identity provider, session mechanism, MFA policy and deployment-specific network controls remain [TO VALIDATE] under R-016/R-017, but the following controls are mandatory regardless of provider.

### 14.1 Identity and authorisation
- Seed only `SYSTEM_ADMIN` and `ENGINEER_OPERATOR` as MVP application roles. There is no anonymous dashboard role, customer role or public-viewer role in the MVP.
- Authenticate all access to `/dashboard`, `/knowledge` and protected `/api/v1/*` routes. The landing page and strictly non-sensitive liveness endpoint may be public; readiness diagnostics must not expose secrets, connection strings, internal addresses or detailed provider errors.
- Enforce deny-by-default RBAC/permission checks in Go middleware and service methods. Hiding a button in the UI is not authorisation.
- Apply least privilege. Operators receive read/monitoring and explicitly permitted simulation capabilities. `approval:decide` is not granted to all operators by default; delegate it only to designated approvers through reviewed role-permission configuration. Administrators receive the administrative permissions required for the MVP.
- Use secure, revocable sessions or a validated OIDC-based identity integration once R-016 is closed. Production-like administrator access must support MFA where the chosen identity provider permits it. Do not store plaintext passwords; do not implement custom password cryptography.
- Protect cookie-based sessions with `Secure`, `HttpOnly`, appropriate `SameSite`, CSRF protection for state-changing requests and server-side revocation. If bearer tokens are chosen instead, define short expiry, refresh rotation/revocation, audience/issuer validation and secure browser storage. Do not mix cookie and bearer patterns without a documented reason.

### 14.2 API, browser and service security
- Use TLS for deployed browser/API/database/service communication. Restrict CORS to explicit trusted origins; configure trusted hosts and proxy headers deliberately.
- Apply request-body limits, schema validation, semantic validation, timeouts and rate limits to public routes. Upload routes must check file size, extension, MIME/content signature, malware-scanning status where available and storage key isolation.
- Keep Python compute services private, service-authenticated, network-restricted, resource-bounded and inaccessible from browsers. Rotate service credentials; prefer mTLS where the hosting environment supports it.
- Do not expose dispatch-write, approval, asset-configuration or arbitrary SQL tools to the LLM/Copilot. Copilot tools are read-only and permission-filtered.
- Treat retrieved documents, uploaded files, web-derived knowledge and LLM outputs as untrusted data. Apply prompt-injection isolation and validate every structured output at the Go boundary.
- Never put API keys, DB credentials, session tokens, personal data or private document content into public SSE payloads, client logs or unredacted telemetry/retrieval logs.

### 14.3 Database, audit and supply-chain security
- Use separate least-privilege database principals for migration, Go application, Python RAG/AI and ingestion workloads. Runtime roles cannot install extensions, alter schemas, bypass approval rules or mutate append-only audit history.
- Keep secrets in environment injection or a secrets manager; `.env` is local-only and must be excluded by `.gitignore`. Provide `.env.example` with placeholders only.
- Audit login/session events, role changes, document upload/approval/archive, configuration changes, approval decisions, validation results and simulated execution outcomes.
- Pin Go, Python and Node dependencies; run vulnerability/dependency checks in CI; generate or retain a software bill of materials where practical.
- Define backup/restore, incident response, credential rotation and database-outage behaviour. During a database outage, never claim a state-changing operation was persisted or executed.
- Public landing-page access is separate from authenticated operations. No anonymous dashboard or public-viewer MVP role.

### 14.4 Security acceptance gates
- Unauthenticated requests cannot access the dashboard, Knowledge Centre, Copilot or operational APIs.
- Every protected endpoint has positive and negative role/permission tests.
- CORS, CSRF/session controls, request limits, upload validation and rate limiting are tested.
- Python internal endpoints reject unauthenticated and public-network requests.
- Copilot cannot perform write, approval, dispatch or arbitrary database actions.
- Prompt-injection, malicious-document, cross-collection and secret-leakage tests pass.
- Database runtime roles cannot alter schema, install extensions or update/delete protected audit events.
- A credential rotation and backup/restore exercise is documented and tested before persistent deployment.

---

# 15. Observability and auditability

Record enough information to reproduce a decision without exposing secret prompts or internal chain-of-thought.

For each simulation step and dispatch:
- Simulation ID and step.
- Timestamp and configuration version.
- Input telemetry snapshot ID.
- Forecast run ID/version.
- Optimiser/model version and status.
- Candidate plan and objective breakdown.
- Safety validation result and violations.
- Approval ID/state where applicable.
- Simulated execution result.

For RAG:
- Query ID/trace ID.
- Requested knowledge scope.
- Embedding model/version.
- Retrieved document/chunk IDs and source versions.
- Retrieval ranks/scores.
- Evidence status and citation IDs.
- Provider status and latency.

Operational logs must not include API secrets. UI decision logs should be structured events, not hidden model reasoning traces.

---

# 16. Testing and quality assurance strategy

## 16.1 Unit tests

- Energy equations and unit conversions.
- PV availability and clipping.
- Battery state transitions and limits.
- Generator constraints/fuel curve.
- Load class and curtailment rules.
- Forecast feature generation and metrics.
- MILP constraint construction and infeasibility handling.
- Safety supervisor validation.
- Approval transition rules.
- RAG parsing/chunking/metadata/citation functions.

## 16.2 Integration tests

- Database extension preflight: PostgreSQL, TimescaleDB and pgvector coexist on the selected managed service.
- Goose migration runner fresh-install and upgrade tests.
- TimescaleDB hypertable inserts/queries, continuous aggregate refresh and gated retention policy tests.
- pgvector dimensions, exact vector search, GIN full-text search and (if enabled) HNSW filtered-recall tests.
- Simulator → forecast → optimiser → safety supervisor.
- Safety supervisor → approval service → simulated execution.
- API → database state transitions.
- RAG ingestion → embeddings → retrieval → answer/citations.
- Browser dashboard → API → SSE updates.
- LLM provider outage while deterministic EMS remains active.

## 16.3 Security tests

- Unauthorised document upload/approval.
- Cross-collection retrieval leakage.
- Prompt injection in retrieved content.
- File type/size abuse.
- Secret exposure.
- Duplicate approval requests.
- Stale plan and expired approval.
- Input validation and public endpoint abuse.

## 16.4 Performance tests

Measure rather than assume:
- Solver execution time per 12-step horizon.
- API response time.
- SSE update delay and reconnect behaviour.
- Dashboard rendering and chart update performance.
- RAG retrieval latency.
- Embedding latency and provider quotas.
- Concurrent read/approval behaviour.

## 16.5 Reproducibility

Every benchmark run must record:
- Code version/commit.
- Dataset version/source.
- Random seed.
- Equipment configuration version.
- Tariff and fuel-price assumptions.
- Forecast model version.
- Optimiser settings.
- Scenario configuration.

---

# 17. Engineering performance evaluation

## 17.1 Internal baseline comparison metrics

Compare SabiGrid EMS with the rule-based baseline under identical inputs and constraints.

Required metrics:
- Total operating cost (₦).
- Cost difference and percentage reduction.
- Critical energy not served (kWh).
- Critical-load availability (%), with denominator and method defined.
- Non-critical energy curtailed (kWh).
- Diesel fuel consumed (litres), if modelled.
- Grid energy imported (kWh).
- Renewable energy utilised and curtailed (kWh/%).
- Battery throughput (kWh).
- Forecast MAE/RMSE/WAPE as applicable.
- Feasible dispatch rate (%).
- Optimisation execution time.

## 17.2 Reproducible engineering evaluation protocol

- Use identical initial states and input profiles.
- Use the same asset ratings and operational constraints.
- Run multiple scenario seeds (target at least 30 reproducible runs if execution budget permits).
- Report averages and spread/variation, not one favourable run.
- Include normal and disturbance scenarios.
- Show failures and infeasible cases as well as successful cases.
- Make cost assumptions explicit.
- Do not publish savings until results are generated and checked.

## 17.3 Internal validation artefacts

- Architecture diagram.
- Equipment assumptions and model equations.
- Dataset provenance statement.
- Forecast accuracy results.
- Optimisation and safety test results.
- Baseline benchmark tables/plots.
- RAG evaluation summary and source traceability examples.
- Screenshots and short demo recording.
- Limitations and future deployment plan.

---

# 18. Deployment and operations

## 18.1 Environment separation

- Local development.
- Test/CI environment.
- Hosted operator/admin environment.

Each environment needs its own secrets, database connection and storage configuration.

## 18.2 Deployment requirements

- Docker image with pinned dependencies.
- One managed PostgreSQL deployment with both `timescaledb` and `vector` (pgvector) extensions enabled concurrently; provider/tier/version compatibility must pass Section 10.2.1 before selection.
- Goose migration runner migration path verified against the exact managed PostgreSQL and extension versions.
- TimescaleDB hypertable, continuous aggregate refresh policy and approved production retention policy verified.
- pgvector embedding dimension, exact search and optional HNSW index verified against the deployed extension.
- Persistent storage for source documents or an object-storage service.
- Environment-based configuration and secrets.
- Health/readiness endpoint.
- Startup schema/migration procedure.
- Graceful failure if an optional AI provider is down.
- Logs and basic monitoring.
- Backup/restore instructions for persistent data.
- Live-demo fallback plan if the public host or external AI API is unavailable.

Do not assume a free container host provides persistent local disk. Confirm current hosting limits, storage behaviour, process lifecycle, outbound API access and resource availability before selecting the final host.

## 18.3 Demo resilience

Prepare:
- A locally runnable Docker demo.
- A known-good sample dataset and scenario.
- A graceful Copilot-unavailable mode.
- A reset script to restore the demo to a known state.

---

# 19. Approved implementation roadmap

The mandatory sub-task order, file ownership map, language-specific code-comment standards, required engineer handover documents, Codex prompt template and task completion report are specified in Section 24. Section 24 supplements the task backlog in Section 23.8 and is authoritative for agent execution.

The MVP must be implemented in the dependency order below and in the task-level Codex backlog in Section 23.8. The task-level backlog is authoritative. Do not ask Codex to generate the complete application in one prompt.

| Release stage | Codex tasks | Outcome | Exit gate |
|---|---|---|---|
| A. Baseline and toolchain | T00–T04 | Installation-independent configuration schema and initial site review, monorepo/CI, contracts, database migrations/extensions and typed domain model | Blank site has no equipment defaults; provenance and per-site versioning are defined; contracts generate; DB extension preflight and core unit tests pass |
| B. Physical twin and data | T05–T08 | Go application shell, synthetic profiles, Go digital twin, baseline controller and benchmark harness | Repeatable scenario traces; energy balance and baseline reproducibility pass |
| C. Predictive and optimisation intelligence | T09–T11 | Python forecast service and evaluation, MILP/MPC formulation, private SciPy compute service | Chronological forecast evaluation and mathematical/solver tests pass |
| D. Go orchestration and control safety | T12–T14 | Go identity/RBAC and orchestration, independent safety supervisor, approvals and durable SSE | Go remains authoritative; invalid plans rejected; transactions, concurrency and replay tests pass |
| E. Knowledge intelligence | T15–T17 | Document governance, hybrid RAG retrieval/evaluation and grounded Copilot | Collections isolated; citations, abstention and prompt-injection tests pass |
| F. User experience and release | T18–T24 | Design system, Sites & Installations wizard, landing/dashboard/Knowledge Centre, E2E/accessibility, security/performance and release handover | Full Definition of Done passes and all known limitations are documented |

**Critical path:** T00 → T01 → T02 → T03 → T04 → T05 → T06 → T07 → T08; T09 and T10 may proceed once the synthetic data and domain contracts are stable; T11 follows T10; T12 follows T02/T03/T05/T09/T11; T13 follows T12; T14 follows T12/T13; T15–T17 follow DB and Go auth foundations; T18 may be developed after T01/T02; T19 depends on T02/T03/T04/T05 configuration contracts; T20 needs stable API/SSE; T21 needs knowledge API/RAG contracts; T22–T24 close integration and release.

The original three-day sprint is not an approved delivery commitment and must not be used to bypass data modelling, solver formulation, independent safety validation, testing or deployment hardening.

# 20. Outstanding decision register

The owner has responded to all 12 design-review areas. Competition-specific requirements and the competition evidence package (review items 1 and 12) are deferred and are not active product-design blockers.

The five remediation issues C-001 to C-005 are closed as implementation requirements: Chi/OpenAPI-first Go API and code generation; a persisted approval state machine with revalidation events kept separate; administrator/operator-only MVP roles with least-privilege approval delegation; native pgxpool configuration; and durable transactional-outbox SSE replay. Version 1.7 completes the consistency audit and makes the five approved remediation decisions explicit, while preserving the Go/Python boundary and dependency-ordered Codex sequence.

Open engineering decisions remain in Section 23.7. They include electrical reference values, site tariff/load composition, synthetic-data calibration ranges, forecast model winners, objective coefficients, exact approval thresholds, managed database provider/extension compatibility, embedding model/dimension confirmation, authentication/session provider and deployment recovery targets. An approved design direction is not a verified numerical parameter. Unverified equipment values must remain configurable and labelled `DESIGN_ASSUMPTION` or `UNKNOWN`.

---

# 21. Definition of done

The MVP is ready for controlled demonstration and operator review only when all applicable product, engineering, security and quality conditions below are met. Competition submission packaging is deferred.

## Engineering
- [ ] Equipment assumptions and units are documented.
- [ ] Simulator passes energy-balance tests.
- [ ] Battery and generator constraints are tested.
- [ ] Forecasting uses a documented dataset and held-out test period.
- [ ] Python/SciPy MILP solver is invoked only through the private internal compute interface.
- [ ] Go validates request/response correlation, snapshot freshness, units and numeric ranges.
- [ ] Go safety supervisor independently validates every candidate dispatch before persistence, approval or simulated execution.
- [ ] Solver timeout, infeasibility, malformed response and service outage trigger the specified deterministic fallback.
- [ ] Optimiser uses the approved mathematical formulation.
- [ ] Infeasible conditions are reported safely.
- [ ] Baseline benchmark is reproducible.

## Backend and data
- [ ] One managed PostgreSQL deployment has passed the same-instance TimescaleDB + pgvector compatibility gate.
- [ ] PostgreSQL, TimescaleDB and pgvector versions are pinned/recorded.
- [ ] Goose migration runner migrations create all five schemas and required tables from an empty database.
- [ ] `telemetry.measurements` is a working TimescaleDB hypertable with approved indexes.
- [ ] Hourly continuous aggregate and refresh policy are verified.
- [ ] Raw telemetry retention is disabled in local/test and gated in the approved deployment profile.
- [ ] RAG vector dimension/profile, GIN index and exact retrieval are verified; HNSW is enabled only if benchmarked.
- [ ] Approval state machine is idempotent and concurrency-tested.
- [ ] Event stream reconnect and stale-data behaviour are tested.
- [ ] Runtime database roles follow least privilege and cannot install extensions or mutate audit history.
- [ ] Backup and restore are tested for database and source-document storage.
- [ ] Secrets and uploaded files are handled securely.

## RAG
- [ ] Two collections exist and are access-filtered.
- [ ] Document approval/versioning works.
- [ ] Page/section references are preserved.
- [ ] Retrieval benchmark passes agreed targets.
- [ ] Citation and abstention tests pass.
- [ ] Prompt-injection and cross-collection tests pass.
- [ ] Copilot cannot modify or execute dispatch.

## UI/UX
- [ ] Three pages follow this specification.
- [ ] Design tokens and reusable components are implemented.
- [ ] Tailwind CSS is compiled into the external stylesheet.
- [ ] Desktop, tablet and mobile layouts are tested.
- [ ] Loading, empty, error, offline and approval states exist.
- [ ] Simulation status is always clear.
- [ ] No invented readings or unsupported benchmark claims appear.
- [ ] Keyboard and accessibility checks are completed.

## Deployment and product acceptance
- [ ] Docker build succeeds.
- [ ] Persistent database and document storage are verified.
- [ ] Operator/admin workflows are tested from a clean session.
- [ ] Offline/local recovery procedure is verified.
- [ ] Architecture and operational documentation are complete.
- [ ] Internal benchmark results are reproducible.
- [ ] Limitations and future work are disclosed.

---

## 22. Immediate next actions — implementation only

**T00 status:** T00-A (installation-independent dynamic configuration architecture) and T00-B (Abuja synthetic demonstration profile) are approved and closed for the simulation MVP. The approved seed profile and profile library are listed in Section 23.13. The Go application must still validate, hash, persist, version and explicitly activate the profile during implementation; file approval is not a substitute for runtime validation.

**Next task: T01 — repository, build tooling and CI.** No further site-value questionnaire or owner design gate is required before T01. Codex must implement the repository/toolchain/CI foundation exactly as specified in Sections 24.5–24.6 and use the handoff in `docs/handover/T01_codex_handoff.md`.

Implementation order after T01 remains T02 contracts, T03 database/provider preflight and migrations, T04 typed domain/configuration validation, T05 Go site/configuration APIs, and then T06–T24 in the authoritative order. Any unresolved provider, authentication, embedding or numerical-policy detail must be handled within its scheduled task as a bounded implementation decision; do not block unrelated T01 work or silently substitute an architecture.

The Abuja synthetic profile is the only initially approved demo seed. It is not a default for blank installations or other sites. New sites start blank or clone an explicitly selected profile while retaining provenance and requiring their own review. PAYGo onboarding/payment/asset transfer and competition-specific evidence remain deferred.

## 23.8.2 Codex task backlog — strict dependency order

Codex must execute one task ID at a time. Each task has a single bounded outcome, explicit files/modules, tests and exit gate. Do not move to the next task until the current gate passes or the owner approves a documented exception. Tasks marked as owner gates cannot be completed by fabricating values.

| Task | Name | Main output | Hard dependency / exit gate |
|---|---|---|---|
| **T00-A/T00-B (CLOSED)** | Dynamic installation configuration model and Abuja synthetic demo profile | Approved versioned schema/template, provenance/readiness rules, `T00_abuja_synthetic_site_profile_v1.1.yaml`, `T00_abuja_synthetic_profiles_v1.0.json`, decision record and validation report | Owner approval recorded on 2026-12-04 for simulation only. Go must still validate/hash/activate the imported immutable version. Blank installations receive no Abuja defaults. T00 is closed as a planning/configuration gate, not an application-code task. |
| **T01** | Monorepo scaffold, local environment and CI | Go module, Python package, frontend package, Docker Compose, Makefile, format/lint/test/build workflows, local database image with both extensions | Clean setup works without paid AI keys; Go/Python/frontend builds pass; DB health checks and reproducible scripts pass. |
| **T02** | Public and private contracts | OpenAPI 3.1 public API, generated Go API types/interfaces, Python JSON Schemas, event envelope and solver/forecast/RAG contract fixtures | Code generation deterministic; Go/Python validate same fixtures; auth, roles, units, errors, idempotency, timeouts and status mappings documented. |
| **T03** | Database extension preflight and migrations | Same-instance extension preflight, Goose migrations under `db/migrations/`, pgxpool config, sqlc queries, role/grant setup | Local PostgreSQL + TimescaleDB + pgvector coexistence verified; managed-provider report produced; fresh install/upgrade/least-privilege tests pass. Managed provider must pass before persistent deployment. |
| **T04** | Domain model, units and physical equations | Typed Go domain/config models, Python payload models, canonical unit conventions, energy equations and invariant fixtures | Unit/dimensional tests pass; configuration snapshots immutable; source/status metadata retained; no untyped engineering values. |
| **T05** | Go application shell and site-configuration service | Chi server, middleware, liveness/readiness, graceful shutdown, site/configuration APIs, draft/version lifecycle, server-side validation, RBAC hooks, static frontend serving and structured request IDs | Go is the sole configuration authority; draft/validate/submit/approve/activate works; active versions are immutable; Python receives only frozen snapshots; health endpoints leak no secrets. Production identity integration may use a dev-only adapter until R-016 is closed. |
| **T06** | Synthetic data/profile generator | Versioned, seeded load/PV/weather/grid/generator scenario generation driven by an active per-site configuration snapshot; generated records carry synthetic provenance | Same seed + site configuration hash reproduces the same dataset; no global fixed asset ratings or load splits; physical ranges and assumptions documented; chronological train/validation/test partitions fixed before model evaluation. |
| **T07** | Go digital-twin simulator | Go-owned asset state loaded from the selected site configuration version; PV/battery/grid/generator/load dynamics, 15-minute simulation clock and snapshot persistence | Fixed site config version/hash + seed produces repeatable traces; simulator supports multiple same-type assets; power balance, SoC, equipment limits and simulation-clock tests pass. Go owns live simulation state transitions. |
| **T08** | Rule-based baseline and benchmark harness | Deterministic naive controller, paired scenario runner, metric definitions and reproducible benchmark outputs | Same initial state, data, config and disturbances are used for all controllers; results reproduce within documented numeric tolerance. |
| **T09** | Forecasting service and candidate evaluation | Private Python demand and PV forecasting modules; naive/seasonal/ETS baselines; candidate LightGBM/CatBoost or justified alternatives; physics-informed PV model | Chronological held-out evaluation with no leakage; model selection per target backed by metric results and baseline comparison; uncertainty/error behaviour documented. |
| **T10** | MILP/MPC formulation and mathematical tests | Solver-independent formulation parameterised by the immutable per-site configuration snapshot; variable/constraint/objective register, units, lexicographic priorities and infeasibility fixtures | No equipment rating, tariff, SoC boundary, generator minimum or load split is hard-coded; every term has physical/economic rationale and units; hard safety constraints separate from objective; formulation owner-reviewed. |
| **T11** | Private Python/SciPy numerical compute service | Stateless solver endpoint using validated SciPy MILP formulation, schema validation, status mapping, diagnostics and resource limits | Private/authenticated only; contracts pass; feasible/infeasible/optimality-gap/time-limit/no-incumbent/error tests pass; no operational DB credentials. |
| **T12** | Go orchestration, identity/RBAC and repository services | Go Python-service clients, simulation/forecast/dispatch orchestration, identity integration, permissions, pgx/sqlc repositories and public API handlers | Go owns application state and all workflow transitions; Python cannot approve/persist dispatch; provider/session decision R-016 is closed before production auth acceptance. |
| **T13** | Independent Go safety supervisor and fallback | Go-side candidate schedule validator, feasibility/constraint checks and deterministic fallback/emergency state handling | Go rejects deliberately unsafe candidates regardless of Python status; solver/LLM/provider outage cannot bypass safety or corrupt state. |
| **T14** | Approval state machine and durable outbox/SSE | Approval transitions, validation-event history, idempotent transaction service, per-site cursor/outbox, SSE replay/reset | Concurrent approval tests pass; state + outbox commit atomically; Last-Event-ID replay, stale cursor reset, restart recovery and site isolation pass. |
| **T15** | RAG ingestion and document governance | Go-owned upload/approval workflow; private Python extraction/chunking/embedding jobs; persistent object storage; document versioning | Approved-only activation; duplicates/revisions handled; page/section provenance retained; Python cannot approve documents or modify operational tables. |
| **T16** | RAG hybrid retrieval and evaluation | pgvector exact search, PostgreSQL FTS, RRF, collection routing, evidence assembly and benchmark set | Collection scope and document lifecycle filters enforced; Recall@K, ranking, citations, abstention, cross-collection and prompt-injection tests pass. |
| **T17** | Operations Copilot and read-only tools | Go Copilot API/orchestration; private Python Gemini/LLM response service; read-only telemetry/forecast/dispatch knowledge tools | Copilot cannot approve or mutate dispatch/configuration; provider outage degrades gracefully; unsupported answers abstain and cite sources. |
| **T18** | Frontend design system and shared shell | Tailwind CSS CLI build, tokens, typography, navigation, components, icons, status/alert/dialog patterns | External compiled CSS; design tokens consistent; keyboard focus, contrast and responsive component tests pass. |
| **T19** | Sites & Installations configuration UI | `/sites`, `/sites/new`, `/sites/{site_id}/configuration`; multi-step wizard, repeatable asset cards, load groups, tariff schedules, provenance/evidence, derived-value preview, validation and version history | Blank/clone flows work; no global equipment defaults; validation/errors and status are explicit; only admin can modify/approve/activate; operator is read-only plus correction request. |
| **T20** | Landing page and Operations Dashboard | `/`, `/dashboard`, energy KPIs, power-flow diagram, charts, simulation controls, alerts, approvals and operational decision log | Values are API-backed or visibly labelled synthetic/demo; active site/configuration version is visible; no fabricated live telemetry; SSE handling is idempotent. |
| **T21** | Knowledge Centre UI | `/knowledge`, collections, document library/upload/review states, retrieval playground and source citations | RBAC applied; file lifecycle and source/page links work; processing/error/empty/conflict states implemented. |
| **T22** | End-to-end workflows and accessibility | Browser tests for admin/operator/site-configuration/operations/RAG journeys, responsive checks, stale/offline/error states, keyboard and accessible labels | Critical workflows pass across agreed desktop/tablet/mobile browsers; configuration and operational state boundaries are tested; accessibility blockers fixed. |
| **T23** | Security, resilience and performance hardening | Threat tests, load tests, observability, backup/restore, retention, rate limits, provider failure and recovery exercises | Secrets safe; provider limits respected; DB/AI/solver outages tested; RPO/RTO measured or explicitly owner-approved as pending for demo-only deployment. |
| **T24** | Release candidate and handover | Reproducible deployment, environment guide, operator/admin/site-admin guide, API/RAG/engineering/configuration docs and known-limitations register | Full Definition of Done passes; clean build/deploy and restore test pass; no physical-control or field-validation claim. |

### Mandatory sequencing notes

1. **T00-A/T00-B are complete for the synthetic Abuja MVP baseline.** Use the approved profile and its provenance exactly as documented. Never hard-code those values globally or copy them into a blank installation. The Go configuration service must revalidate them on import and compute readiness/hash. Physical installations and any additional site still require their own equipment evidence/configuration. Do not claim manufacturer or field verification for synthetic values.
2. T01 creates the local development environment and CI. T02 freezes public/private contracts. T03 creates and tests the database schema. T04 freezes units and domain invariants. No implementation task may create a competing contract or migration path.
3. T05 creates the Go server/application shell and Go-owned site-configuration service. Go is the sole public backend and authoritative configuration/workflow owner. Any Python HTTP interface is private compute transport only; Python receives immutable site configuration snapshots and does not own product/business workflows.
4. T06 produces versioned synthetic datasets. T07 consumes those datasets and owns the live digital-twin state in Go. T08 establishes the rule-based baseline before any claimed optimisation benefit.
5. T09 evaluates forecast candidates on chronological holdouts. Do not select a model by popularity or random-split metrics. T10 is the mathematical design gate; T11 implements only the approved formulation.
6. T12 integrates forecasts and solver results into Go workflows. T13 performs independent safety validation. T14 owns approval execution state and durable SSE; do not merge these responsibilities into Python.
7. T15–T17 implement RAG as a separate advisory pathway. Document upload/approval is Go-governed; parsing, embedding and retrieval computation may run privately in Python. The Copilot has read-only tools and no dispatch/approval authority.
8. T18 builds the design system before page-specific frontend work. T19 implements the Sites & Installations wizard against T05 configuration APIs. T20 implements the dashboard against state/dispatch/SSE contracts. T21 depends on knowledge APIs and retrieval/citation contracts.
9. T22–T24 are release gates, not optional polish. A passing local demo is not equivalent to a verified persistent deployment.
10. If any task discovers a missing equipment parameter, unsupported extension, API/schema mismatch, unsafe state transition or provider limitation, stop that task and update the decision register. Do not invent a workaround that changes the architecture.

### Parallel work policy

After T02/T03/T04 contracts and DB schema are stable, limited parallel work may proceed: (a) synthetic data/forecasting in Python, (b) Go shell and simulator, and (c) static frontend design-system components. Integration branches must use the same committed contracts, migrations and acceptance fixtures. The simulator, approvals and SSE remain Go-owned. RAG can begin after database and auth foundations exist. Do not create parallel copies of shared schemas or duplicate migration ownership.

## 23.8.3 Codex prompt template

Every prompt should follow this pattern (fill exact IDs and filenames for the current step):

```text
You are implementing SabiGrid EMS according to projectplan.md.
Read the relevant requirements and architecture decisions before coding.

TASK ID: [T00-A/T00-B or T01–T24 exact task ID; one task per prompt]
OBJECTIVE: [one bounded outcome]
IN SCOPE: [exact modules/files]
OUT OF SCOPE: [modules not to modify]
CONTRACTS: [OpenAPI/JSON Schema/config version]
CONSTRAINTS:
- Go `net/http` + Chi v5 is the only public application backend; public API is defined by OpenAPI 3.1.
- Go uses pgx/pgxpool, sqlc and Goose; Goose is the only migration authority.
- Python compute services are private and cannot approve, persist dispatch authority or execute dispatch.
- R-001/R-002 and C-001–C-005 are closed; do not reopen without a demonstrated compatibility issue.
- Do not invent equipment ratings, tariff values or safety limits.
- Preserve units, source provenance and design-assumption labels.
- Do not change database schema outside reviewed migrations.
- Do not implement future PAYGo or competition packaging.

TESTS REQUIRED: [exact tests and commands]
ACCEPTANCE CRITERIA: [observable conditions]
DELIVERABLES: code, tests, migration if required, and concise notes.

First inspect the repository and relevant project-plan sections.
Implement only this task. Do not start future tasks. Run tests and report results.
If a requirement is missing or contradictory, stop and report it; do not guess.
```

## 23.8.4 Definition of a completed Codex task

A task is complete only when: code compiles; required tests pass; lint/format checks pass; no secrets are committed; no out-of-scope files are modified without explanation; migrations are reversible where safe and tested; API contracts remain consistent; documentation is updated; and the final task report lists changed files, commands/results, limitations and the next dependency. A green build without acceptance tests is not completion.

## 23.8.5 Closed T00 handoff — approved Abuja synthetic baseline

T00-A and T00-B are **owner-approved and closed for the simulation MVP**. Codex must not rerun the T00 owner-review workflow or ask for another initial-site values questionnaire.

Authoritative inputs:

- `site_installation_configuration.schema.json` — installation configuration JSON Schema v1.0.
- `T00_installation_profile_template_v1.0.yaml` — blank template. A newly created site must remain blank until explicitly configured.
- `T00_abuja_synthetic_site_profile_v1.1.yaml` — owner-authorised Abuja synthetic site seed, approved for simulation only.
- `T00_abuja_synthetic_profiles_v1.0.json` — deterministic weekday/weekend load, seasonal PV and synthetic grid outage/scenario library.
- `T00_abuja_synthetic_profile_decision_record_v1.1.md` — assumptions, calculations, boundaries and approval record.
- `T00_abuja_profile_validation_v1.1.md` — JSON Schema and cross-field validation results.

**T01 instruction:** begin repository/toolchain/CI implementation. T01 must copy the approved schema/template/profile/profile-library into the repository paths defined in the repository layout, include their hashes in the implementation-status record, and add an offline schema/profile validation command. Do not set runtime readiness directly from YAML; Go computes readiness on import. Do not mark the config `ACTIVE` until the Go service persists and validates an immutable version.

The Abuja synthetic profile supports software simulation only. Synthetic tariff and fuel prices are scenario inputs; assumed inverter/BESS/generator capabilities are not physical installation claims; protection coordination, cable sizing, UPS autonomy, synchronisation transients and sub-second transfer are not modelled.

## 23.9 Current execution status and next project step

**Current status (v2.4-draft):** T00-A and T00-B are approved and closed for the initial simulation MVP. The installation-independent dynamic configuration model remains authoritative. The first demo profile is `ABJ-COMM-SIM-001` (Abuja synthetic commercial microgrid), with deterministic load/PV/outage profile data. The former Lagos candidate is historical archive only. The Abuja YAML passes the v1.0 JSON Schema and the documented cross-field checks; this is an artefact-level check, not a substitute for the Go runtime validator. No application source code, database migrations or deployment have yet been executed.

**Next step: T01 — repository, build tooling and CI.** This is now an implementation task, not an owner-review task. Codex must create the monorepo, toolchain, CI, local extension-enabled PostgreSQL environment, build scripts, AGENTS.md and engineer-handover baseline. It must import the approved Abuja artefacts as test/preset fixtures without hard-coding them into application logic. Continue T02–T24 only after each prior exit gate passes.

**Still installation-specific for any future physical or additional simulated site:** actual asset models and ratings, usable battery energy and BMS limits, generator OEM fuel curve/PF/start characteristics, PCC/transformer/import limits, effective utility tariff, delivered fuel price, load survey and protection/BOS data. Unknown values remain null for those other sites; they do not invalidate the approved synthetic Abuja simulation profile.

## 23.10 Historical Lagos reference candidate — superseded as initial demo

The Lagos v0.2 candidate is retained only as historical reference material. It is not the initial demo, is not approved as an active site configuration, must not be loaded automatically, and is not the basis for the Abuja synthetic baseline. Its original review notes and calculations are preserved for audit/history only.

Companion deliverables:

- `T00_reference_configuration_review.md` — engineering rationale, assumptions, calculations, sensitivity cases, unresolved items and source register.
- `T00_lagos_reference_config_v0.2.yaml` — machine-readable candidate profile. It sets `approval_status: PENDING_OWNER_REVIEW` and `solver_ready: false`.
- `T00_owner_review_register_v0.2.csv` — row-by-row owner decision form with APPROVE / CHANGE / REJECT fields.

### Candidate decisions prepared for review

- Interpret 100 kW PV as 100 kWp DC; at DC/AC ratio 1.10, proposed PV inverter is 90.91 kWac. Alternative if 100 kW means AC output: approximately 110 kWp DC.
- Interpret 200 kWh as nominal LFP storage; use 100 kW AC charge/discharge capability as an owner design assumption; 20–95% SoC window; 60% baseline initial SoC; 95% charge and discharge efficiency as synthetic candidates (90.25% RTE).
- Interpret 150 kVA as a representative prime-rated 0.8 PF generator = 120 kW. A source-anchored linear fuel approximation is provided but is not a manufacturer-certified curve.
- Use 400/230 V, 50 Hz grid references from NEMSA; 150 kW grid import cap remains a synthetic site assumption.
- Provide an Eko Power Band A MD1 tariff scenario at ₦209.50/kWh from the LASERC September 2026 order, and ₦1,567.50/L Lagos ex-depot AGO midpoint from the MEMAN 1 December 2026 bulletin. Neither is assumed to be the eventual site's actual bill/delivered cost.
- Preserve 135 kW peak, approximately 35 kW overnight baseload and original 40% critical / 60% non-critical split through five proposed load classes.
- Use a conservative islanding simulation: do not credit PV during islanded operation until grid-forming and PV/generator compatibility are explicitly verified.
- All protection settings, cable/breaker ratings, transformer values and device-specific BMS limits remain UNKNOWN.

### T00 gate status

`T00_STATUS = PENDING_OWNER_REVIEW`  
`SOLVER_READY = false`  
`SIMULATOR_IMPLEMENTATION_ALLOWED = false`

For this historical v0.2 Lagos demo candidate, the owner must approve or modify solver-critical fields. Under Section 23.12, this profile is only a cloneable preset; no candidate is a global installation default. Codex must not silently promote it into an approved site configuration. Once approved, the profile must be re-versioned, validated and hashed; only then may T00 be closed and T01 begin.


## 23.11 T00 candidate configuration v0.2 — calculation and model-boundary corrections

T00 v0.2 supersedes v0.1 as the active review candidate; v0.1 is retained as history. The profile remains `PENDING_OWNER_REVIEW`, `SIMULATION_ONLY`, and `solver_ready: false`.

Corrections and additions:

- PV annual yield is day-weighted across the 2026 non-leap year: 1,322.75 kWh/kWp/year; 3.624 kWh/kWp/day; approximately 362.4 kWh/day for 100 kWp. The previous equal-month arithmetic was replaced.
- MVP PV output now uses a net daily PVOUT target distributed by a synthetic 24-point diurnal shape and clipped at 90.91 kWac. NREL's 96% inverter efficiency, 14% system loss and temperature coefficient are reference parameters for a future irradiance-driven path only; they are not reapplied to net PVOUT.
- Synthetic demand daily energy is corrected to 1,927.8 kWh/day using 24 hourly midpoint knots and cyclic piecewise-linear interpolation.
- Diesel fuel-only generation cost is corrected to approximately ₦466.77/kWh at the 75% source point and ₦457.19/kWh at the 100% source point, using ₦1,567.50/L and the cited illustrative fuel points. Delivery, maintenance and start costs remain excluded.
- Eko MD1 tariff sensitivity values are consistently represented across Bands E/D, C, B and A: ₦43.27, ₦52.05, ₦64.07 and ₦209.50/kWh respectively; they remain scenario references only.
- The battery runtime is now distinguished by initial SoC: 142.5 kWh AC across the full 95%-to-20% window; 76 kWh AC from the 60% baseline initial SoC down to 20%; 1.41 hours at 54 kW critical peak under idealised conditions.
- The simulation boundary is explicitly 15-minute quasi-steady-state active-power/energy balance. It does not substantiate sub-minute UPS ride-through, transfer continuity, fault current, transient voltage/frequency stability or protection coordination.
- Islanding is made explicit: do not credit BESS/PV in islanded operation unless grid-forming/compatibility capability flags are verified. A generator open-transition standalone transfer may be represented only as a separately approved simulation assumption; no grid/generator paralleling is assumed.
- T00 owner register now includes T00-25 to acknowledge UPS/critical-load ride-through is unknown and not modelled in the MVP; battery autonomy is distinguished at 60% initial SoC versus a full SoC window.

The corrected candidate files are `T00_reference_configuration_review.md`, `T00_lagos_reference_config_v0.2.yaml`, `T00_owner_review_register_v0.2.csv` and `T00_pack_validation_v0.2.md`. The owner may cross-check these files only as the Lagos synthetic demo preset. They do not define a universal installation profile; use the dynamic configuration design in Section 23.12.


## 23.12 Installation-relative, dynamic site configuration (authoritative T00 design)

**Decision:** SabiGrid EMS must not hard-code one set of PV, battery, inverter, generator, grid, tariff or load values as universal installation parameters. All installation-dependent data is entered or selected per site through a guided, administrator-controlled configuration workflow. The Abuja synthetic commercial profile v1.0 is the approved initial simulation demo seed. The former Lagos v0.2 profile is retained as an optional historical archive only. It is not the global default and must never be silently applied to a newly created site.

### 23.12.1 Product behaviour and scope

- The MVP supports one or more site/installation profiles managed by `SYSTEM_ADMIN`; this is operational multi-site support, not PAYGo customer tenancy.
- `ENGINEER_OPERATOR` can view site configurations, telemetry and validation warnings, and may submit a correction request. It cannot change or activate approved equipment ratings, electrical limits, tariff records or safety policies.
- Individual customer onboarding, customer payment plans, PAYGo receivables and asset ownership transfer remain deferred. A future PAYGo phase can associate customer contracts with a site/asset, but it must not be mixed into the MVP site-commissioning data model.
- The system must support adding, editing, retiring and replacing multiple assets within a site. It must not assume one PV array, one battery bank or one generator.
- The initial demo site is `ABJ-COMM-SIM-001`, created from the approved Abuja synthetic profile. Additional sites start blank or clone an explicitly selected template. A real or different simulated installation must start from a blank profile or an explicitly selected template and supply its own values.

### 23.12.2 Configuration layers

Keep these layers distinct:

1. **System templates/catalogue:** reusable suggested configurations, nominal Nigerian LV/MV reference options, common asset categories and manufacturer/model records. Templates are suggestions, versioned and not automatically trusted as installed facts.
2. **Site configuration:** the particular installation's site details, utility connection, assets, load groups, tariffs, operating policies and simulation settings.
3. **Asset-specific specification:** nameplate values and capabilities for each actual or simulated asset instance. A manufacturer/model selection may prefill sourced candidates, but the administrator must verify applicability and evidence.
4. **Operating policy:** site-approved operational limits and economic priorities. Policies may be more conservative than equipment limits but must never relax manufacturer, regulatory or protection limits.
5. **Runtime measurements:** telemetry values are stored as time-series events and must not overwrite configuration/nameplate values. Measured values and configured ratings are different data classes.
6. **Simulation scenario:** a reproducible synthetic profile, random seed, weather/load scenario and time-step selection. Scenario parameters must not be presented as installed equipment data.

### 23.12.3 Guided site commissioning/configuration workflow

Provide an authenticated admin workflow, with save-as-draft and resume capability:

- **Step 1 — Site identity:** site code, display name, address/area, country, IANA timezone, coordinates (optional), site type, environment (`SIMULATION_ONLY` for MVP), and connection point voltage level (LV/MV).
- **Step 2 — Utility/PCC:** utility/distribution company, feeder (optional), customer category and tariff band (if known), nominal voltage, phase/wire arrangement, frequency, contract/import capacity, export permission/limit, meter/PCC reference and outage/service profile. Tariff must be represented as an effective-dated schedule, not a single timeless hard-coded price.
- **Step 3 — Register assets:** repeatable `Add asset` controls for PV arrays, PV inverters, battery racks/banks, battery PCS/inverters, diesel generators, transformers, UPS, meters and other balance-of-system equipment. Capture manufacturer, model, serial/reference (optional), quantity, nameplate ratings, operating ranges, capabilities and evidence. Allow multiple assets of the same type.
- **Step 4 — Load groups:** repeatable load groups with name/code, measured or assumed peak/average power, profile source, priority P1–P5, critical flag, shed/shift flexibility, permissible operating windows and load profile. Critical/non-critical proportions are calculated from configured groups; never hard-code a 40/60 split globally.
- **Step 5 — Operating policy:** proposed minimum/maximum SoC, reserve, ramp/starts policy, curtailment thresholds, load-shed policy, generator operating policy and approval rules. UI must show the physical limit beside the policy value and reject a policy that exceeds/contradicts a verified physical boundary.
- **Step 6 — Tariffs and fuel:** effective-dated energy tariff schedule including provider, customer class, band, time-of-use periods and charges where applicable; diesel price and delivery cost; optional maintenance/start costs. Every rate must have currency, unit, source, effective dates and verification status.
- **Step 7 — Simulation/data mode:** synthetic versus supplied telemetry profile, weather/location reference, demand profile type, scenario seed, weekday/weekend/season settings, noise/anomaly parameters and 15-minute MVP resolution. Label all generated data synthetic.
- **Step 8 — Evidence and provenance:** attach utility bills, equipment datasheets, site surveys, commissioning records and approved operating procedures. Record source, document/page/section, entered-by, verified-by and date for important fields.
- **Step 9 — Validate and review:** show missing required values, unit errors, incompatible ratings, derived quantities, assumption warnings, unresolved unknowns and capability limitations. Admin can save draft, submit for review, approve and activate a validated version.

### 23.12.4 Dynamic form behaviour and derived values

- Forms are schema-driven by site and asset type. Selecting `DIESEL_GENERATOR` reveals kVA, power factor, prime/standby rating, fuel curve and start characteristics. Selecting `BATTERY` reveals chemistry, nominal/usable kWh, SoC bounds, charge/discharge capability and manufacturer/BMS limits. Selecting `PV_ARRAY` reveals DC kWp, module details, tilt/azimuth and array topology; `PV_INVERTER` captures AC kW, MPPT/DC window and grid-forming/anti-islanding capabilities.
- Allow repeated asset instances and multiple units. Do not assume a fixed asset count or fixed number of load classes.
- Derived values (e.g. generator rated kW = kVA × power factor; PV inverter ratio; usable battery window; aggregate site capacity) are calculated server-side and displayed as derived/read-only values with formula and source inputs. Users may change source inputs, not overwrite a derived value directly.
- An unknown field is `null`/`UNKNOWN`, never zero and never a hidden default. A zero value is a real configured value and must be distinguished from missing information.
- Suggested Nigerian electrical reference values may be prefilled only through an explicitly selected `Nigeria LV reference` template. They remain `REFERENCE_SUGGESTION` until accepted for that site. Voltage level, phase arrangement and utility parameters remain editable per installation.
- The Abuja v1.0 synthetic demo profile can be cloned into a new site draft. Its proposed tariffs, PV yield, generator curve and assumed ratings must keep their provenance and must not be copied as verified manufacturer/site facts.

### 23.12.5 Parameter provenance and evidence model

Every solver-relevant or safety-relevant parameter must carry:

- canonical parameter code/path and value;
- unit code and data type;
- provenance classification: `OWNER_INPUT`, `MANUFACTURER_DATASHEET`, `SITE_SURVEY`, `UTILITY_BILL`, `REGULATORY_REFERENCE`, `ENGINEER_MEASUREMENT`, `SYNTHETIC_ASSUMPTION`, or `DERIVED`;
- verification state: `UNVERIFIED`, `REVIEWED`, `VERIFIED`, or `UNKNOWN`;
- source/document reference (where applicable), page/section, entered-by, verified-by, timestamps and effective dates;
- optional plausible range/sensitivity bounds and an explanatory note.

A parameter sourced from a manufacturer document is not automatically `VERIFIED` for a site until the selected model and document revision match the installed/simulated asset. Derived values must retain the identities/versions of their input parameters.

### 23.12.6 Configuration lifecycle, versioning and runtime binding

Use this lifecycle for each site configuration version:

`DRAFT → PENDING_REVIEW → APPROVED → ACTIVE → SUPERSEDED`

`REJECTED` is a terminal review outcome. A new edit to an approved/active profile creates a new draft version; it never mutates the active version in place. Only one version per site may be active at a time.

Each simulation run, forecast run and dispatch plan must pin:

- `site_id`;
- `site_configuration_version_id`;
- immutable configuration JSON snapshot;
- schema version;
- deterministic SHA-256 configuration hash;
- simulation/data profile version and random seed.

Changing a site configuration does not alter a running simulation. An admin must explicitly start a new run against the new active version. Historical results remain reproducible against the exact profile that produced them.

### 23.12.7 Configuration readiness and validation gates

Readiness is computed by the Go configuration service from schema, provenance, cross-field and capability validations; it is not a user-editable boolean. Suggested states:

- `DRAFT_INCOMPLETE`: required identity/configuration fields missing.
- `READY_FOR_MONITORING`: configuration supports display/asset inventory but not all simulation calculations.
- `READY_FOR_SIMULATION`: all required parameters for the enabled simulation capabilities are present and validated.
- `READY_FOR_FORECASTING`: valid input history/profile and location/weather or load-profile requirements for the enabled forecast models exist.
- `BLOCKED`: contradictory, invalid, unsupported or unsafe parameter combination.

Readiness is capability-specific. For example, unknown generator power factor blocks a generator kW/fuel optimisation capability but need not block a PV-only display. Unknown BESS grid-forming capability prevents the simulator from crediting battery support during island operation. Unknown tariff data may permit a technical dispatch demonstration but blocks a claim of site-specific cost optimisation; an explicitly labelled synthetic tariff scenario may be selected for a simulation-only economic run.

Validation must include positive/range checks, unit compatibility, duplicate asset codes, site/asset associations, aggregate capacity checks, load-group sum/profile consistency, battery SoC ordering, charge/discharge ratings, generator kVA/PF/kW relationships, tariff effective-date overlaps, topology/capability dependencies, missing source evidence and unsupported islanding/synchronisation claims.

The 15-minute energy-balance MVP does not validate cable/breaker sizing, transient protection, fault current, synchronisation, voltage/frequency ride-through or UPS continuity. Those fields may be recorded but must not be represented as engineered/approved by this simulator.

### 23.12.8 Database additions for installation-relative configuration

The current `ops.sites` and `ops.assets` design is the foundation, but add versioned configuration entities:

| Table | Purpose |
|---|---|
| `ops.site_configuration_versions` | Immutable per-site version, lifecycle status, schema version, snapshot JSONB, hash, creator/reviewer/approver and timestamps. |
| `ops.asset_configurations` | Asset-specific ratings/capabilities scoped to a site configuration version; supports multiple same-type assets and historical revisions. |
| `ops.site_load_groups` | Versioned P1–P5 load groups, criticality, profiles, flexibility and curtailment permissions. |
| `ops.site_tariff_schedules` | Versioned and effective-dated import/export tariff periods, customer class/band, currency and source evidence. |
| `ops.configuration_parameter_evidence` | Field-level provenance, source document/page, verification status, unit, entered/verified metadata, sensitivity range. |
| `ops.configuration_validation_results` | Validation report, capability readiness, validator/schema version, blocking errors and warnings. |

All these records must carry `site_id` and `configuration_version_id` where applicable. Simulation, forecast, dispatch, telemetry and event-outbox records already scoped by `site_id` must also reference the immutable configuration version where relevant. Keep stable asset identity in `ops.assets`; put changing ratings/specifications in version-scoped `ops.asset_configurations`.

The approved configuration snapshot is the runtime handoff contract. Go owns site configuration CRUD, versioning, approval, validation and persistence. Python compute services receive a read-only, immutable snapshot over the private versioned API; they must not query or mutate the configuration tables directly. RAG is not the source of truth for exact site ratings or tariffs: the Copilot must use structured Go read tools for current site configuration and use RAG for manuals, standards and explanatory domain knowledge.

### 23.12.9 API and UI/UX requirements

Add authenticated Go endpoints:

- `GET /api/v1/sites` and `POST /api/v1/sites`;
- `GET /api/v1/sites/{site_id}` and `PATCH /api/v1/sites/{site_id}`;
- `GET /api/v1/sites/{site_id}/configuration`;
- `POST /api/v1/sites/{site_id}/configuration/versions` (create draft/clone template);
- `PUT /api/v1/sites/{site_id}/configuration/versions/{version_id}` (edit draft only);
- `POST /api/v1/sites/{site_id}/configuration/versions/{version_id}/validate`;
- `POST /api/v1/sites/{site_id}/configuration/versions/{version_id}/submit`;
- `POST /api/v1/sites/{site_id}/configuration/versions/{version_id}/approve`;
- `POST /api/v1/sites/{site_id}/configuration/versions/{version_id}/activate`;
- `GET /api/v1/sites/{site_id}/configuration/versions` (history/diff).

Build a **Sites & Installations** area with a guided configuration wizard, repeatable asset cards, load-group editor, tariff schedule editor, source/evidence uploads, live derived-value preview, validation summary and version history. Public landing page remains public; operational screens and configuration functions require authentication and RBAC. Only `SYSTEM_ADMIN` can create/edit/submit/approve/activate configuration in the MVP; `ENGINEER_OPERATOR` can view active profiles and submit correction requests.

### 23.12.10 T00 decisions and approval record

T00 is closed for the initial simulation MVP:

- **T00-A — APPROVED:** installation-independent dynamic configuration model, field catalogue, repeatable asset/load structures, provenance, capability-based readiness, immutable versioning, validation and admin workflow.
- **T00-B — APPROVED FOR SIMULATION ONLY:** `ABJ-COMM-SIM-001`, Abuja Synthetic Commercial Microgrid, profile v1.0. Its equipment, grid, load, tariff, fuel, seasonal PV and outage values are explicitly synthetic assumptions selected under the owner's instruction to prepare an Abuja baseline using engineering judgement.

Approval does not represent a physical site survey, installed equipment specification, manufacturer approval, actual AEDC connection/tariff, real diesel quote, protection study or measured Abuja telemetry. Go must validate the imported configuration, compute the canonical hash/readiness and persist it as an immutable version. The seed file is approved, but runtime `ACTIVE` status is granted only by the Go configuration workflow after validation.

Authoritative artefacts:

- `T00_abuja_synthetic_site_profile_v1.1.yaml` — site and asset configuration seed.
- `T00_abuja_synthetic_profiles_v1.0.json` — weekday/weekend demand, load-group, dry-clear/Harmattan-haze/wet-cloudy PV, grid-outage and deterministic disturbance profiles.
- `T00_abuja_synthetic_profile_decision_record_v1.1.md` — owner instruction, assumptions, calculations and limits.
- `T00_abuja_profile_validation_v1.1.md` — schema and cross-field validation report.
- `T00_installation_profile_template_v1.0.yaml` and `site_installation_configuration.schema.json` — blank template and schema for all new sites.

The previous Lagos v0.2 candidate remains historical archive material. It is not the current initial demo preset and must not become a global default.

### 23.12.11 T00 acceptance tests

- Create two sites with different voltage, tariff, PV, battery, generator and load configurations; verify no values leak between sites.
- Create a blank installation and verify that no Abuja/Lagos/demo ratings are silently populated.
- Clone the Abuja seed into a new site and verify every copied value retains its provenance and the new version enters pending review.
- Add two or more PV arrays, battery racks or generators to a single site; verify aggregate ratings are derived correctly and no one-asset assumption exists.
- Change a draft; verify the active profile and existing simulation snapshots remain unchanged.
- Attempt to edit an active/approved configuration directly; verify rejection and require a new draft version.
- Submit invalid/contradictory units, PF, kVA/kW, SoC bounds and tariff date ranges; verify server-side validation rejects them.
- Leave required fields unknown; verify relevant capability readiness is blocked without blocking unrelated monitoring capabilities.
- Verify every field-level source/provenance record is retained and auditable.
- Verify Go passes a frozen, hash-identified configuration snapshot to Python and Python cannot write configuration records.
- Verify an operator cannot approve or activate site configurations.
- Verify a run/dispatch record pins the site, configuration version and hash for deterministic replay.

### 23.12.12 Codex implementation sequence after T00 closure

T00-A and T00-B are complete planning/configuration gates. Do not schedule another T00 owner questionnaire or treat T00 as an application-code task. Implementation begins at T01:

1. **T01:** repository, Go/Python/frontend toolchains, local extension-enabled database, automation, CI, `AGENTS.md`, handover baseline and canonical Abuja/schema/template fixtures. Copy the approved schema/template/Abuja profile/profile library into their canonical repository paths and add offline validation.
2. **T02:** OpenAPI and private Python contracts, including versioned site-configuration snapshot schema and profile-library contract.
3. **T03:** PostgreSQL/TimescaleDB/pgvector provider preflight and Goose migrations, including site configuration version entities and extension checks.
4. **T04:** typed Go domain models, units, provenance, site/asset aggregates, cross-field validation and snapshot hashing.
5. **T05:** Go site/configuration APIs, RBAC, draft/version/approval/activation workflow and audit trail.
6. **T06 onward:** implement synthetic profile generation and Go-owned digital-twin simulation using the approved Abuja profile as one fixture/preset, then proceed in the established dependency order through T24.

The synthetic Abuja profile is a fixture and seed. The implementation must still support arbitrary per-installation inputs, multiple assets of each type, blank site creation, explicit template cloning and independent validation. Do not encode Abuja ratings, tariffs, load proportions, outage statistics or random seed as constants in Go/Python application logic. T00 acceptance tests remain required as software tests during T04/T05/T06 even though the owner approval gate is closed.

### 23.12.13 T00 status after Abuja baseline approval

`T00_A_STATUS = APPROVED_AND_CLOSED`  
`T00_B_STATUS = APPROVED_FOR_SIMULATION_ONLY`  
`INITIAL_DEMO_SITE = ABJ-COMM-SIM-001`
`INITIAL_DEMO_PROFILE_REVISION = 1.1`
`T01_CODEX_HANDOFF = docs/handover/T01_codex_handoff.md`\
`INITIAL_DEMO_PROFILE = T00_abuja_synthetic_site_profile_v1.1.yaml`  
`SYNTHETIC_PROFILE_LIBRARY = T00_abuja_synthetic_profiles_v1.0.json`  
`GLOBAL_HARDCODED_INSTALLATION_PROFILE = PROHIBITED`  
`RUNTIME_READINESS = COMPUTED_BY_GO_ON_IMPORT`  
`RUNTIME_ACTIVE_STATUS = REQUIRES_GO_VALIDATION_AND_EXPLICIT_ACTIVATION`  
`NEXT_CODEX_TASK = T01`
`T01_HANDOFF = docs/handover/T01_codex_handoff.md`
`T00_PROFILE_FIXTURE = config/presets/abuja-synthetic-demo.yaml`

The owner authorised an Abuja synthetic baseline using engineering judgement on 2026-12-04. The approval is limited to repeatable software simulation. It does not establish a physical installation or vendor/utility facts. The old Lagos candidate remains archive-only. No further T00 owner review is required before T01.

## 23.13 Approved Abuja synthetic installation profile v1.1

**Owner decision:** On 2026-12-04 the owner instructed SabiGrid EMS to prepare the initial demo installation for Abuja using engineering judgement and explicitly directed that subsequent work move to implementation. This section records T00-B approval for the initial simulation only.

### 23.13.1 Site identity and profile files

- Site code: `ABJ-COMM-SIM-001`.
- Display name: `Abuja Synthetic Commercial Microgrid`.
- Location context: generic Abuja, Federal Capital Territory reference; no specific real premises.
- Timezone: `Africa/Lagos` (Nigeria local time).
- Environment and data class: `SIMULATION_ONLY` / `SYNTHETIC_NOT_MEASURED`.
- Random seed: `20261204`.
- Simulation step: 15 minutes; forecasting horizon: 180 minutes (12 steps).
- Main configuration: `T00_abuja_synthetic_site_profile_v1.1.yaml` (v1.1 removes an unprovided weather-series reference; no equipment/operating values changed).
- Deterministic time-series/scenario library: `T00_abuja_synthetic_profiles_v1.0.json` (repository destination: `data/synthetic_profiles/abuja_commercial_v1.json`).
- Decision and engineering rationale: `T00_abuja_synthetic_profile_decision_record_v1.1.md`.
- Validation: `T00_abuja_profile_validation_v1.1.md`.

### 23.13.2 Approved synthetic equipment and grid assumptions

| Component | Abuja simulation value | Interpretation |
|---|---:|---|
| PV array | 100 kWp DC | Owner's earlier 100 kW concept interpreted as 100 kWp DC for this simulation. |
| PV inverter | 90 kWac | Synthetic inverter choice; DC/AC ratio = 1.111. |
| LFP battery | 200 kWh nominal | Usable capacity is unknown; energy state uses nominal capacity with SoC policy bounds. |
| Battery PCS | 100 kW bidirectional | Synthetic continuous rating; grid-forming/islanding assumed only for scenario simulation. |
| Battery charge efficiency | 97.5% | One-way synthetic efficiency. |
| Battery discharge efficiency | 97.5% | One-way synthetic efficiency; derived RTE = 95.0625%. |
| Battery SoC policy | 20–95%; initial 60% | Simulation policy only; not a BMS setting. |
| Diesel generator | 150 kVA, assumed PF 0.8, derived 120 kW | kW value is derived from assumed PF; do not represent 150 kVA as 150 kW. |
| Generator minimum loading | 30% (36 kW) | Synthetic constraint; fuel curve defined only from 30–100% load. |
| Utility LV reference | 400/230 V, 50 Hz, three-phase four-wire | Reference simulation values; no specific PCC/meter/transformer is asserted. |
| Utility import limit | 150 kW | Synthetic contract cap; not a confirmed transformer, cable or feeder rating. |
| Export | Not permitted | Simulation policy. |
| Facility coincident peak | 135 kW | Preserves the owner's initial design assumption. |

The generator fuel curve is a synthetic piecewise-linear interpolation table: 36 kW/13.5 L/h, 60 kW/20 L/h, 90 kW/29 L/h and 120 kW/39 L/h. Extrapolation outside 30–100% loading is prohibited. A 500 L tank, 65% initial fuel, 20% low-fuel alert, 1.5 L startup fuel, 5-minute startup delay, 60-minute minimum up-time and 30-minute minimum down-time are synthetic demonstration parameters only.

### 23.13.3 Abuja synthetic demand profile

The weekday facility curve has 24 hourly mean-power samples, 35 kW overnight minimum, 135 kW coincident peak and 1,844 kWh daily energy. Critical and non-critical aggregate peaks are 54 kW and 81 kW respectively. These are split into six repeatable load groups:

| Load group | Priority | Critical | Peak kW | Average kW | Shed policy |
|---|---|---:|---:|---:|---|
| Servers, network and control | P1 | Yes | 24 | 13.66 | Never shed in model |
| Security/emergency lighting/access | P1 | Yes | 12 | 6.83 | Never shed in model |
| Essential pumps | P2 | Yes | 18 | 10.24 | Never shed in model |
| General HVAC/cooling | P3 | No | 50 | 28.46 | Curtailable/deferrable |
| Office/general plug loads | P4 | No | 20 | 11.38 | Curtailable/deferrable |
| Non-essential pumps/discretionary loads | P4 | No | 11 | 6.26 | Curtailable/deferrable |

The 40/60 coincident-peak split belongs only to this synthetic Abuja profile. It is not a SabiGrid EMS-wide default. Weekend critical demand is scaled to 95% and non-critical demand to 62% of the weekday curve. The simulator repeats each hourly mean across four 15-minute steps before applying seeded noise; this preserves each hourly base-energy total before stochastic variation.

### 23.13.4 Abuja synthetic PV and grid profiles

| PV archetype | Daily net AC energy target | Peak hourly mean AC output |
|---|---:|---:|
| Dry-clear | 480 kWh/day | 69.971 kW |
| Harmattan-haze | 390 kWh/day | 61.949 kW |
| Wet-cloudy | 320 kWh/day | 50.795 kW |

PV profile values are net AC at the PV inverter output. The simulator must not apply another generic performance-ratio/inverter-loss factor to these profiles. Values are scenario assumptions, not observed Abuja PV output or a bankable energy yield estimate. No independent hourly weather series is included in the MVP: `weather_profile_id` is null. Seasonal effects are represented directly by the net-AC solar archetypes; the simulator must not infer irradiance or ambient temperature from the PV power curves.

The baseline synthetic grid profile uses a 98% target availability, 0.5 expected events/day, 60-minute mean event duration and 15–180-minute duration bounds. A stress profile uses 95% target availability, one expected event/day, 72-minute mean and 30–240-minute bounds. Deterministic scenarios include a 90-minute grid blackout, 60-minute 50% PV reduction, 60-minute 20% non-critical demand surge and low-diesel alert at 20% tank fraction. These do not claim actual AEDC feeder outage performance.

### 23.13.5 Synthetic economics

- Flat import tariff: **₦220/kWh**.
- Diesel delivered-cost scenario: **₦1,500/L**.
- Provider context: AEDC reference only; no actual AEDC tariff band, customer account or feeder is represented.
- Both prices are explicitly `SYNTHETIC_ASSUMPTION`, effective-dated, editable per site and usable only for simulation comparison. No current market-rate or customer-bill claim may be made from them.
- Generator operating cost is calculated from the fuel curve × configured NGN/L plus configured startup fuel; maintenance/degradation terms remain excluded until separately modelled.

### 23.13.6 Explicit modelling boundaries

- The BESS PCS is assumed grid-forming and island-capable solely to exercise the blackout scenario. The PV inverter is not credited during island mode in MVP and is curtailed.
- Generator/BESS coordinated parallel operation is an abstract simulation assumption; synchronisation and protection transients are not modelled.
- No UPS ride-through, sub-second transfer, fault current, short-circuit, protection coordination, relay settings, cable sizing, transformer/PCC verification or black-start certification is established.
- The site is not real, and no physical equipment is installed or surveyed.
- Battery thermal behaviour and detailed degradation are not modelled beyond the configured initial cost/throughput placeholders.

### 23.13.7 T00 validation and runtime activation

The blank installation template and profile v1.1 each pass installation JSON Schema v1.0 with zero structural errors; the profile passes 23 cross-field/profile checks, as recorded in `T00_abuja_profile_validation_v1.1.md`. All demand, load-group, PV and grid-outage references resolve; `weather_profile_id` is null because no independent weather time series is included. This validates the configuration artefact, not the Go implementation or physical model. Readiness and canonical hash are not manually assigned by the profile; Go computes both on import. The seed is approved, but runtime state becomes `ACTIVE` only after Go validates and stores an immutable configuration version.

### 23.13.8 Canonical artefact fingerprints

- Canonical JSON SHA-256 (profile v1.1): `e8b8fdce9e45c4926e709782db41734aac7bf8ede70d791b63c408a216bdc08d`.
- Profile YAML file SHA-256 (v1.1): `552419bd496f8a789aa9ba2c044de10cdaeb68332c5400fb6edd3c3868a944de`.
- Synthetic profile library JSON SHA-256 (v1.0): `7225c09d37b5f273010b6f57601fc9d288723d268ef88f5d800a9a7df055ccd7`.
- T01 must record hashes of imported files and verify that fixture files match the checked-in manifest.

### 23.13.9 Implementation direction

T00-A and T00-B are closed. **T01 is the next task and is implementation-only.** Codex must copy the approved schema, blank template, Abuja profile and profile library into the canonical repository paths, add offline validation commands and use them as test fixtures. Do not hard-code Abuja-specific parameters into Go or Python modules. New sites must remain blank unless an administrator explicitly selects a profile/template.


# 24. Agent-executable implementation standard and strict codebase build order

**[MANDATORY FOR CODEX AND ALL IMPLEMENTING AGENTS]** This section converts the architecture and task backlog into a controlled implementation contract. It is intended to ensure that an engineer who joins the project midstream can understand the purpose, boundaries, setup, data flow, test strategy and current status without relying on the original developer's memory or private chat history.

The existing T00–T24 task IDs remain authoritative for traceability; T00-A/T00-B are closed, and executable implementation tasks begin at T01. This section decomposes them into ordered sub-tasks, identifies expected codebase ownership, defines professional code comments/docstrings and documentation, and sets mandatory exit gates. It does not approve any outstanding T00 site values, identity provider, managed database provider, embedding model, objective weights or other owner-gated decisions.

## 24.1 Non-negotiable agent rules

1. **Read before coding.** At the start of every task, read this `projectplan.md`, the task's referenced requirements, the current `AGENTS.md` and relevant architecture decision records. Inspect the actual repository and current Git diff before editing.
2. **One task at a time.** Implement exactly one T01–T24 implementation task or one explicitly named sub-task per agent run. T00-A and T00-B are closed owner/design gates; do not rerun them as implementation tasks. T00-derived software validation tests remain required where specified. Do not automatically continue to the next task after the current exit gate.
3. **No invented engineering values.** Unknown values for new or physical sites remain `null`/`UNKNOWN`. The Abuja demo profile is an owner-approved `SIMULATION_ONLY` fixture whose values remain `DESIGN_ASSUMPTION`/`SYNTHETIC_ASSUMPTION`; use it only when explicitly selecting that demo site. Never copy Abuja values into a blank installation.
4. **No architectural substitutions.** Go is the sole public application backend and owner of business workflows. Python is limited to private forecasting/ML, RAG/LLM and owner-approved SciPy MILP/MPC numerical compute. Do not move application state, approval authority, public API or dispatch execution into Python.
5. **One contract, one owner.** OpenAPI owns public API definitions; versioned JSON Schema owns private Python request/response and configuration contracts; Goose owns database schema migrations; `sqlc` output is generated from reviewed SQL queries; Tailwind `app.css` is generated from the CSS entry point.
6. **No hidden state or defaults.** All configuration-dependent decisions must be derived from the active immutable site configuration version and recorded with its ID/hash. A default may be used only when it is explicitly defined as a product-level default, is safe for every affected site, has an owner-approved rationale and is represented in the schema. Site equipment, tariff, load, fuel, grid and protection values are never global defaults.
7. **Tests accompany implementation.** Add or update unit, integration, contract, security or end-to-end tests in the same task that introduces the behaviour. Do not defer tests to T22 if a local test is feasible.
8. **Do not bypass a failed gate.** If a test, migration, provider compatibility check, contract validation or owner decision fails/is missing, stop, report the precise blocker and leave the task incomplete. Do not weaken a constraint merely to get a green test.
9. **Small, reviewable changes.** Prefer cohesive functions, small packages and explicit interfaces. Avoid giant files, hidden global mutable state, unnecessary abstractions, magic constants and broad unrelated refactors.
10. **Document why, not every keystroke.** Comments explain intent, physical meaning, assumptions, units, invariants, security boundaries and non-obvious trade-offs. Do not add comments that merely restate the code.
11. **No claims without evidence.** Report only commands actually run and results actually observed. Clearly distinguish tests passed, tests skipped, environment blockers and unverified assumptions.
12. **Preserve human ownership.** The Abuja synthetic simulation baseline is approved as recorded in Section 23.12.10. Any change to that baseline, any physical-site value, protection threshold, objective coefficient, tariff/fuel scenario or release approval requires a recorded owner decision. Never treat synthetic approval as field verification.

## 24.2 Mandatory comment, docstring and documentation standard

The codebase must be understandable to an experienced engineer who joins without prior project context. Comments should make the code easier to operate, debug and change; comments must not become a substitute for clear names, types, simple functions or tests.

### 24.2.1 Universal commenting rules

Use comments/docstrings to explain:

- **Why:** the design reason for a non-obvious decision.
- **Invariant:** what must always remain true and what breaks if it is violated.
- **Units and basis:** whether a number is kW, kWh, kVA, A, V, Hz, seconds, hours, litres, currency/kWh, per-unit, nominal, usable, DC-side or AC-side.
- **Provenance:** whether a value is manufacturer-verified, regulation-derived, owner-entered, measured, estimated or synthetic.
- **Safety boundary:** why a validation exists, what authority owns a state transition and what must never be bypassed.
- **Concurrency/transaction behaviour:** why a lock, unique key, idempotency key, transaction boundary or event sequence is required.
- **Algorithm choice:** objective, limitations, assumptions and complexity of a non-trivial algorithm.
- **Failure behaviour:** why the code rejects, retries, falls back or abstains in a particular case.

Do not write comments such as `// increment i`, `# loop through items` or `/* set the title */` when the code already says that. Do not use comments to preserve stale code, unexplained acronyms or speculative future behaviour.

### 24.2.2 Go standards

- Run `gofmt` on all Go files. Run `go vet ./...` and the approved linter in CI.
- Every package must have a concise package comment in a `doc.go` or package entry file when the package has non-trivial public responsibility.
- Every exported type, constant, variable and function must have a Go doc comment beginning with its identifier name.
- Document public interfaces by describing the contract and ownership, not by repeating method names.
- For non-trivial private functions, comment on algorithmic intent, units, invariants or concurrency requirements. Do not comment every trivial getter/setter.
- Prefer explicit domain types and named fields over primitive numeric values whose units are unclear. Use suffixes or unit-specific types such as `PowerKW`, `EnergyKWh`, `ApparentPowerKVA`, `EnergyPricePerKWh` and `DurationMinutes` where appropriate.
- Every exported or cross-package function must document expected input validity, side effects and error conditions when these are not obvious from its signature.
- Wrap errors with operation context using `%w`; do not discard errors or use `panic` for expected runtime failures.
- Use `context.Context` for request-scoped work, cancellation, database operations and private compute calls. Do not store request contexts in long-lived structs.
- Add comments around transaction and row-lock boundaries explaining the invariant they protect. Document why idempotency is required on state-changing handlers.
- Avoid global mutable state. Dependencies are passed through constructors/interfaces and wired in `cmd/api`.

**Example — acceptable Go documentation:**

```go
// ValidateDispatch independently checks a candidate schedule against the
// active site's immutable configuration and the latest telemetry snapshot.
// It does not trust the solver's feasibility flag. All powers are expressed
// in kW, energy values in kWh, and state of charge as a fraction in [0, 1].
// A rejected candidate must never be persisted as executable dispatch.
func (s *Supervisor) ValidateDispatch(ctx context.Context, candidate DispatchCandidate, snapshot TelemetrySnapshot) (ValidationResult, error) {
    // Implementation omitted from this documentation example.
    return ValidationResult{}, nil
}
```

### 24.2.3 Python standards

- Use a `pyproject.toml` with pinned runtime/development dependencies and configured Ruff formatting/linting; use Pytest. Adopt static type checking for service boundaries and core algorithms.
- Every service module begins with a short module docstring describing its responsibility and forbidden responsibilities where a boundary matters.
- Public classes and functions require docstrings explaining purpose, arguments, units, return shape, exceptions and important assumptions. Use a consistent Google-style or NumPy-style docstring format across the service; do not mix formats.
- Add type annotations to public functions, Pydantic models and data structures. Avoid `Any` at service boundaries unless the payload is intentionally opaque and validated elsewhere.
- Keep numerical computation in small functions with explicit arrays/shapes/units. Document whether input power is AC or DC, whether energy is nominal or usable, time-step units and whether SoC is a percentage or fraction.
- Do not put database access, user identity, approvals, application workflow or dispatch persistence in Python services.
- Document solver formulation assumptions and solver status mappings next to the implementation and link them to the mathematical specification in Section 7.
- Do not expose secrets, full provider prompts, private source documents or sensitive input payloads in logs.
- Use structured exceptions and response models; do not convert all exceptions into a generic successful response.

**Example — acceptable Python documentation:**

```python
"""Stateless numerical dispatch solver for the private compute service.

This module solves the owner-approved MILP/MPC formulation only. It does
not load site state, read application tables, authorise users, approve plans,
or execute dispatch. All request units and configuration versions are
validated by the service boundary before variables are constructed.
"""

from typing import Sequence


def update_battery_energy(
    energy_kwh: float,
    charge_power_kw: float,
    discharge_power_kw: float,
    interval_hours: float,
    charge_efficiency: float,
    discharge_efficiency: float,
) -> float:
    """Return next-step stored energy in kWh.

    Args:
        energy_kwh: Current stored energy, not nominal battery capacity.
        charge_power_kw: AC-side charging power in kW, non-negative.
        discharge_power_kw: AC-side discharging power in kW, non-negative.
        interval_hours: Time step in hours.
        charge_efficiency: AC-to-stored-energy efficiency in (0, 1].
        discharge_efficiency: Stored-to-AC efficiency in (0, 1].

    Returns:
        Next stored energy in kWh before applying configured bounds.

    Raises:
        ValueError: If power, time or efficiency inputs are outside valid ranges.
    """
    # Implementation belongs to the approved solver/physics task.
    raise NotImplementedError
```

### 24.2.4 SQL and migration standards

- All schema changes are made through reviewed Goose migrations in `db/migrations/`; never use application auto-migration or ad hoc production SQL.
- Each migration begins with a concise header describing purpose, dependencies, lock/availability considerations, data transformation and rollback limitations.
- Add `COMMENT ON TABLE` and `COMMENT ON COLUMN` for engineering values, event sequencing, retention metadata, source provenance and any field whose semantics are not obvious. Include units and whether values are measured, synthetic or derived.
- Use explicit constraints for non-negative capacities, valid SoC bounds, allowed statuses, unique asset/site keys and time validity where appropriate.
- Indexes must be justified by query patterns and validated using `EXPLAIN (ANALYZE, BUFFERS)` on representative test data where practical.
- Hypertable partitioning, retention, continuous aggregates and compression must be covered by migration comments and runbooks. Retention stays disabled or in a safe development mode until a deployment-specific owner approval and restore test.
- Document why transaction boundaries and locks protect state transitions, per-site event sequence ordering and double-execution prevention.
- Keep audit history append-only for runtime roles. Corrections use compensating/audit events, not silent edits.
- Generated `sqlc` files are not edited by hand; edit source SQL and regenerate.

### 24.2.5 JavaScript, HTML and CSS standards

- Use semantic HTML and accessible controls. HTML files contain structure and content, not business logic or large inline style blocks.
- Use ES modules with one clear responsibility per file. `api.js` owns common request handling; feature modules own their UI state and interactions.
- Add JSDoc for exported/shared functions, public data shapes, event handlers with non-obvious behaviour and asynchronous operations. Use explicit error handling and abort/cancellation where a request may outlive a view.
- Avoid comments that repeat Tailwind utility classes. Use `tokens.css` comments to explain design-token groups and `components.css` comments for non-obvious states/behaviour.
- `app.css` is generated and must never be hand-edited. Update `input.css`, `tokens.css` or `components.css`, then rebuild.
- HTML comments should identify major page sections or intentional accessibility/workaround decisions only; do not annotate every element.
- Keep Chart.js configuration and lifecycle in `charts.js`; destroy/reuse chart instances correctly to avoid duplicated canvases and listeners.
- All dynamic readings must carry source/status metadata and visible synthetic/stale states; never insert placeholder readings that look real.

### 24.2.6 Configuration and schema standards

- JSON Schema properties must include `title`, `description`, type, unit, nullable/required semantics, bounds/enums and examples where applicable.
- YAML templates must include concise comments for provenance/status and non-obvious configuration rules. Blank installation templates must not contain site-specific values from Abuja, Lagos or any other demo preset.
- Every site-specific input must have a provenance classification and verification state. Derived fields must identify their source fields and derivation formula.
- Contract/schema version changes must be explicit and compatibility-tested. Do not silently change an existing field's unit, meaning or nullability.

## 24.3 Mandatory engineering documentation and engineer handover standard

The repository must enable an engineer with no previous SabiGrid EMS context to understand the system, run it, test it and locate the relevant module without consulting the original author. The following documents are required; they are implementation deliverables, not optional polish.

| File | Required contents | Created/maintained by |
|---|---|---|
| `README.md` | Product summary, architecture thumbnail, prerequisites, one-command setup, run/test commands, service URLs, demo limitations | T01, updated every release |
| `AGENTS.md` | Concise agent rules, mandatory project-plan reading, task discipline, language boundaries, prohibited changes, test/report requirements | T01; update when governance changes |
| `CONTRIBUTING.md` | Branching/PR process, formatting, linting, tests, migration rules, commit conventions and review checklist | T01 |
| `docs/architecture/system-context.md` | System context, actors, system boundary, public/private services | T02/T05 |
| `docs/architecture/service-boundaries.md` | Go/Python responsibilities, data ownership, prohibited dependencies and failure boundaries | T02/T05 |
| `docs/architecture/data-flow.md` | Telemetry→forecast→solver→Go validation→approval/execution and RAG flows | T04/T12/T17 |
| `docs/architecture/deployment-topology.md` | Local/test/hosted topology, network boundaries, storage and secrets | T23/T24 |
| `docs/adr/ADR-*.md` | Context, decision, alternatives, consequences and status for every material architecture choice | As decisions are made |
| `docs/database/schema-map.md` | Schema/table relationships, extension use, hypertable and vector-index design, migration procedure | T03 |
| `docs/database/backup-restore.md` | Backup scope, object storage coordination, restore commands and validation | T23/T24 |
| `docs/api/README.md` | OpenAPI source, generation commands, auth conventions, error envelope and contract-test process | T02 |
| `docs/modules/go-backend.md` | Go package map, wiring, handlers/services/repositories and test locations | T05/T12 |
| `docs/modules/python-compute.md` | Python service modules, internal API, schemas, timeout/resource behaviour and local run commands | T09/T11/T15–T17 |
| `docs/modules/digital-twin.md` | Simulation clock, entities, equations, state transition and repeatability | T07 |
| `docs/modules/forecasting.md` | Features, targets, model registry, data splits, metrics and model selection evidence | T09 |
| `docs/modules/optimization.md` | Variables, objective terms, constraints, solver parameters/statuses and failure modes | T10/T11 |
| `docs/modules/rag.md` | Ingestion, chunking, embedding, collections, retrieval, citations, evaluation and prompt-injection controls | T15–T17 |
| `docs/modules/frontend.md` | Routes, components, JS modules, CSS build and API/SSE usage | T18–T21 |
| `docs/runbooks/local-development.md` | Clean machine bootstrap, prerequisites, environment variables and start/stop commands | T01 |
| `docs/runbooks/database-migrations.md` | Local DB up, extension checks, Goose up/down/status, sqlc generation and rollback cautions | T03 |
| `docs/runbooks/service-failures.md` | Python timeout, DB outage, stale telemetry, LLM outage, SSE replay and fallback behaviour | T14/T23 |
| `docs/handover/new-engineer-quickstart.md` | 30-minute orientation path, component map, commands, current risks, task status and first safe change | T01, maintained continuously |
| `docs/handover/definition-of-done.md` | Release and task-level acceptance checklist | T01/T24 |
| `docs/limitations/known-limitations.md` | Simulation-only boundaries, unverified parameters, unsupported protection/field claims and deferred features | T01, updated each task/release |

Every significant package/service directory should also have a small `README.md` when its purpose, local test command or operational behaviour is not obvious from the root documentation.

### 24.3.1 The engineer joining in the afternoon test

A new engineer should be able to follow `docs/handover/new-engineer-quickstart.md` and, without asking the original author:

1. Identify the current product scope and what is deliberately out of scope.
2. Draw the Go/Python/database/browser responsibility boundary.
3. Start local dependencies and the application using documented commands.
4. Run the unit, integration and contract test suites.
5. Find the public OpenAPI contract and private Python JSON Schemas.
6. Find the database schemas, latest migration and safe local reset command.
7. Trace one telemetry snapshot through forecast, solver candidate, Go safety validation and dashboard event.
8. Trace one RAG question through collection selection, retrieval, source citation and Copilot response.
9. Locate current implementation task, completed tasks, blockers and owner decisions.
10. Identify what the simulator cannot claim about real physical equipment.

If any of these require oral explanation from the original author, the handover documentation is incomplete.

## 24.4 Repository documentation and code ownership map

The following map is the intended codebase responsibility. Codex may add files within the relevant module, but must not move responsibilities across these boundaries without an approved ADR.

| Codebase | Owns | Must not own |
|---|---|---|
| `cmd/api/`, `internal/api/` | Public Go server, routes, middleware, request/response mapping | Numerical ML/RAG model implementation |
| `internal/auth/`, `internal/users/` | Identity integration, session validation, RBAC/permissions | Frontend-only authorisation |
| `internal/assets/` | Site, asset, load-group, tariff and immutable configuration version workflows | Manufacturer facts not supplied/verified |
| `internal/simulation/` | Simulation clock, authoritative run lifecycle and state transitions | Python-owned live simulation state |
| `internal/dispatch/` | Forecast/solver orchestration, plan persistence, lifecycle | Solver's independent numerical algorithm |
| `internal/control/` | Independent deterministic safety checks and fallback decisions | LLM or RAG policy interpretation |
| `internal/approvals/` | Approval transitions, idempotency and execution records | Python approval authority |
| `internal/telemetry/` | Go-side telemetry repositories and query services | Vector retrieval |
| `internal/knowledge/` | Document metadata, upload/approval/version governance and access control | Embedding or LLM provider internals |
| `internal/events/` | Transactional outbox, SSE replay and client event delivery | In-memory-only durable event source |
| `internal/storage/` | pgx transactions, sqlc query integration and repository plumbing | Ad hoc SQL schema changes outside Goose |
| `services/python-compute/app/forecasting/` | Forecasting features, inference and evaluation | User/session/approval/business state |
| `services/python-compute/app/optimization/` | Stateless SciPy MILP/MPC numerical computation | Reading/writing operational DB; approving/executing dispatch |
| `services/python-compute/app/rag/`, `embeddings/`, `retrieval/` | Extraction, chunking, embedding, retrieval and answer evidence assembly | Document approval, user authorisation or operational configuration authority |
| `static/` | HTML, compiled styling source, browser behaviour and chart rendering | Business rules, private secrets or direct DB access |
| `db/migrations/` | Authoritative Goose SQL migration history | ORM auto-generated schema mutations |
| `db/query/` | Reviewed SQL source consumed by sqlc | Hand-edited generated query code |
| `docs/`, root Markdown | Human/agent operating contract and handover material | Unreviewed claims of implemented functionality |

## 24.5 Strict codebase implementation order and sub-task gates

**Ordering rule:** complete each listed sub-task in order, pass its exit gate, update the implementation status and only then proceed. Sub-tasks inside one task can be split into separate Codex prompts. The agent must not combine unrelated tasks because they share a programming language. Codebase boundaries and dependencies take precedence over convenience.

### Gate 0 — Owner decisions (closed for the initial simulation baseline)

| Order | Sub-task | Exact outputs | Status / exit evidence |
|---|---|---|---|
| 0.1 | T00-A: installation-independent configuration contract | `site_installation_configuration.schema.json`, blank installation YAML template, field/provenance/readiness/validation specification | **COMPLETE / OWNER-APPROVED.** Dynamic per-installation model; blank profile has no site equipment/tariff/load defaults. |
| 0.2 | T00-B: initial synthetic Abuja demo installation | `T00_abuja_synthetic_site_profile_v1.1.yaml`, profile library JSON, decision record and validation report | **COMPLETE / OWNER-APPROVED FOR SIMULATION ONLY.** 23 schema/cross-field checks reported in validation artefact; Go must still validate, hash, persist and activate runtime version. |
| 0.3 | Architecture gates | Provider/extension compatibility, authentication/session, embedding profile and future numerical-policy refinements | **IMPLEMENTATION GATES.** Resolve within T03/T05/T15 or affected task; do not block unrelated T01 work. |

Gate 0 is closed. T01 is the next task. No T00 site-value questionnaire remains open for the approved synthetic Abuja demo. Any additional site starts blank or from an explicitly selected template and requires its own review/approval.

### Gate 1 — Repository, build tooling and contribution controls (T01)

Implement in this exact order:

1. T01.1 — root project controls: `AGENTS.md`, `CONTRIBUTING.md`, `.editorconfig`, `.gitignore`, `.env.example`, `README.md` skeleton and implementation-status file.
2. T01.2 — Go module: `go.mod`, `cmd/api/main.go` skeleton, `internal/` package placeholders with package docs, pinned tool versions.
3. T01.3 — Python package: `services/python-compute/pyproject.toml`, application package, Pydantic settings skeleton, Ruff/Pytest/type-check configuration; no business algorithms yet.
4. T01.4 — frontend package: `package.json`, Tailwind v4 CLI, CSS entry/tokens/components, HTML page shells and JS module shells; create reproducible build scripts.
5. T01.5 — local infrastructure: Docker Compose for local PostgreSQL with both required extensions, health checks, optional object-storage emulator if selected, named volumes and reset-safe commands.
6. T01.6 — root automation: Makefile targets for bootstrap, format, lint, test, build, contract generation/check, DB up/down/migrate/status and local run.
7. T01.7 — CI workflow: Go format/vet/test, Python format/lint/type-check/test, frontend CSS build/lint/test, migration/contract static checks and secret scanning.

**T01 exit gate:** a clean checkout can be bootstrapped using the documented quickstart; no paid AI key is required to build/test the skeleton; all language toolchains run; local DB reports both extensions; CI passes; no module contains placeholder business logic presented as complete.

### Gate 2 — Contracts and schemas before implementation (T02)

1. T02.1 — public API: author `api/openapi.yaml` for authentication-independent route shapes, site/configuration, telemetry, simulation, forecast, dispatch, approvals, knowledge and health endpoints. Mark protected operations and permissions.
2. T02.2 — configuration contract: finalise versioned site-installation JSON Schema and canonical JSON serialization/hash fixtures.
3. T02.3 — Python private contracts: create versioned JSON Schemas for forecast, MILP/MPC solve, RAG ingestion, retrieval and Copilot answer generation under `contracts/python-compute/v1/`.
4. T02.4 — event contract: define SSE event envelope, event types, payload version, `event_seq`, cursor and reset-required response.
5. T02.5 — error/idempotency conventions: define problem/error envelope, correlation/trace IDs, idempotency key behaviour, timeouts and error-to-HTTP mapping.
6. T02.6 — code generation: configure pinned `oapi-codegen`, generate Go API interfaces/types into a generated package and add deterministic generation checks.
7. T02.7 — cross-language fixtures: create valid/invalid JSON fixtures and validate them from Go and Python tests.

**T02 exit gate:** OpenAPI and JSON Schemas are reviewed; code generation is deterministic; Go and Python accept/reject the same fixtures; API docs show units, status codes, auth and idempotency semantics. No feature handler may invent a private payload.

### Gate 3 — Database provider, migrations and typed query layer (T03)

1. T03.1 — provider preflight: prove the selected managed service/tier/version supports PostgreSQL, `timescaledb` and `vector` in the same database; record extension versions, limitations, connection limits, backup/PITR and storage behaviour. Keep provider selection open until evidence exists.
2. T03.2 — local parity: pin a local database container with the same supported major/extension versions or document the exact parity gap.
3. T03.3 — Goose foundation: add migration runner configuration, migration status command and migration CI; Goose is the only migration authority.
4. T03.4 — schema/extensions/roles: create logical schemas and least-privilege principals; extensions are installed by a privileged migration/operator, not runtime roles.
5. T03.5 — operational tables: sites, assets, immutable configuration versions, load groups, tariff schedules, simulation runs, snapshots, forecasts, dispatch, approvals, users/roles/permissions and idempotency records.
6. T03.6 — telemetry: `telemetry.measurements` hypertable, time/site/asset indexes, continuous aggregates and retention policies disabled or safely gated until approved.
7. T03.7 — RAG tables: collections, documents, chunks, embeddings, ingestion jobs, retrieval logs and knowledge audit records; enforce embedding model/dimension metadata.
8. T03.8 — audit/events: append-only `audit.audit_events`, `ops.site_event_cursors`, `ops.event_outbox` and approval validation-event tables.
9. T03.9 — indexes and query plan: B-tree/GIN/vector indexes justified by query paths; HNSW only after exact-search baseline and recall/latency benchmark.
10. T03.10 — sqlc: write reviewed SQL in `db/query/`, generate typed Go query code and add compile/integration tests.
11. T03.11 — backup/restore and migration verification: fresh install, upgrade, safe rollback where possible, restore to clean DB, extension validation and least-privilege checks.

**T03 exit gate:** schema builds from empty DB; all migrations are recorded; extension compatibility report exists; sqlc generation is deterministic; telemetry, exact vector search, FTS and transaction tests pass. No runtime auto-migration.

### Gate 4 — Domain types, units, provenance and configuration validation (T04)

1. T04.1 — canonical units: specify internal units and conversion boundary (power kW, energy kWh, apparent power kVA, voltage V, current A, frequency Hz, energy tariff currency/kWh, fuel L, timestamps UTC, simulation interval hours).
2. T04.2 — Go domain types: create site, asset, load-group, tariff, provenance, readiness and configuration-version types in `internal/assets/` and relevant domain packages.
3. T04.3 — Python DTOs: mirror only versioned service contracts using Pydantic models; do not create an independent site configuration authority.
4. T04.4 — validation: positive/range, unit, PF/kVA/kW, SoC order, asset uniqueness, topology dependency, tariff date overlap and capability readiness rules.
5. T04.5 — canonical snapshots: deterministic ordering/serialization, schema version, immutable content hash and fixture parity between Go/Python.
6. T04.6 — invariant tests: dimensional conversions, derived ratings, null/unknown handling, provenance preservation and no cross-site contamination.

**T04 exit gate:** typed domain contracts and validation are stable; no unlabelled engineering floats cross the service boundary; hash fixtures match; unknown data blocks only dependent capabilities.

### Gate 5 — Go application foundation and configuration authority (T05)

1. T05.1 — application composition: `cmd/api/main.go`, dependency wiring, configuration loading and graceful shutdown.
2. T05.2 — HTTP base: Chi router, request ID, structured logging, panic recovery, timeouts, body limits and consistent error middleware.
3. T05.3 — health: liveness/readiness with dependency status that does not leak secrets.
4. T05.4 — pgxpool and transaction manager: context-aware acquire, pool metrics and transaction helpers.
5. T05.5 — repository/service/handler boundaries: handlers map HTTP; services enforce use cases; repositories own SQL interaction.
6. T05.6 — site/config service: create/list/read site; create/edit draft; validate; submit; approve; activate; immutable version history and configuration diff.
7. T05.7 — provenance/readiness: field-level source evidence and capability readiness computed in Go.
8. T05.8 — RBAC enforcement points: deny-by-default middleware and service-level permission checks; keep production identity provider blocked until R-016 is closed.
9. T05.9 — audit/outbox hooks: ensure state changes can be audited and later paired atomically with outbox events.
10. T05.10 — API integration tests against real PostgreSQL and role fixtures.

**T05 exit gate:** Go is the only authority for site/configuration lifecycle; active versions cannot be edited; permission tests pass; the Go server starts/stops cleanly and serves generated contract routes.

### Gate 6 — Synthetic profile generation and digital twin (T06–T07)

**T06 sub-tasks:**
1. Define scenario parameter schema and deterministic seed policy.
2. Implement configurable load-group curves and site-specific demand synthesis in the Go simulation domain; preserve synthetic provenance.
3. Implement solar availability profile using the site's selected location/weather/profile input and clearly documented net/gross PV model path.
4. Implement grid availability/outage, tariff schedule, generator/fuel and disturbance scenario generators from the active site snapshot.
5. Export deterministic train/validation/test datasets for Python modelling without allowing Python to own live simulation state.
6. Add reproducibility, bounds, timezone, leap-day, daylight-saving (if relevant), missing input and schema tests.

**T06 exit gate:** identical seed + immutable site configuration hash + scenario version yields identical synthetic inputs; every synthetic column/series is labelled; no fixed Abuja, Lagos or other demo-site assumptions leak into blank or unrelated sites.

**T07 sub-tasks:**
1. Implement simulation clock and step orchestration in Go using UTC storage and explicit site timezone for calendar profiles.
2. Implement component state models: PV, utility, generator, battery and load groups; multiple same-type assets must aggregate correctly.
3. Implement AC power balance and energy state update with explicit conversion efficiencies and interval hours.
4. Implement operating mode/capability guards, including islanding limitations and no assumed grid-forming capability.
5. Persist simulation run, state snapshot, active configuration version/hash and deterministic seed.
6. Implement scenario injection/reset with audit/event records.
7. Add property and invariant tests: energy conservation, SoC bounds, asset limits, state transition, reproducibility and site isolation.

**T07 exit gate:** no solver run can start against a profile not marked `READY_FOR_SIMULATION` and active; simulator trace is repeatable and power/energy invariants pass.

### Gate 7 — Baseline controller and benchmark harness (T08)

1. Define simple documented rule-based baseline policy; no hidden heuristics.
2. Run baseline against fixed initial states, profiles, configuration snapshots and disturbance seeds.
3. Record cost components, critical energy not served, curtailment, fuel, grid import, renewable utilisation and battery throughput.
4. Ensure benchmark artefacts include code commit, seed, data/config/model versions and metric definitions.
5. Test repeatability and fair paired comparison.

**T08 exit gate:** baseline results are reproducible before the advanced optimiser is claimed to improve anything.

### Gate 8 — Forecast service (T09)

1. Freeze chronological train/validation/test splits and baseline forecasts before tuning.
2. Implement naïve, seasonal-naïve and exponential-smoothing baselines.
3. Implement demand candidate models (e.g. LightGBM/CatBoost) only when data quantity/features support them.
4. Implement physics-informed PV forecast using available solar/weather inputs; add ML residual correction only if held-out results justify it.
5. Define uncertainty/interval output and missing-input fallback.
6. Evaluate by horizon, time of day and scenario; report MAE/RMSE/WAPE with limitations.
7. Package inference as a private Python API with strict versioned input/output schema and model artifact metadata.

**T09 exit gate:** model selection is evidence-based per target; no random temporal split leakage; if a learned model does not outperform a simple baseline, the baseline remains selected.

### Gate 9 — Mathematical optimisation design and numerical solver (T10–T11)

**T10 design gate (must be owner-reviewed before code):**
1. Publish variable/parameter/constraint glossary with symbols, units, domain and time index.
2. Define objective terms and lexicographic priority: hard safety/critical feasibility first, then operating cost, curtailment, degradation proxy and renewable utilisation according to owner-approved policy.
3. Define battery energy/SoC dynamics and mutually exclusive charge/discharge mode.
4. Define generator on/off, minimum/maximum load, ramp/startup/min-up/down assumptions only when parameters exist.
5. Define grid import/export/availability, PV curtailment and asset capability constraints.
6. Define load shedding by explicit load-group flexibility/priority, not a universal 40/60 split.
7. Define receding-horizon operation and execute first interval only.
8. Define infeasibility diagnosis, no-incumbent/time-limit treatment and deterministic fallback handoff.
9. Validate units and run small hand-calculated cases independently of SciPy.

**T10 exit gate:** owner approves formulation, all weights/penalties/limits are parameterised, hard constraints cannot be relaxed by LLM, and reference cases have expected results.

**T11 solver implementation order:**
1. Parse and validate the private request schema.
2. Build index maps and decision variable bounds.
3. Build objective terms separately and expose component contributions.
4. Add constraints in named groups and test each group independently.
5. Construct integrality/binary modes and generator decisions.
6. Invoke `scipy.optimize.milp` with controlled time/gap/node options.
7. Map every solver status to the versioned response enum.
8. Recompute power balance and objective components from the returned candidate independently in Python for diagnostic integrity.
9. Return candidate schedule, solver diagnostics and input hashes only; no application approval or execution status.
10. Add test fixtures for optimal, feasible-limit, infeasible, unbounded, time-limit-with/without-incumbent, malformed and cancelled requests.

**T11 exit gate:** stateless internal solver passes mathematical, contract, resource-limit and security tests; Go remains the only application-state authority.

### Gate 10 — Go orchestration, safety and approvals (T12–T14)

**T12 Go orchestration and identity:**
1. Implement private Python HTTP clients with timeout, correlation ID, schema validation and bounded transient retry.
2. Implement forecast/solver orchestration and immutable snapshot assembly.
3. Integrate approved OIDC/session strategy when R-016 is resolved; never invent a custom password system.
4. Implement `SYSTEM_ADMIN` and `ENGINEER_OPERATOR` permissions with deny-by-default checks.
5. Persist forecast/dispatch candidate through Go-owned repositories and capture configuration/telemetry/model versions.
6. Add contract, failure and permission tests.

**T12 exit gate:** Python outages do not corrupt Go state; no Python route is public; role permissions work; Go can explain which versioned inputs produced a candidate.

**T13 independent safety:**
1. Validate response correlation, versions, units, finite numeric values and horizon size.
2. Independently recompute balance and asset-level feasibility in Go.
3. Check SoC, battery charge/discharge exclusivity, generator modes/min-load, grid status, PV availability and load priorities.
4. Check data freshness and active config hash.
5. Return typed validation results and reason codes.
6. Implement deterministic fallback and emergency states for infeasible/unavailable compute.
7. Test deliberately unsafe but solver-labelled-OPTIMAL responses.

**T13 exit gate:** no candidate reaches approval/execution unless Go independently validates it; no AI service can bypass this rule.

**T14 approvals and SSE:**
1. Implement the approved persisted approval state enum and guarded transition service.
2. Add decision idempotency, expiry, actor, plan version, telemetry snapshot and config version binding.
3. Record fresh pre-execution revalidation separately in `ops.approval_validation_events`.
4. On successful revalidation, record simulated execution; on failed revalidation, set `INVALIDATED`; on execution fault, use `EXECUTION_FAILED`.
5. Insert state change and outbox event in one DB transaction; allocate per-site sequence through the transactional cursor row.
6. Implement authenticated SSE replay with `Last-Event-ID`, batch bounds, heartbeat, stale-cursor reset and client idempotency.
7. Add concurrency, duplicate click, disconnect/reconnect, site isolation and restart tests.

**T14 exit gate:** one decision produces at most one execution; committed state always has a durable event; SSE replay cannot miss or duplicate an authoritative state transition.

### Gate 11 — RAG knowledge pipeline and Copilot (T15–T17)

**T15 ingestion/governance:**
1. Go validates uploader permission, file size/type and creates an ingestion job/document record.
2. Store original file in persistent object storage; record content hash, source, version and access classification.
3. Private Python extracts text/tables/page references and flags OCR/manual-review pages; never silently index missing pages.
4. Chunk semantically while retaining source page, section, equipment/model metadata and token count.
5. Generate embeddings using the owner-approved embedding model/dimension; store model version and dimension.
6. Return processing outcome to Go; only Go reviewer/admin can approve and activate the document.
7. Handle duplicate hash, revised document, supersession and archive.

**T15 exit gate:** only approved/current documents retrieve; source and page attribution survives ingestion; Python cannot approve its own output.

**T16 retrieval/evaluation:**
1. Implement collection router (`GENERAL`, `PROJECT`, `BOTH`) with Go authorization filter.
2. Implement exact vector and PostgreSQL FTS candidate retrieval.
3. Combine ranks using RRF and metadata filtering; HNSW only after recall/latency evidence.
4. Assemble bounded evidence context with source/version/page/section IDs.
5. Build human-labelled question/evidence dataset and evaluate Recall@K, MRR, citation correctness, abstention and cross-collection isolation.
6. Add prompt-injection and untrusted-content tests.

**T16 exit gate:** retrieval is measurable, evidence traceable, unauthorized collection access impossible and unsupported questions abstain.

**T17 Copilot:**
1. Define read-only tool contracts for active site config, telemetry, forecast, dispatch and RAG evidence.
2. Go authorizes every tool request and supplies only relevant data.
3. Private Python assembles provider request and generates an answer from verified context.
4. Validate response schema/evidence status/citation IDs; Go resolves source links and applies permission filters.
5. Add AI provider timeout/rate-limit/fallback/disabled behaviour.
6. Test that prompt injection and model output cannot cause a write, approval, config change or dispatch.

**T17 exit gate:** Copilot answers with traceable evidence or explicitly abstains; EMS continues without LLM access; no write tool exists.

### Gate 12 — Frontend, screen implementation and UX (T18–T21)

**T18 design system:**
1. Build Tailwind CSS v4 through the CLI and produce external compiled `app.css`.
2. Implement design tokens, typography, spacing, panels, cards, buttons, badges, form controls, dialogs and alert states.
3. Implement accessible shared shell/navigation and responsive breakpoints.
4. Implement API client and SSE client wrappers with cancellation, reconnect and typed error handling.
5. Add visual/component checks and document token/component usage.

**T18 exit gate:** components follow the approved design system; no CDN Play usage in deployment; focus/contrast/reduced-motion requirements pass.

**T19 Sites & Installations:**
1. Implement site list/create and blank/clone workflows.
2. Build wizard sections in order: site identity/location → utility/tariff → assets → load groups → operating policies → provenance → review/validate → submit/approve/activate.
3. Support multiple same-type assets and load groups; dynamically show fields based on selected equipment capability.
4. Show field units, help text, source status, unknown state, derived preview and blocking/warning validation.
5. Add immutable configuration history/diff and clear readiness status.

**T19 exit gate:** blank profile has no hidden equipment defaults; owner/site config is versioned; operator cannot approve/activate.

**T20 landing and operations dashboard:**
1. Implement landing page structure using approved UI/UX spec.
2. Implement site selector and active configuration/demo status.
3. Implement operational status, energy KPI cards and clear units/source/stale/synthetic markers.
4. Implement power-flow visual and Chart.js demand/supply/forecast series.
5. Implement scenario controls, decision log, alarms and approval cards.
6. Integrate SSE with state snapshot/replay/reset and idempotent rendering.
7. Implement Copilot launcher/panel and citations only after T17 is stable.

**T20 exit gate:** dashboard never presents invented values as live; selected site/config version is visible; all state-changing controls are permissioned and tested.

**T21 Knowledge Centre:**
1. Implement collection navigation, document list and source metadata.
2. Implement admin upload, processing status, review/approve/reject/archive and version view.
3. Implement retrieval playground with `GENERAL`, `PROJECT` and `BOTH` scopes as permitted.
4. Display retrieved passage, source page/version, evidence status and answer citations.
5. Implement empty/error/unsupported/OCR-required/conflicting-document states.

**T21 exit gate:** document governance and RAG citations work end-to-end; role restrictions are enforced server-side.

### Gate 13 — End-to-end, security, performance and release (T22–T24)

**T22 end-to-end:**
1. Test new admin login, site creation, blank profile, clone, validation, approval and activation.
2. Test simulation, anomaly injection, baseline/forecast/dispatch, safety check, approval and simulated execution.
3. Test knowledge upload, approval, retrieval, grounded Copilot answer and abstention.
4. Test operator permission boundaries and invalid actions.
5. Test responsive layouts, keyboard navigation, accessible names, focus, chart alternatives and reduced motion.

**T22 exit gate:** critical workflows pass on target browser/viewport matrix and test data is resettable/reproducible.

**T23 security/resilience/performance:**
1. Run dependency and secret scans, auth/RBAC tests, upload checks and prompt-injection suite.
2. Test database/Python/LLM/embedding provider failures and recovery.
3. Test backup/restore including object storage references and extension/index re-creation.
4. Measure API, SSE, telemetry, forecast, solver and RAG performance against agreed local/demo budgets.
5. Validate logs/metrics/traces and remove sensitive payloads/secrets.
6. Validate retention/aggregate jobs in a disposable environment before enabling them in persistent deployment.

**T23 exit gate:** risks are documented, no critical/high security defect remains unresolved, backup restore is verified and resource budgets are measured or explicitly owner-approved as demo limitations.

**T24 release and handover:**
1. Produce versioned Go/Python/frontend/database build artifacts.
2. Produce deployment manifests and environment-specific configuration without committing secrets.
3. Run clean-room setup from documented instructions.
4. Run all migrations from empty DB and verify required extensions.
5. Run full test/lint/format/contract/code-generation gates.
6. Complete `docs/handover/new-engineer-quickstart.md`, operator/admin guide, troubleshooting guide and known-limitations list.
7. Tag release, record commit, schema/config/model versions and release checklist.

**T24 exit gate:** another engineer can deploy, test, explain and operate the simulation MVP using repository documentation; no unverified physical-control or real-world performance claim is made.

## 24.6 T01 implementation handoff — repository, toolchain and CI only

**Task status:** `READY` after T00-A/T00-B closure. **This is the only task Codex is authorised to execute next.** Read this section together with the detailed task prompt in `docs/handover/T01_codex_handoff.md`.

### Objective

Create a clean, reproducible monorepo foundation for the approved SabiGrid EMS architecture. Establish the Go application backend skeleton, private Python compute-service skeleton, frontend toolchain, extension-enabled local PostgreSQL environment, repository documentation, Makefile commands and CI. Import the approved installation schema, blank template and Abuja synthetic fixture into canonical repository paths. Do not implement simulation, forecasting, optimisation, RAG behaviour, authentication business workflows, operational APIs or database migrations in T01.

### Exact T01 sub-task order and outputs

1. **T01.1 — Repository controls and handover baseline**
   - Create `AGENTS.md` from Section 24.1–24.4; it must instruct future agents to read `projectplan.md` and execute one task at a time.
   - Create `CONTRIBUTING.md`, `.editorconfig`, `.gitignore`, `.env.example`, `README.md` skeleton and `docs/status/implementation-status.md`.
   - Create `docs/architecture/`, `docs/adr/`, `docs/api/`, `docs/database/`, `docs/modules/`, `docs/runbooks/`, `docs/handover/` and `docs/limitations/`.
   - Add `docs/handover/first-afternoon-guide.md` with clone, tool versions, bootstrap, run, test, logs, architecture map and support/escalation process.
2. **T01.2 — Go application module skeleton**
   - Initialise the Go module and pinned tool versions.
   - Create `cmd/api/main.go` with configuration loading, structured logger setup, graceful shutdown and health/readiness route placeholders only.
   - Create package skeletons and package documentation under `internal/` according to Section 24.7.
   - Use Go `net/http` + Chi v5; no business handlers or database repositories beyond health/readiness placeholders.
3. **T01.3 — Private Python compute-service skeleton**
   - Create `services/python-compute/pyproject.toml`, package layout, Pydantic settings, structured logging, health/readiness placeholders, Ruff, Pytest and Python type-check configuration.
   - Keep this service private/internal. No public UI/API, database authority, application state, approvals or dispatch execution.
   - Do not implement forecasting, SciPy MILP/MPC, RAG ingestion/retrieval or LLM calls in T01.
4. **T01.4 — Frontend build skeleton**
   - Create `package.json`, Tailwind CSS v4 CLI scripts, `static/css/input.css`, `tokens.css`, `components.css`, HTML shells for `index.html`, `dashboard.html`, `knowledge.html`, and JS module shells.
   - Build `static/css/app.css` as a generated output; do not hand-edit it.
   - No full UI implementation or API-connected interactions in T01.
5. **T01.5 — Local infrastructure and configuration fixtures**
   - Add Docker Compose for local PostgreSQL with both TimescaleDB and pgvector available in the same database.
   - Pin the image tag/digest only after verifying that it supports the exact PostgreSQL major version and both extensions concurrently. Record the verification in `docs/database/local-extension-compatibility.md`.
   - Add health checks, named local volumes and reset-safe local-only commands. Do not configure production credentials or a managed database in T01.
   - Copy the approved files to these canonical destinations:
     - `contracts/site-installation/v1/schema.json` ← `site_installation_configuration.schema.json`;
     - `config/site-installation.template.yaml` ← `T00_installation_profile_template_v1.0.yaml`;
     - `config/presets/abuja-synthetic-demo.yaml` ← `T00_abuja_synthetic_site_profile_v1.1.yaml`;
     - `data/synthetic_profiles/abuja_commercial_v1.json` ← `T00_abuja_synthetic_profiles_v1.0.json`;
     - `docs/decisions/T00_abuja_synthetic_profile_decision_record_v1.1.md` ← the decision record;
     - `docs/validation/T00_abuja_profile_validation_v1.1.md` ← the artefact validation report.
   - Add a deterministic offline validation command/script for the installed schema, blank template, Abuja YAML fixture and profile-library JSON. T01 must not make database activation/readiness claims; runtime validation belongs to later Go tasks.
6. **T01.6 — Root automation**
   - Implement the stable Makefile commands listed in Section 24.8: bootstrap, dev-up/down/reset, db-check, db-status, db-migrate placeholder (must fail clearly until Goose migrations exist), generate, format, lint, test-unit, test-integration, test-e2e, contracts-check, build and check.
   - A command may report `NOT IMPLEMENTED UNTIL T03/T02` where that dependency is genuinely future, but it must not falsely report success.
7. **T01.7 — Continuous integration**
   - Add CI jobs for Go formatting/vet/tests/build, Python formatting/lint/type-check/tests, frontend dependency install/CSS build/lint/tests, offline schema/profile validation and secret scanning.
   - Database extension integration may run in a service container if the pinned compatible image is validated; otherwise mark it explicitly as a separate local preflight and document the reason.

### T01 explicit exclusions

Do not implement T02 contracts/code generation, T03 Goose migrations/sqlc queries/provider selection, T04 domain validation or hashing, T05 site-management APIs, T06 synthetic profile generator, T07 digital-twin runtime, T08 baseline controller, T09 forecasting, T10/T11 optimisation, T12–T17 operational services/RAG/Copilot, or T18–T24 finished UI, E2E, hardening and release. Do not start a later task opportunistically.

### T01 acceptance gate

T01 is complete only when all conditions pass:

- A clean checkout can follow `README.md` and `docs/handover/first-afternoon-guide.md` without undocumented steps.
- Go, Python and Node toolchains are pinned/documented and their skeletons format, lint, test and build successfully.
- The frontend Tailwind CLI produces the external compiled stylesheet reproducibly.
- The local database starts with both `timescaledb` and `vector` extensions present in the same database; `make db-check` verifies this by querying `pg_extension`.
- The approved Abuja YAML validates against the canonical JSON Schema and cross-field checks; the profile library parses and references resolve.
- The blank installation template contains no Abuja/Lagos/demo-specific site, asset, tariff or load values.
- The Abuja fixture is stored as data under `config/presets/` and `data/synthetic_profiles/`; no Abuja equipment/tariff/load/outage values are copied into source-code constants.
- CI passes all configured T01 jobs. Any unavailable provider or service-dependent check is reported as blocked, not passed.
- No T02–T24 business functionality has been implemented and no T01 file contains a false claim that it has.
- `docs/status/implementation-status.md` records T01 sub-task evidence, commands and actual results.

### T01 stop conditions

Stop and report a blocker if the chosen local database image cannot provide both extensions in one database, if the installation schema/profile fixture mismatch is discovered, if code-generation/tool versions conflict, if secrets are required for the skeleton, or if the plan requires an undocumented architecture change. Do not change the Abuja assumptions or dynamic configuration model to work around a tooling issue.

## 24.7 Required repository files and final expected layout

Codex must converge on this structure. It may create subpackages where complexity warrants it, but must preserve the responsibility boundaries described above.

```text
SabiGrid EMS/
├── AGENTS.md
├── README.md
├── CONTRIBUTING.md
├── projectplan.md
├── Makefile
├── go.mod
├── go.sum
├── pyproject.toml                    # optional root workspace only if justified
├── package.json
├── .env.example
├── .editorconfig
├── .gitignore
├── cmd/
│   └── api/main.go
├── internal/
│   ├── api/                          # Chi handlers, middleware, generated adapter
│   ├── auth/                         # session/OIDC adapter and RBAC
│   ├── users/
│   ├── sites/                        # site identity and access
│   ├── assets/                       # assets, load groups, versioned config
│   ├── simulation/                   # Go-owned clock/state/step orchestration
│   ├── telemetry/                    # measurement and snapshot repositories
│   ├── forecasting/                  # Go orchestration/client only
│   ├── dispatch/                     # solver orchestration and dispatch plans
│   ├── control/                      # Go safety supervisor/fallback
│   ├── approvals/                    # approval state machine/execution
│   ├── knowledge/                    # Go RAG governance and document records
│   ├── events/                       # transactional outbox and SSE replay
│   ├── audit/
│   ├── storage/                      # pgxpool, transactions, sqlc integration
│   └── config/
├── services/
│   └── python-compute/
│       ├── pyproject.toml
│       ├── app/
│       │   ├── api/                  # internal-only compute endpoints
│       │   ├── common/               # settings, logging, tracing, contract loading
│       │   ├── forecasting/
│       │   ├── optimization/         # stateless SciPy MILP/MPC only
│       │   ├── rag/
│       │   ├── embeddings/
│       │   ├── retrieval/
│       │   ├── copilot/
│       │   └── providers/
│       └── tests/
├── api/
│   └── openapi.yaml                # authoritative public OpenAPI 3.1 contract
├── config/
│   ├── site-installation.template.yaml
│   └── presets/
│       └── abuja-synthetic-demo.yaml
├── contracts/
│   ├── site-installation/v1/
│   │   └── schema.json
│   ├── python-compute/v1/
│   └── events/v1/
├── db/
│   ├── migrations/                   # Goose is sole migration authority
│   ├── query/                        # sqlc source queries only
│   └── sqlc.yaml
├── static/
│   ├── index.html
│   ├── dashboard.html
│   ├── knowledge.html
│   ├── css/                          # input/tokens/components/generated app.css
│   ├── js/                           # app/api/dashboard/charts/copilot/knowledge
│   └── assets/
├── data/
│   ├── synthetic_profiles/
│   └── local_uploads/                # local development only; never production ephemeral disk
├── tests/
│   ├── contract/
│   ├── integration/
│   ├── e2e/
│   ├── security/
│   └── performance/
├── docs/
│   ├── architecture/
│   ├── adr/
│   ├── api/
│   ├── database/
│   ├── modules/
│   ├── runbooks/
│   ├── handover/
│   └── limitations/
├── scripts/
└── .github/workflows/
```

Generated folders/files must be clearly marked and regenerated with documented commands. Do not commit user secrets, private equipment manuals or confidential source files into the public repository.

## 24.8 Standard developer commands and quality gates

Codex must provide these stable commands in `Makefile` and document them in the root README. The underlying command may evolve, but the public project command must remain consistent.

| Command | Required behaviour |
|---|---|
| `make bootstrap` | Verify tool versions, install pinned Go/Python/Node dependencies and generate local env template if absent; never overwrite a user's `.env`. |
| `make dev-up` | Start local PostgreSQL with required extensions and selected local support services. |
| `make db-check` | Check connectivity, PostgreSQL version and both required extensions. |
| `make db-migrate` | Apply Goose migrations to local/test DB. |
| `make db-status` | Report migration version/status. |
| `make generate` | Generate oapi-codegen and sqlc artifacts; fail if generated diff is dirty. |
| `make format` | Run gofmt, Ruff format and frontend formatter. |
| `make lint` | Run go vet/linter, Ruff, Python type checks and frontend lint. |
| `make test-unit` | Run Go and Python unit tests plus frontend unit tests where present. |
| `make test-integration` | Run DB, extension, contract and service integration tests. |
| `make test-e2e` | Run browser-level critical workflows. |
| `make contracts-check` | Validate OpenAPI/JSON Schema and cross-language fixtures. |
| `make build` | Build Go binary, Python package/container and compiled frontend CSS. |
| `make check` | Run format-check, lint, generation check, all required tests and build. |
| `make dev-down` | Stop local services without deleting volumes. |
| `make dev-reset` | Destructive local-only reset with explicit confirmation; never points at hosted/prod DB. |

CI must execute the non-destructive equivalents of format check, lint, contracts check, generation check, unit tests, integration tests where provisioned, and builds. A task cannot be marked complete because only `go test` or only one language's tests pass.

## 24.9 Required Codex task prompt and report format

Every agent prompt must contain the following fields. A prompt lacking a task ID, boundaries, tests or acceptance gate is invalid.

```text
PROJECT: SabiGrid EMS
SOURCE OF TRUTH: projectplan.md (current committed version)
AGENT RULES: AGENTS.md
TASK ID: [exact READY T01–T24 task and sub-task; T00-A/T00-B are closed and must not be rerun as implementation tasks]
TASK STATUS: [BLOCKED / READY / IN_PROGRESS]
OBJECTIVE: [one bounded outcome]
PRECONDITIONS: [owner approvals, prior task IDs, schema/contract versions]
IN SCOPE: [exact modules and files]
OUT OF SCOPE: [specific files/features not to modify]
ARCHITECTURE BOUNDARIES:
- Go is the only public application backend and owns application state/workflows.
- Python services are private and stateless at the application boundary; they cannot authorise, approve, persist dispatch or execute operations.
- PostgreSQL is the data platform; TimescaleDB and pgvector are extensions in the approved same managed deployment.
- Goose is the only migration authority; sqlc source SQL is reviewed and generated code is not hand-edited.
- Site-specific engineering values are dynamic, versioned, sourced and never invented.
- Frontend uses semantic HTML, Tailwind CLI, external CSS and modular JavaScript.
CODE COMMENT/DOCUMENTATION REQUIREMENT:
- Follow Section 24.2 for language-specific docs/comments.
- Add/update module documentation and tests in the same task.
- Explain why, units, provenance, invariants, failure behaviour and safety boundaries where non-obvious.
TESTS/COMMANDS: [exact commands and expected results]
ACCEPTANCE GATE: [observable conditions]
DELIVERABLES: [code, tests, docs, migration/contracts if applicable]
STOP CONDITIONS: [missing value, contradiction, failed provider check, test failure, unexpected diff]

Execution instructions:
1. Inspect repository, task status and Git diff.
2. Read relevant project-plan sections and source contracts.
3. Implement only this task/sub-task.
4. Add tests and professional comments/docstrings/documentation.
5. Run required commands; do not report a command as passed unless executed.
6. Inspect the final diff for out-of-scope changes, secrets and generated-file edits.
7. Update implementation status and any ADR/decision register changes.
8. Stop. Do not start the next task.
```

Every Codex completion report must use this format:

```text
TASK ID / SUB-TASK:
STATUS: COMPLETE | BLOCKED | PARTIAL
SUMMARY:
FILES CREATED:
FILES MODIFIED:
CONTRACTS / MIGRATIONS CHANGED:
COMMENTS / DOCS ADDED OR UPDATED:
TESTS AND COMMANDS RUN:
RESULTS (include counts and failures):
MANUAL VERIFICATION:
OPEN RISKS / OWNER DECISIONS:
DEVIATIONS FROM PROJECT PLAN:
NEXT TASK THAT IS UNBLOCKED:
```

## 24.10 Task status control

Maintain `docs/status/implementation-status.md` with one row per T00–T24 task/sub-task. Allowed statuses: `NOT_STARTED`, `BLOCKED`, `READY`, `IN_PROGRESS`, `IN_REVIEW`, `COMPLETE`, `DEFERRED`. Every completed task records commit hash, date, tests, artifacts and reviewer/owner acknowledgement where required. The agent must not mark an owner-gated task `COMPLETE` without the owner's recorded approval.

## 24.11 Final implementation order (authoritative)

T00-A and T00-B are closed for the initial synthetic Abuja simulation baseline. The implementation order begins at T01:

1. **T01 — Repository/toolchain/CI and engineer-handover baseline.**
2. **T02 — Public/private contracts and generated-code pipeline.**
3. **T03 — Provider compatibility, database migrations, extensions, query generation and backup preflight.**
4. **T04 — Domain types, canonical units, provenance, configuration validation and snapshot hashing.**
5. **T05 — Go server, site-configuration authority, API middleware and RBAC enforcement.**
6. **T06 — Deterministic synthetic input/profile generation using active site configuration.**
7. **T07 — Go-owned digital-twin simulation and state persistence.**
8. **T08 — Rule-based baseline and reproducible benchmark harness.**
9. **T09 — Private Python forecasting and chronological model evaluation.**
10. **T10 — MILP/MPC mathematical formulation and owner-review of any new objective coefficients not covered by the approved simulation baseline.**
11. **T11 — Private Python/SciPy numerical solver.**
12. **T12 — Go orchestration, identity/session integration and repositories.**
13. **T13 — Independent Go safety supervisor and deterministic fallback.**
14. **T14 — Approval state machine, atomic outbox and SSE replay.**
15. **T15 — RAG document ingestion and Go-owned governance.**
16. **T16 — Hybrid retrieval, evidence ranking and evaluation.**
17. **T17 — Read-only Operations Copilot integration.**
18. **T18 — Frontend design system and shared shell.**
19. **T19 — Sites & Installations configuration UI.**
20. **T20 — Landing page and Operations Dashboard.**
21. **T21 — Knowledge Centre UI.**
22. **T22 — End-to-end workflows and accessibility.**
23. **T23 — Security, resilience, performance and backup/restore hardening.**
24. **T24 — Release candidate, deployment verification and engineer handover.**

No task may be skipped, silently reordered or marked complete based on a generated code dump. T01 must incorporate the approved Abuja profile and synthetic profile library as data fixtures, not source-code constants. T04/T05 must preserve arbitrary per-installation configuration. T06/T07 must prove that changing a site's configuration changes simulation behaviour without cross-site value leakage. Provider/authentication/embedding decisions are resolved in their scheduled implementation gates. Limited parallel development is allowed only where Section 23.8 explicitly permits it and only after shared contracts/schema are stable.

## 24.12 Explicit code-comment quality gate

Before a task is accepted, a reviewer or agent must verify:

- Public package/API/module responsibilities are documented.
- Exported Go identifiers have appropriate Go doc comments.
- Public Python functions/classes have consistent docstrings and type hints.
- Units, numeric basis, time basis and provenance are stated for engineering data crossing boundaries.
- Solver variables/objective/constraints have a linked mathematical explanation.
- Non-obvious locks, transaction boundaries, idempotency and event sequencing have rationale comments.
- SQL schema fields with non-obvious meaning have `COMMENT ON` metadata.
- Frontend shared utilities have JSDoc and semantic HTML/accessibility labels.
- Generated files are not manually commented/edited; generator source is documented instead.
- There are no stale, false, misleading, TODO-only or copy-of-code comments.
- A new engineer can follow the module README/runbook and reproduce the relevant tests.

**Comment coverage is not measured by comment quantity.** The standard is that a maintainer can understand why the code exists, what invariants it protects, what data it expects and how to verify it. Clear code and good tests remain the primary documentation of simple behaviour.

## 24.13 Status after this revision

`PROJECT_PLAN_VERSION = 2.4-draft`  
`T00_A_STATUS = APPROVED_AND_CLOSED`  
`T00_B_STATUS = APPROVED_FOR_SIMULATION_ONLY`  
`INITIAL_DEMO_SITE = ABJ-COMM-SIM-001`
`INITIAL_DEMO_PROFILE_REVISION = 1.1`
`T01_CODEX_HANDOFF = docs/handover/T01_codex_handoff.md`\
`NEXT_CODEX_TASK = T01`  
`CODEX_TASK_ORDER = T01 → T02 → T03 → T04 → T05 → T06 → T07 → T08 → T09 → T10 → T11 → T12 → T13 → T14 → T15 → T16 → T17 → T18 → T19 → T20 → T21 → T22 → T23 → T24`  
`CODEBASE_COMMENT_STANDARD = MANDATORY`  
`NEW_ENGINEER_HANDOVER_DOCS = REQUIRED`  
`APPLICATION_IMPLEMENTATION_STATUS = NOT_STARTED_UNLESS_VERIFIED_IN_REPOSITORY`  
`ABUJA_PROFILE_STATUS = APPROVED_FOR_SIMULATION_ONLY; GO_RUNTIME_VALIDATION_REQUIRED`  
`RUNTIME_SITE_READINESS = COMPUTED_BY_GO`  
`RUNTIME_SITE_ACTIVATION = EXPLICIT_GO_WORKFLOW_ONLY`

This revision finalises the owner-approved Abuja synthetic profile fixture as v1.1 without changing its engineering inputs, removes the unresolved weather-profile reference, reconciles decision-record load averages, verifies the blank template and profile against JSON Schema, passes 23 cross-field checks, standardises the canonical schema path and supplies a bounded T01 implementation handoff. It does not claim that application code, database migrations, Go runtime validation, simulation execution or deployment have been performed. The next action is implementation task T01.
