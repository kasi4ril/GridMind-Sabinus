# API errors, deadlines and retries

## Public errors

Go returns application errors as `application/json` with
`success: false`. Use `error.code` for client decisions and display the safe
`error.message`. Validation can include `details` with the name or path
of a correctable field and its message. Keep provider responses, input
values, structured diagnostics and credentials in their protected
contexts. The existing process probes have their own minimal schemas.
[Public OpenAPI contract](../../api/openapi.yaml)

```json
{
  "success": false,
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "One or more fields failed validation",
    "details": [
      { "field": "site_id", "message": "A site ID is required." }
    ]
  }
}
```

Check the operation's response definitions for the cases it can return.

| HTTP status | Code | When Go uses it |
|---|---|---|
| 400 | `INVALID_REQUEST` | Malformed request |
| 400 | `VALIDATION_ERROR` | Invalid field or input |
| 400 | `INVALID_IDEMPOTENCY_KEY` | Missing, malformed or repeated required header |
| 401 | `UNAUTHENTICATED` | Missing or invalid application identity |
| 403 | `FORBIDDEN` | Caller lacks permission or access |
| 404 | `NOT_FOUND` | Resource is absent from the caller's authorised scope |
| 409 | `STATE_CONFLICT` | The current record or configuration prevents the action |
| 409 | `IDEMPOTENCY_CONFLICT` | A key already binds different inputs in the same scope |
| 409 | `IDEMPOTENCY_IN_PROGRESS` | An identical keyed operation is still running |
| 413 | `BODY_TOO_LARGE` | Request exceeds the configured size limit |
| 415 | `UNSUPPORTED_MEDIA_TYPE` | Unsupported request media type or upload signature |
| 429 | `RATE_LIMITED` | Request limit reached |
| 500 | `INTERNAL_ERROR` | Unexpected Go failure prevents an outcome |
| 502 | `INVALID_DEPENDENCY_RESPONSE` | A required dependency produced an invalid reply |
| 503 | `SERVICE_UNAVAILABLE` | Go or a required dependency is temporarily unavailable |
| 504 | `DEPENDENCY_TIMEOUT` | A required dependency exceeded its deadline and the workflow needs its result |

When Go can estimate the delay, an in-progress 409, 429 or 503 may
include `Retry-After` as a nonnegative whole number of seconds. Use the
delay within the caller's remaining retry budget for an eligible read
or keyed action. Valid business
outcomes use the operation's typed result. Examples include a
configuration validation report with blockers and a Copilot abstention.
Go applies the deterministic fallback for an unusable solver result
under the approved simulation policy.
[Solver failure rules](../../projectplan.md#1011-approved-milpmpc-solver-placement-and-responsibility-boundary)

## Relate requests to the workflow

`X-Request-ID` identifies one public HTTP attempt. Go assigns a safe
opaque value at ingress and returns it in application responses,
including errors and idempotent replays. Go links the ID in request logs
to a server-issued workflow UUID. That UUID is `trace_id` in audit and
outbox records and `correlation_id` on private calls. Each immutable
private call has its own `request_id`. The workflow trace can span
several private calls. On public replay the new request ID links back to
the recorded workflow. Keep tracing identifiers independent of
authentication credentials and idempotency keys.
[Private HTTP transport](../../contracts/python-compute/v1/README.md#http-transport) · [SSE guide](sse.md)

## Repeat a keyed operation

Send one `Idempotency-Key` header on operations that declare it. Use an
opaque case-sensitive token of 1 to 128 characters from letters, digits,
`.`, `_`, `~` and `-`. A generated UUID is suitable. Keep the same key
and inputs throughout a retry of the same action. Create a fresh key
when the operator intends a new action.

1. Authenticate the caller and enforce current permissions and resource
   scope before lookup or replay. Use the actor, OpenAPI operation ID,
   authorised site or collection, and key for lookup. Use application
   scope for operations without a site or collection, such as creating
   a site.
2. Bind the key to a SHA-256 fingerprint of the validated operation
   inputs. Include selected resource IDs, relevant version and query
   inputs, and the canonical typed body. For multipart uploads, hash the
   source bytes and validated metadata independently of MIME boundaries.
   When Go supplies an implicit version or run selection, resolve it on
   the first execution and preserve it with the operation.
3. Reserve one execution for that scope and fingerprint. A different
   fingerprint returns `IDEMPOTENCY_CONFLICT`. An identical request still
   running receives `IDEMPOTENCY_IN_PROGRESS`. A committed request
   returns the recorded HTTP status, body and applicable resource
   headers with a fresh `X-Request-ID`. For a queued job this includes
   the original job ID.
4. Commit the result with the state change and its audit and outbox
   events in one transaction. Keep the reservation while the original
   attempt could still commit. After a confirmed rollback, Go can
   release the reservation for a bounded retry of the same inputs.
   Resolve uncertain outcomes from durable state before repeating work.

Keep retry records through the supported retry window and across
process restarts. Approval lifecycle constraints protect a one-shot
decision or simulated execution independently of retry record
retention. After an ambiguous response, use the same key within the
supported retry window or reconcile the current state. Refresh the
target before repeating an unkeyed mutation or starting a new action
after a state conflict.
[Approval transaction requirements](../../projectplan.md#107-approval-concurrency-and-execution-transaction)

## Budget work and cancellation

Go applies configured header, body, request and database acquisition
limits. Propagate the request context to synchronous work. Give a
required dependency an earlier deadline than its parent so Go has time
to validate results, commit state or return a safe error. For
`/api/v1/stream`, use a stream-aware policy with disconnect cancellation
and bounded writes. After the SSE headers are committed, use the
defined frames and connection recovery behaviour. A disconnected
client or expired response write can leave the commit outcome
uncertain.

Run `make contracts-check` after bootstrap. T05.2 implements the HTTP
middleware. T12 integrates the private client and retry policy. T14
verifies durable idempotency for approval decisions and execution.
Deployment limits and retry windows are validated with the relevant
workloads before production use.
[Contract tests](../../tests/contracts/test_public_openapi.py) · [Implementation sequence](../../projectplan.md#245-strict-codebase-implementation-order-and-sub-task-gates)
