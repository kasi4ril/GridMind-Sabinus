# Site event streaming v1

`GET /api/v1/stream` delivers committed changes for one authorised
installation. Go serves UTF-8 `text/event-stream`. The OpenAPI
`SiteEventStream` response contains complete wire examples and links to
the schema for the JSON in each frame's `data` field.
[Public OpenAPI contract](../../api/openapi.yaml)

## Open or resume the stream

1. Fetch `GET /api/v1/state?site_id=<site_id>`. Go reads current state and
   the site's last committed sequence in the same repeatable-read snapshot.
   The snapshot's cursor is `<site_id>:<event_seq>`. A site with no events
   starts at sequence zero.
2. Open `GET /api/v1/stream` with that `site_id` and the cursor in `after`.
   The cursor position is exclusive. Go reads later rows in ascending
   sequence order. This includes events committed between the snapshot
   request and the stream connection.
3. On reconnect, a present `Last-Event-ID` header takes precedence over
   `after`. Go authorises the selected site first and validates the chosen
   cursor. Its UUID must match that site. Parse its decimal sequence
   exactly within the signed PostgreSQL BIGINT range from zero through
   9223372036854775807. Check the current replay floor and head.
4. Treat delivery as repeatable. Apply each authorised event idempotently
   per site using its `event_seq` or `event_id`. Permission filtering can
   leave sequence gaps in the browser's view. A site or identity change
   starts with its own state snapshot and a new stream.

Each durable frame includes the cursor in its SSE `id` field and the
envelope's `event_type` in its `event` field. A blank line terminates the
frame. Keep cursor strings intact. The outbox stores a BIGINT and the JSON
envelope carries its canonical decimal string. A browser can compare
sequences with `BigInt` to preserve values above its safe `Number` range.
If present, `aggregate_version` uses the same decimal string encoding.

## Read an event

`event_id` identifies the durable event. `aggregate_type` and
`aggregate_id` identify the affected resource. `simulation_run_id` links
to the run when known. `occurred_at` is the event's simulation or business
time. `recorded_at` is the database-recorded time. Both are UTC. Use
`event_seq` for replay order because the simulation clock can advance
independently. Go supplies a safe trace UUID and can include an opaque
idempotency record reference. Keep raw client idempotency keys in Go.

Read the compact `payload` using `event_type` and `schema_version`. This
contract defines payload version 1. Fetch full values, plans and decisions
through their authorised REST routes. Keep stream data to the declared
identifiers and status fields.

| Event | Aggregate | Payload summary | Required resource permission |
|---|---|---|---|
| `simulation.run.updated` | Simulation run | Current run status | `simulation:read` |
| `simulation.step.completed` | Simulation run | Step index and committed telemetry snapshot ID | `simulation:read` |
| `telemetry.snapshot.created` | Telemetry snapshot | Quality status and synthetic origin | `telemetry:read` |
| `forecast.run.completed` | Forecast run | Input snapshot ID | `telemetry:read`, `simulation:read` |
| `dispatch.plan.created`, `dispatch.plan.updated` | Dispatch plan | Plan and independent safety statuses | `dispatch:read` |
| `approval.pending`, `approval.updated` | Approval | Dispatch plan ID and persisted approval status | `approval:read` |
| `alarm.created` | Alarm | Stable alarm code and severity | `telemetry:read`, `simulation:read` |

The stream route requires `telemetry:read` and `simulation:read`. Apply the
event permission and current site scope to every replay batch. The
OpenAPI event variants declare each resource's permissions. Approval
revalidation is recorded in the audit history. Approval stream messages
reflect persisted lifecycle changes.
[Publication requirements](../../projectplan.md#106-event-streaming--durable-sse-replay)

## Recover from a reset

For an authorised stream request, Go sends one
`stream.reset_required` frame over HTTP 200 when the chosen cursor cannot
be resumed. `INVALID_CURSOR` covers missing, empty, malformed, overflowing,
wrong-site and ahead-of-head positions. A present invalid header also
requires a reset. `CURSOR_EXPIRED` covers a cursor below the retained
replay boundary for the selected site. Report the authorised site ID and
the reason code in the control frame. The regular API errors apply to
authentication or site access failures before streaming.

The reset frame omits the SSE `id` field. Go then closes the response. On
receiving it, close the browser's current stream to stop automatic
reconnect, clear pending updates for that connection and fetch a fresh
state snapshot. Open a new stream using the returned `event_cursor`.

The oldest cursor that can be replayed is the sequence just before the
first retained event when retention leaves a contiguous suffix. For
example, if retained events start at 42, cursor 41 can replay and 40
requires a reset. If the site's entire history has been pruned, the
current head is the replay floor. Compute the boundary from the site's
retention data before permission filtering and check it consistently with
each replay batch.

## Producer and delivery responsibilities

- Commit the state change, the per-site cursor increment and the outbox
  event in a single Go-owned PostgreSQL transaction. The locked cursor
  row orders commits for that site. A simulation reset continues the
  same site's sequence.
- Read bounded batches from the outbox and release the database connection
  between reads. Use polling for durable replay. Notifications may wake a
  waiter sooner. Flush periodic SSE comments to keep idle streams open.
- Keep the replay log and permanent audit history in their approved
  stores. Retention removes expired event prefixes and establishes a safe
  replay floor for each site.

## Check the contract

Run `make contracts-check` from the repository root after bootstrap. The
tests validate the OpenAPI document, cursor forms, event type and payload
pairs, and the actual SSE example frames. T03.8 supplies the outbox and
cursor tables. T14 implements and tests transactional publication,
authorisation, reconnect and replay with PostgreSQL. T18 and T20
integrate the browser client.
[Public contract tests](../../tests/contracts/test_public_openapi.py)
