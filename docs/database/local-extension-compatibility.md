# Local PostgreSQL Extension Verification

T01 uses the digest-pinned Timescale PostgreSQL image declared in `compose.yaml`.
It publishes PostgreSQL on `127.0.0.1:5434`. On an empty data volume, the
initialisation SQL creates the local application role and enables `timescaledb`
and `vector` in the `gridmind` database. Supply the two local passwords described
in `.env.example`.

From the repository root, run:

    make dev-up db-check

On the development machine where Docker requires interactive sudo, run:

    make GRIDMIND_DOCKER='sudo docker' dev-up db-check

`db-check` runs [check-extensions.sql](../../infra/postgres/check-extensions.sql)
through `psql` inside the running container. It prints the PostgreSQL version
and both extension names and versions from the same database. The command
fails if the connection fails or either extension is absent.

## Evidence

| Check | Result |
|---|---|
| Image pin | `timescale/timescaledb-ha@sha256:f09d991a2f87d1a2d8e91aaa552e53a850bd41bca601cdf14a79e14a246b9bdd` |
| Public image manifest | Digest verified against Docker Hub. The Linux amd64 manifest is `sha256:e3f5d96b43e959a36ba3c340c8382a2aa47678eb8267701a429a38c794cf484c`. |
| Compose configuration | `docker compose --env-file /dev/null --file compose.yaml config --quiet` passed with temporary local settings. |
| Container startup on 2026-12-10 | The maintainer ran `make GRIDMIND_DOCKER='sudo docker' dev-up db-check`. Docker reported `gridmind-postgres` healthy. |
| Local SQL verification on 2026-12-10 | Ran `infra/postgres/check-extensions.sql` over `127.0.0.1:5434` as `gridmind_go_app` in a read-only transaction. Both result sets and the extension assertion passed. |
| Database and PostgreSQL version | `gridmind`, PostgreSQL 17.12 (Ubuntu 17.12-1.pgdg22.04+1) |
| TimescaleDB extension | `timescaledb` 2.32.2 |
| pgvector extension | `vector` 0.8.7 |
| Hosted CI on 2026-12-10 | `make db-check` passed against a fresh container and volume. [PostgreSQL CI job](https://github.com/kasi4ril/GridMind-Sabinus/actions/runs/48512263227/job/149033231927) |

T03.2 uses this pin as the temporary development baseline. Compare it
against the exact managed service versions once T03.1 has live evidence.
[Deferred managed checks](../decisions/T03-local-database-deferral.md)
