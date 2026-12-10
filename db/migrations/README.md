# Application Migrations

This directory holds the reviewed, versioned Goose SQL files for the
SabiGrid EMS application database. The first migration enables the required
extensions, creates the five application schemas, and sets up the
database role boundaries. The second migration adds application
identity, installation revisions and operational workflow tables.

Apply and inspect migrations with the
[database migration runbook](../../docs/runbooks/database-migrations.md).
