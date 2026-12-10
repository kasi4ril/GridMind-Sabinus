# Toolchains and Dependencies

## Verified project environment

| Component | Version |
|---|---|
| Go | 1.26.8 |
| Chi HTTP router | 5.5.0 |
| oapi-codegen | 2.9.0 |
| oapi-codegen runtime | 1.10.0 |
| oapi-codegen nullable | 1.2.0 |
| golangci-lint | 2.15.0 |
| CPython | 3.14.4 |
| FastAPI | 0.165.2 |
| Uvicorn | 0.55.0 |
| Ruff | 0.17.6 |
| pytest | 9.1.1 |
| mypy | 2.1.0 |
| Node.js | 22.22.1 |
| Tailwind CSS and CLI | 4.3.5 |
| ESLint | 10.16.0 |
| Prettier | 3.10.2 |

## Tooling responsibilities

- `gofmt`: formats Go source code.
- `go vet`: checks Go code for suspicious constructs.
- `golangci-lint`: runs configured Go static-analysis checks.
- `go test`: executes automated Go tests.
- `go build`: verifies that application packages compile.

## Standard verification commands

Run from the repository root:

    gofmt -w ./cmd ./internal
    go test -count=1 ./cmd/... ./internal/...
    go vet ./cmd/... ./internal/...
    "$(go env GOPATH)/bin/golangci-lint" run ./cmd/... ./internal/...
    go build ./cmd/... ./internal/...

Scope these commands to the Go application directories. Some npm packages ship
Go source under `node_modules/`.

## Dependency management

- The Go module pins the API generator through its `tool` directive.
  Run `make generate` to rebuild the Go API transport from OpenAPI.
- Dependencies are declared in `go.mod`.
- Dependency checksums are recorded in `go.sum`.
- Review dependency versions before upgrading.
- Avoid unpinned dependencies.

## Private Python compute service

Use the interpreter in `.python-version`. The project metadata declares the
service and development requirements. Use `services/python-compute/constraints.txt`
when installing the service or building its wheel so transitive dependencies
match the verified environment. Update the constraints and rerun the Python
checks when changing a dependency.

From `services/python-compute`, using an activated development virtual environment:

    python -m pip install -c constraints.txt '.[dev]' setuptools
    python -m ruff format --check app tests
    python -m ruff check app tests
    python -m mypy app tests
    python -m pytest
    python -m pip wheel --no-deps --no-build-isolation --wheel-dir ../../build/python .

Start the process with `python -m uvicorn app.main:app --host 127.0.0.1 --port 8001`.
The `/healthz` and `/readyz` endpoints report process status. The Starlette test
client exercises both routes in process and requires local socket-pair support
for event-loop notifications.

## Frontend

Use the Node version in `.node-version` and install the locked dependencies
with `npm ci --ignore-scripts`. Use `npm run css:watch` during development and
`npm run css:build` to produce the minified `static/css/app.css` before serving
the page shells. Tailwind discovers utility classes only in the HTML and
JavaScript sources under `static/`.

Run `npm run format:check`, `npm run lint`, and `npm test` from the repository
root. The test command builds the stylesheet and checks that each page shell
references the shared assets and that the compiled CSS contains the design
tokens.
