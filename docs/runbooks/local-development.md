# Local development

## Bootstrap the workspace

Install Go, CPython and Node.js at the versions in `go.mod`, `.python-version`
and `.node-version`, along with GNU Make and npm. Database checks use Docker
Engine with Compose v2. [Toolchain versions](../architecture/toolchain.md)

Clone the repository if you need a checkout, then select the branch for your task.

```sh
git clone https://github.com/kasi4ril/GridMind-Sabinus.git "SabiGrid EMS"
cd "SabiGrid EMS"
```

From the repository root, install the locked dependencies and verify the
toolchains.

```sh
make bootstrap
make check-offline
```

Bootstrap uses package registries or populated caches. It creates `.env` from
`.env.example` when the local file is absent and preserves an existing file.
Keep credentials in the ignored local file. The offline checks run without an AI
provider or database credentials.

## Run the Go API

Start the API from the repository root. The default address is `127.0.0.1:8080`.

```sh
go run ./cmd/api
```

Check the two endpoints in another terminal. If the default port is occupied,
start the API with `HTTP_ADDR=127.0.0.1:8081 go run ./cmd/api` and use port `8081`
in both requests.

```sh
curl -i http://127.0.0.1:8080/healthz
curl -i http://127.0.0.1:8080/readyz
```

Read the process logs in the terminal and stop the API with Ctrl+C.

## Run the private compute service and frontend build

Start the Python service on loopback after bootstrapping.

```sh
cd services/python-compute
./.venv/bin/python -m uvicorn app.main:app --host 127.0.0.1 --port 8001
```

Check `/healthz` and `/readyz` on port `8001`. Read the logs in the terminal and
stop the process with Ctrl+C.

From the repository root, run `npm run css:watch` while editing or
`npm run css:build` to generate the minified stylesheet. `npm test` builds and
checks the shared frontend assets. [Frontend tooling](../architecture/toolchain.md#frontend)

## Start and check PostgreSQL

Set the local database passwords in `.env` before starting Compose. Verify
TimescaleDB and pgvector in the same database and check the canonical profile
fixtures.

```sh
make dev-up db-check
make validate-configs
```

On a machine where Docker requires interactive sudo, run
`make GRIDMIND_DOCKER='sudo docker' dev-up db-check`. Inspect the database logs
using the same Docker access.

```sh
docker compose --project-name gridmind-sabinus --file compose.yaml logs postgres
make dev-down
```

`make dev-down` stops the service and preserves its volume. Review the migration
connection and test database setup before applying migrations. [Migration runbook](database-migrations.md)

## Verify a development change

Run `make check-offline` for formatting, lint, generation freshness, contract
validation, tests and builds. Use `make db-check` with a running local database
to verify extension compatibility. The command reference lists focused checks
for individual changes. [Command reference](../../README.md#7-development-requirements)
