# Public API v1

The [OpenAPI document](../../api/openapi.yaml) defines the public HTTP
contract for GridMind-Sabinus. Go owns authorisation, installation
configuration, simulation state, dispatch validation, approvals and
knowledge workflow state. Private Python services supply bounded compute
through versioned internal schemas. This milestone defines wire behaviour
for the simulation MVP. [Private compute guide](../../contracts/python-compute/v1/README.md)

## How the document is organised

Read an operation under `paths` first. It records the caller permission,
arguments, success status and failure responses. Follow its
`components/responses` reference to the payload schema. Shared schemas
carry units, nullability and lifecycle invariants so those rules follow the
data wherever it appears.

The application routes use `/api/v1`. The four health probe routes carry
minimal JSON. `/healthz` and `/readyz` match the T01 process probes, and
`/health/live` and `/health/ready` specify the MVP deployment probes.
Operational route definitions become callable as their Go workflows land.

## Caller access and responses

- Go checks application identity and each code in `x-required-permissions`,
  and scopes resource access to the authorised site or collection. The
  identity provider and session transport are tracked by R-016. A standard
  OpenAPI security scheme can be declared once that transport is approved.
- `SYSTEM_ADMIN` owns site configuration and user administration.
  `ENGINEER_OPERATOR` has the approved monitoring and simulation
  permissions. Approval decisions additionally require `approval:decide`.
  Knowledge review explicitly requires `knowledge:approve`.
- Operational JSON responses follow the Go scaffold's `success` envelope
  with typed `data` or safe `error` details. Responses carry
  `X-Request-ID` for tracing. A 401 means the caller should authenticate,
  a 403 signals denied access, and a 409 signals a conflicting action or
  resource state.
- Repeat a keyed mutation with the same inputs and key to recover the
  recorded outcome. The reliability guide lists status codes, timeout
  rules and the retry workflow. [API reliability guide](reliability.md)

## Installation versions

An administrator creates an installation and drafts a configuration using
the version routes. Send `{}` to create a draft from the blank template.
An explicit source selects an approved preset or copies an
existing site version. The draft document references the
[installation JSON Schema](../../contracts/site-installation/v1/schema.json)
so configuration structure has a single source.

Go assigns draft identifiers, readiness and hashes. A caller can omit
these fields or send the blank template's neutral placeholders. The edit
routes accept draft content, and the validate, submit, approve and activate
routes own the review transitions. Running simulations stay pinned to the
immutable version and profile that produced them.
The fixture hashes and byte representation are specified in the
[site installation contract](../../contracts/site-installation/v1/README.md).

## State, dispatch and replay

1. Fetch `GET /api/v1/state` for the authorised `site_id`. Its simulation,
   telemetry and forecast fields may be null before results exist. Use the
   supplied time basis and provenance when displaying observations.
2. Open `GET /api/v1/stream` for the same site using the snapshot's
   `event_cursor` as `after`. On reconnect, `Last-Event-ID` takes
   precedence. On stream reset, close the connection and obtain a fresh
   state cursor. [SSE contract and replay guide](sse.md)
3. Read the dispatch and safety states before showing a candidate.
   Power uses kW, stored or unserved energy uses kWh, and battery state of
   charge uses percent. Use UTC timestamps on the wire and the installation
   time zone for display. Review a plan against its pinned configuration
   and source telemetry snapshot.
4. An approval response records the human decision. Go revalidates the
   approved action against fresh state before simulated execution, records
   the validation in the audit history and commits any execution outcome
   through the authorised workflow.

## Knowledge and Copilot

The knowledge API exposes approved sources in the two authorised
collections. Upload and reprocess return an ingestion job. Review access
controls exposure of in-progress and rejected documents. Search and
Copilot results carry document and version identifiers, page or section
information when available, and an evidence status. The Copilot may
abstain when support is insufficient.

## Validate a change

From the repository root, install the pinned development tools and run the
public contract checks.

```sh
make bootstrap
make contracts-check
```

The target verifies the approved installation fixtures and canonical JSON
hashes, validates OpenAPI 3.1 and exercises the route permissions, draft restrictions,
replay inputs and selected engineering and approval boundaries. Tests
resolve repository schema references locally. Go code generation is the
T02.6 deliverable, and shared Go and Python fixtures follow in T02.7.
