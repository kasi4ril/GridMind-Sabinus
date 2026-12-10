"""Exercise pgvector through the restricted RAG login on a disposable database."""

import argparse
import os

import psycopg
from psycopg.errors import InsufficientPrivilege


def check_rag(database: str, service: str) -> None:
    """Check provider TLS, parameter binding and RAG schema isolation.

    Args:
        database: Exact name of the disposable database.
        service: Private libpq profile for the disposable Python login.

    Raises:
        RuntimeError: The target, nearest match or role permissions differ
            from the expected fixture.
    """
    with psycopg.connect(
        service=service, sslmode="verify-full", connect_timeout=10
    ) as conn:
        conn.execute("SET LOCAL statement_timeout TO '10s'")
        target = conn.execute(
            """
            SELECT current_database(), session_user, session_user = current_user,
                   EXISTS (
                       SELECT 1 FROM pg_stat_ssl WHERE pid = pg_backend_pid() AND ssl
                   )
            """
        ).fetchone()
        if target != (database, "gridmind_preflight_python", True, True):
            raise RuntimeError(
                "Expected the disposable database and Python test login over TLS"
            )

        # Resolve the vector operator and type from the provider's extension
        # schema while keeping fixture relations explicitly qualified.
        conn.execute(
            """
            SELECT set_config('search_path', format('pg_catalog, %I', n.nspname), true)
            FROM pg_extension AS e
            JOIN pg_namespace AS n ON n.oid = e.extnamespace
            WHERE e.extname = 'vector'
            """
        )
        nearest = conn.execute(
            """
            SELECT id
            FROM gridmind_preflight_rag.embeddings
            ORDER BY embedding <=> %s::vector
            LIMIT 1
            """,
            ("[1,0,0]",),
        ).fetchone()
        if nearest != (1,):
            raise RuntimeError("Unexpected nearest vector")

        # A savepoint rolls back each attempt, including an unexpected grant
        # that would otherwise allow the probe to write to the ops fixture.
        for statement in (
            "SELECT power_kw FROM gridmind_preflight_ops.samples",
            "INSERT INTO gridmind_preflight_ops.samples (power_kw) VALUES (3)",
        ):
            try:
                with conn.transaction():
                    conn.execute(statement)
                    raise RuntimeError(
                        "Python login can access the operational fixture"
                    )
            except InsufficientPrivilege:
                pass


def main() -> None:
    """Read the profile name and run the RAG compatibility check."""
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--database", required=True, help="exact name of the disposable database"
    )
    args = parser.parse_args()
    service = os.environ.get("PGSERVICE")
    if not service or not args.database:
        parser.error("Set PGSERVICE and specify the exact disposable database name")
    try:
        check_rag(args.database, service)
    except psycopg.Error as error:
        # Diagnostic status is enough to triage without printing connection details.
        raise SystemExit(
            f"Python probe failed ({error.sqlstate or type(error).__name__})"
        ) from None
    except RuntimeError as error:
        raise SystemExit(str(error)) from None
    print(f"psycopg {psycopg.__version__}: TLS, cosine binding and ops denials passed.")


if __name__ == "__main__":
    main()
