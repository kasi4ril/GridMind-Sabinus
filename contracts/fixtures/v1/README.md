# Shared contract fixtures v1

The Go and Python contract suites read the same JSON cases and validate
each instance against the repository schema named in that case. The
suite covers the installation schema, public API requests and responses,
SSE data, and both directions of each private compute exchange.
[Case manifest](cases.json)

## Add a case

Each case in `cases.json` has a unique `name`, a repository-relative
`schema` path, and a boolean `valid` expectation. Append a JSON Pointer
fragment when selecting a schema inside OpenAPI. For an HTTP response
use the schema under its media type so the case also checks the
status-specific code constraints.

Select one base instance.

- Use `payload` for a named JSON value in the manifest's `payloads` object.
- Use `example` with the operation and direction to select an existing
  private compute example. [Private compute examples](../../python-compute/v1/fixtures/examples.json)

Optional `overrides` replace or add complete top-level members of an
object. For a rejection case, start from a valid example and change the
fields needed to exercise the intended constraint. Both suites load
local schema resources by file URI and declared `$id`, enable Draft
2020-12 format assertions, and report schema-loading errors separately
from instance validation.

## Run the checks

From the repository root after `make bootstrap`, run both suites with
`make contracts-check`. Use the focused commands to investigate a case.

```sh
go test -count=1 -v ./tests/contracts
services/python-compute/.venv/bin/python -m pytest -q tests/contracts/test_shared_contracts.py
```

The case name identifies each Go subtest and Python parameter. This suite
tests decoded JSON against its schema. T04.5 governs canonical Go
snapshot hashing. The operational integrations enforce authentication,
authorization, engineering safety and version binding between messages.
[SSE framing guide](../../../docs/api/sse.md) · [Installation serialisation fixtures](../../site-installation/v1/fixtures/canonical-json.json)
