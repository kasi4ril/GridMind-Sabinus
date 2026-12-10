package main

import (
	"context"
	"os"
	"path/filepath"
	"strings"
	"testing"
	"testing/fstest"
	"time"
)

func TestRunRequiresExplicitMigrationConfiguration(t *testing.T) {
	t.Setenv("DATABASE_URL", "postgresql://runtime.invalid/gridmind")
	err := run(t.Context(), []string{"status"}, "", fstest.MapFS{}, &strings.Builder{})
	if err == nil || !strings.Contains(err.Error(), "set DB_URL_MIGRATOR") {
		t.Fatalf("expected a migration connection setting error, got %v", err)
	}
}

func TestRunRejectsInvalidConnectionWithoutPrintingIt(t *testing.T) {
	const marker = "test-value-to-redact"
	err := run(t.Context(), []string{"up"}, "postgresql://user:"+marker+"@localhost:invalid/gridmind", fstest.MapFS{}, &strings.Builder{})
	if err == nil || !strings.Contains(err.Error(), "invalid DB_URL_MIGRATOR") || strings.Contains(err.Error(), marker) {
		t.Fatalf("expected a redacted configuration error, got %v", err)
	}
}

func TestRunRejectsMissingMigrationDirectory(t *testing.T) {
	missing := os.DirFS(filepath.Join(t.TempDir(), "missing"))
	err := run(t.Context(), []string{"status"}, "postgresql://localhost/gridmind", missing, &strings.Builder{})
	if err == nil || !strings.Contains(err.Error(), "read db/migrations from the repository root") {
		t.Fatalf("expected a missing migration directory error, got %v", err)
	}
}

func TestMigrationLifecycle(t *testing.T) {
	dsn := os.Getenv("GRIDMIND_MIGRATION_TEST_DSN")
	if dsn == "" {
		t.Skip("set GRIDMIND_MIGRATION_TEST_DSN for a disposable gridmind_migration_test database")
	}
	ctx, cancel := context.WithTimeout(t.Context(), time.Minute)
	defer cancel()
	db, err := openMigrationDB(dsn)
	if err != nil {
		t.Fatal(err)
	}
	t.Cleanup(func() { db.Close() })

	// Fixture cleanup drops the version ledger. Verify it starts absent
	// so the test cannot remove a ledger that belonged to another run.
	var database string
	var empty bool
	err = db.QueryRowContext(ctx, `
		SELECT current_database(),
			to_regclass('public.goose_db_version') IS NULL
			AND to_regclass('public.gridmind_migration_fixture') IS NULL
			AND to_regclass('public.gridmind_migration_rollback_fixture') IS NULL
	`).Scan(&database, &empty)
	if err != nil {
		t.Fatal(err)
	}
	if database != "gridmind_migration_test" || !empty {
		t.Fatal("migration test requires a disposable gridmind_migration_test database with no fixture or migration ledger")
	}
	t.Cleanup(func() {
		cleanupCtx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
		defer cancel()
		_, err := db.ExecContext(cleanupCtx, `
			DROP TABLE IF EXISTS public.gridmind_migration_rollback_fixture,
				public.gridmind_migration_fixture, public.goose_db_version
		`)
		if err != nil {
			t.Errorf("remove migration fixtures: %v", err)
		}
	})

	check := func(command string, migrations fstest.MapFS, expected string) {
		t.Helper()
		var output strings.Builder
		if err := run(ctx, []string{command}, dsn, migrations, &output); err != nil {
			t.Fatal(err)
		}
		if !strings.Contains(output.String(), expected) {
			t.Fatalf("%s output = %q, expected %q", command, output.String(), expected)
		}
	}

	check("status", fstest.MapFS{}, "No reviewed application migrations")
	first := fstest.MapFS{
		"00001_samples.sql": {Data: []byte(`-- +goose Up
			CREATE TABLE public.gridmind_migration_fixture (power_kw integer NOT NULL);
		`)},
	}
	check("status", first, "pending 00001_samples.sql")
	check("up", first, "applied 00001_samples.sql")
	check("status", first, "applied 00001_samples.sql")
	check("up", first, "up to date")

	if _, err := db.ExecContext(ctx, "INSERT INTO public.gridmind_migration_fixture VALUES (3)"); err != nil {
		t.Fatal(err)
	}
	first["00002_provenance.sql"] = &fstest.MapFile{Data: []byte(`-- +goose Up
		-- Give two runner invocations time to contend for the same migration.
		SELECT pg_sleep(1);
		ALTER TABLE public.gridmind_migration_fixture
			ADD COLUMN provenance text NOT NULL DEFAULT 'synthetic';
	`)}
	type result struct {
		output string
		err    error
	}
	results := make(chan result, 2)
	for range 2 {
		go func() {
			var output strings.Builder
			err := run(ctx, []string{"up"}, dsn, first, &output)
			results <- result{output.String(), err}
		}()
	}
	applied := 0
	for range 2 {
		result := <-results
		if result.err != nil {
			t.Errorf("concurrent migration: %v", result.err)
		}
		if strings.Contains(result.output, "applied 00002_provenance.sql") {
			applied++
		}
	}
	if applied != 1 || t.Failed() {
		t.Fatalf("expected exactly one application of version 2, got %d", applied)
	}

	var powerKW int
	var provenance string
	err = db.QueryRowContext(ctx, "SELECT power_kw, provenance FROM public.gridmind_migration_fixture").Scan(&powerKW, &provenance)
	if err != nil || powerKW != 3 || provenance != "synthetic" {
		t.Fatalf("upgraded sample = (%d, %q), error = %v", powerKW, provenance, err)
	}

	first["00003_failure.sql"] = &fstest.MapFile{Data: []byte(`-- +goose Up
		-- A late statement failure must roll back both DDL and version recording.
		CREATE TABLE public.gridmind_migration_rollback_fixture (id integer);
		SELECT 1 / 0;
	`)}
	err = run(ctx, []string{"up"}, dsn, first, &strings.Builder{})
	if err == nil || !strings.Contains(err.Error(), "division by zero") {
		t.Fatalf("expected a failed migration, got %v", err)
	}
	var rolledBack bool
	err = db.QueryRowContext(ctx, `
		SELECT to_regclass('public.gridmind_migration_rollback_fixture') IS NULL
			AND (SELECT max(version_id) FROM public.goose_db_version WHERE is_applied) = 2
	`).Scan(&rolledBack)
	if err != nil || !rolledBack {
		t.Fatalf("failed migration rolled back = %t, error = %v", rolledBack, err)
	}
}
