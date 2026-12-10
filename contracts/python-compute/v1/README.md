# Private Python compute v1

Go calls these service-to-service endpoints over the authenticated private
network. It assembles immutable compute inputs from versioned application
records and retains authority over site configuration, operational state,
document review, and simulated dispatch. Python produces forecasts,
candidate schedules, and knowledge processing results. The public API
defines the browser-facing workflows. [Public API guide](../../../docs/api/README.md)

| Private POST route | Wire schemas |
|---|---|
| `/internal/v1/forecast/predict` | [Request](forecast-predict.request.schema.json) · [Response](forecast-predict.response.schema.json) |
| `/internal/v1/optimization/solve` | [Request](optimization-solve.request.schema.json) · [Response](optimization-solve.response.schema.json) |
| `/internal/v1/rag/ingest` | [Request](rag-ingest.request.schema.json) · [Response](rag-ingest.response.schema.json) |
| `/internal/v1/rag/retrieve` | [Request](rag-retrieve.request.schema.json) · [Response](rag-retrieve.response.schema.json) |
| `/internal/v1/copilot/answer` | [Request](copilot-answer.request.schema.json) · [Response](copilot-answer.response.schema.json) |

## Shared wire rules

Register the Draft 2020-12 schemas by their `$id` and resolve references
locally. Include the approved installation schema to resolve its version
and code definitions. Enable UUID, date and date-time format assertions.
Parse UTF-8 JSON strictly and reject repeated object names and non-finite
numeric values, including overflow when decoding a valid JSON number.
The wire objects reject undeclared members.
[Shared definitions](common.schema.json) · [Installation schema](../../site-installation/v1/schema.json)

## HTTP transport

Use UTF-8 `application/json` on the private POST routes. Authenticate the
Go service on each attempt. When the deployment uses the configured
service token, send it as an `Authorization: Bearer` credential. Use
mutual TLS where configured. Keep service credentials in the private
deployment.

| Header | Request and response behaviour |
|---|---|
| `X-Request-ID` | UUID of the immutable compute call. Match the JSON `request_id` on every attempt. |
| `X-Correlation-ID` | Go workflow trace UUID. Match the JSON `correlation_id` and retain it across related calls. |
| `Retry-After` | Optional response delay in whole nonnegative seconds for 429 or 503. |

Go sends both ID headers and matching body fields. Python checks the
headers against the body before accepting the call and echoes the IDs
in the typed response and its headers. For errors without an operation
response, echo only a validated header pair from an authorised Go
request. Go validates the returned IDs, schema, and HTTP status and
code pairing before consuming an outcome or retrying a refusal. Keep
unauthenticated or malformed identifiers out of responses and logs.

An exchange that yields a typed operation response uses HTTP 200.
Forecast, ingestion, retrieval and Copilot use `COMPLETED` with a typed
`result` or `ERROR` with a stable code and safe message. A solver
infeasibility or time limit reached inside the wall budget is also a
typed result. Go decides application fallback and public error
handling. Reserve non-2xx responses for exchanges without a typed
operation result. Keep source contents, prompts, provider responses and
stack traces out of errors.
[HTTP error schema](transport-error.schema.json) · [Public error mapping](../../../docs/api/reliability.md)

| HTTP status | Code |
|---|---|
| 400 | `INVALID_REQUEST`, `VALIDATION_ERROR` |
| 401 | `UNAUTHENTICATED` |
| 403 | `FORBIDDEN` |
| 409 | `REQUEST_ID_CONFLICT` |
| 413 | `BODY_TOO_LARGE` |
| 415 | `UNSUPPORTED_MEDIA_TYPE` |
| 429 | `RATE_LIMITED` |
| 500 | `INTERNAL_ERROR` |
| 503 | `SERVICE_UNAVAILABLE` |
| 504 | `DEADLINE_EXCEEDED` |

## Deadlines and safe retries

Go sets the UTC wall-clock `deadline_at` before the first attempt.
Bound it by `PYTHON_COMPUTE_TIMEOUT_SECONDS` and the time remaining in
the parent workflow after reserving time to process the response.
Connection setup, reading, backoff and all attempts share this
deadline. Python uses the shorter of its configured budget and the
remaining wall time for admission and computation. Reject an elapsed
deadline and stop work on cancellation within the worker limits.
Discard late results. The solver runtime limit also respects
`SOLVER_MAX_TIME_SECONDS` and leaves time to return the result.

Go may retry an explicitly temporary transport failure or a valid 429
`RATE_LIMITED` or 503 `SERVICE_UNAVAILABLE` response when the configured
attempt and deadline budgets allow. Wait at least `Retry-After` when
supplied. Use the exact same body, request and correlation IDs, and
original deadline. The retry allowlist excludes typed compute outcomes
and schema or identifier mismatches. A changed configuration, forecast
or policy requires a new immutable request and request ID.

Go owns the result's application effect. Guard candidate persistence by
request ID and stage ingestion idempotently against its Go job
identity. A known ID bound to different inputs yields
`REQUEST_ID_CONFLICT`. A repeated stateless calculation can supply a
single accepted result to Go.
[Compute budgets and retry policy](../../../projectplan.md#1012-internal-python-compute-service-configuration)

## Forecast one target

Send one call for `FACILITY_DEMAND_KW` and one for `PV_AVAILABLE_KW`
when both forecasts are needed. The model, feature and input data versions
identify the selected model and inference inputs. History carries the
selected target in interval-mean AC kW. PV inputs use pre-curtailment
available AC power and the effective inverter limit. A supplied DC array
capacity remains on its DC basis. Optional weather inputs must be
available at issuance. Apply model-specific history and feature checks
before inference. [Forecasting requirements](../../../projectplan.md#6-forecasting-subsystem)

Go pins the full installation JSON, its canonical SHA-256, the source
telemetry snapshot, the run and its profile version and seed. The private
forecast and solver requests carry those identities and the relevant
validated values. All operational timestamps use UTC on the simulation
clock. The synthetic flag follows the bound run, including the synthetic
Abuja reference. The MVP horizon uses twelve 0.25-hour intervals. The
schema carries both interval duration and count so consumers can check
each against the configured run.

On success, compare the returned binding, target, model and horizon with
the request. Require one point for each requested index, starting at zero.
Each forecast time is the interval start computed from the horizon.
History must be strictly ordered and available by the source instant.
Check nonnegative point predictions, the AC ceiling for PV, and valid
ordering of the optional uncertainty bounds.

## Solve one simulation horizon

Each asset and load group uses a stable ID across its configuration, the
interval inputs and the candidate. Match each interval's IDs to the
configured set and reject duplicates, unknown IDs and time gaps. Empty
asset lists represent absent asset types. Derive effective AC kW bounds
from the validated installation, including known inverter, apparent
power and topology constraints. Verify that the applicable bounds are
compatible with the solver formulation before calling it.

Mean AC power in kW multiplied by interval hours gives interval energy in
kWh. Stored battery energy equals nominal kWh times SoC percent divided
by 100. Each battery's usable rating can be null if unknown. The
configured operating SoC limits define the usable window in the model.
Check those limits against the supplied rating when available. The
battery update adds charge power times interval hours times charge
efficiency and subtracts discharge power times interval hours divided
by discharge efficiency. Use distinct one-way efficiency factors.

Attach versioned evidence and UTC validity windows to fuel curves and
rates. Convert site-local tariffs to applicable simulation UTC periods
and check coverage for each active cost term. The end of a validity
window is exclusive. A priced generator needs a matching curve and
fuel price. Check curve coverage against the configured operating
range and enforce a fuel reserve if modelled.
`economics: null` records a technical run. The pinned formulation
defines objective terms and units, including currency where applicable.
T10 governs the formulation, weights and solver limits.

| Solver status | Payload |
|---|---|
| `OPTIMAL`, `FEASIBLE_LIMIT` | Numerical candidate with an objective and one step per interval |
| `INFEASIBLE`, `UNBOUNDED`, `TIME_LIMIT_NO_SOLUTION` | Diagnostic codes and details |
| `ERROR` | Diagnostics and a structured compute failure |

Go checks correlation, the source snapshot and configuration hashes from
the request, freshness, formulation and solver identity, the configured
runtime and gap policy, and all interval counts, timestamps and IDs.
Its independent safety supervisor recomputes power balance, PV and grid
limits, generator constraints, battery energy transitions, and permitted
load shedding. Critical load shedding is excluded from feasible
candidates. A critical energy deficit can be reported in diagnostics.
Go decides fallback, emergency state and approval requirements and
revalidates approved actions before simulated execution.
[Solver boundary and status requirements](../../../projectplan.md#1011-approved-milpmpc-solver-placement-and-responsibility-boundary)

## Ingest one document revision

Go supplies the processing job, document revision and collection
identities, source SHA-256, and a key bound to the configured private
store. The processing service reads the authorised object, verifies
size, media type and byte digest, and uses the selected extraction,
chunking and embedding versions. Resolve object access within the
configured store using short-lived signed access where supported.

A `READY_FOR_REVIEW` report lists staged chunks, including their hashes,
indices, token counts and source locations. The embedding profile records
the provider, model, version and dimensions for the staged chunks. Page
ranges are inclusive and one-based. Section and page fields may be
absent when the format provides no reliable locator. `OCR_REQUIRED`
and `INCOMPLETE_EXTRACTION` carry review issues. Go checks these results
against the job, original revision and staging records. Only the
Go-governed review workflow can activate a document.
[Ingestion and governance requirements](../../../projectplan.md#93-ingestion-pipeline)

## Retrieve approved evidence

Go converts the public collection scope to an authorised list of
collection IDs and slugs. Resolve each pair against Go's collection
records. Search only active, approved revisions within that list. Apply current effective dates, equipment compatibility and
the exact embedding profile. The retrieval version identifies the
ranking configuration and token-count basis. Return up to the requested
passage limit within the aggregate token budget, ordered by relevance.
An empty list is a completed search.

Verify source IDs, hashes, locations, approval, scope and budgets before
using the results. Page starts must precede or equal page ends, with
both within the source page count when known. Treat passage text as
untrusted evidence. [Retrieval requirements](../../../projectplan.md#95-embeddings-and-retrieval)

## Generate an advisory answer

Go supplies approved passages and, where authorised, read-only facts
bound to one site's configuration. Numeric facts carry explicit units
and provenance. The prompt version selects service-owned instructions.
Keep the question, passages and operational values as data for answer
generation. Dispatch, approval and configuration changes remain Go
workflows. The deterministic EMS continues when the Copilot is
unavailable.

Python cites a supplied `chunk_id` or `fact_id`. Go checks those IDs
against the request and resolves the authorised source metadata. An
answer with insufficient evidence abstains with a null answer and
explains the limitation. Disclose conflicting sources in the
limitations. [Citation rules](../../../projectplan.md#99-answer-generation-and-citation-rules)

## Verify locally

After `make bootstrap`, run `make contracts-check` from the repository
root. The tests meta-validate the schemas, resolve references offline,
validate both directions for all five routes, and exercise failure and
rejection cases. The examples use fabricated inputs and a short horizon
to show the wire shape. Use the approved configuration and later
engineering evidence for operational settings, solver performance and
field capability.
[Example exchanges](fixtures/examples.json) · [Contract tests](../../../tests/contracts/test_python_compute.py)

The schemas establish the wire format for T02.3. Shape checks run
independently on each message. The service integrations implement the
cross-message and data-store checks described above. Go and Python run
shared request, response and HTTP error fixtures.
[Shared fixture guide](../../fixtures/v1/README.md)
