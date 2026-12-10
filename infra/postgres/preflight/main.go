// Command preflight checks Goose and pgxpool against a disposable PostgreSQL
// database using separate migration and runtime logins.
package main

import (
	"context"
	"embed"
	"errors"
	"flag"
	"fmt"
	"io/fs"
	"os"
	"time"

	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgconn"
	"github.com/jackc/pgx/v5/pgxpool"
	"github.com/jackc/pgx/v5/stdlib"
	"github.com/pressly/goose/v3"
)

//go:embed migrations/*.sql
var migrationFiles embed.FS

func main() {
	mode := flag.String("mode", "", "setup, runtime or cleanup")
	database := flag.String("database", "", "exact name of the disposable database")
	role := flag.String("role", "", "expected migration login for setup and cleanup")
	flag.Parse()

	switch *mode {
	case "setup", "cleanup":
		if *role == "" || *role == "gridmind_preflight_go" || *role == "gridmind_preflight_python" {
			fmt.Fprintln(os.Stderr, "Specify the separate migration login with -role")
			os.Exit(2)
		}
	case "runtime":
		*role = "gridmind_preflight_go"
	default:
		flag.Usage()
		os.Exit(2)
	}
	if *database == "" || os.Getenv("PGSERVICE") == "" {
		fmt.Fprintln(os.Stderr, "Set PGSERVICE and specify the exact disposable database name")
		os.Exit(2)
	}

	ctx, cancel := context.WithTimeout(context.Background(), 45*time.Second)
	err := runProbe(ctx, *mode, *database, *role)
	cancel()
	if err != nil {
		fmt.Fprintln(os.Stderr, err)
		os.Exit(1)
	}
}

func runProbe(ctx context.Context, mode, database, role string) error {
	config, err := pgxpool.ParseConfig("sslmode=verify-full connect_timeout=10")
	if err != nil {
		// Configuration errors can contain connection details from the profile.
		return errors.New("invalid PostgreSQL service profile")
	}
	config.MaxConns = 2
	config.MinConns = 0
	config.MinIdleConns = 0
	// Verify every pooled session before it can reach fixture DDL or
	// writes. Test credentials must log in directly as the expected role.
	config.AfterConnect = func(ctx context.Context, conn *pgx.Conn) error {
		var actualDatabase, actualRole string
		var directLogin, encrypted bool
		err := conn.QueryRow(ctx, `
			SELECT current_database(), session_user, session_user = current_user, EXISTS (
				SELECT 1 FROM pg_stat_ssl WHERE pid = pg_backend_pid() AND ssl
			)
		`).Scan(&actualDatabase, &actualRole, &directLogin, &encrypted)
		if err != nil {
			return fmt.Errorf("verify PostgreSQL connection: %w", err)
		}
		if actualDatabase != database || actualRole != role || !directLogin || !encrypted {
			return errors.New("expected the disposable database and requested login over TLS")
		}
		return nil
	}

	pool, err := pgxpool.NewWithConfig(ctx, config)
	if err != nil {
		return err
	}
	defer pool.Close()

	if mode == "runtime" {
		return checkGoRole(ctx, pool)
	}
	return checkMigration(ctx, pool, mode)
}

func checkMigration(ctx context.Context, pool *pgxpool.Pool, mode string) error {
	db := stdlib.OpenDBFromPool(pool)
	defer db.Close()
	migrations, err := fs.Sub(migrationFiles, "migrations")
	if err != nil {
		return err
	}
	// Keep Goose's version ledger inside the dedicated fixture schema.
	provider, err := goose.NewProvider(goose.DialectPostgres, db, migrations,
		goose.WithTableName("gridmind_preflight_ops.goose_db_version"))
	if err != nil {
		return err
	}

	if mode == "setup" {
		if _, err := pool.Exec(ctx, "CREATE SCHEMA gridmind_preflight_ops"); err != nil {
			return fmt.Errorf("create disposable fixture schema: %w", err)
		}
		if _, err := provider.Up(ctx); err != nil {
			return fmt.Errorf("apply fixture migration: %w", err)
		}
		version, err := provider.GetDBVersion(ctx)
		if err != nil {
			return fmt.Errorf("read fixture migration version: %w", err)
		}
		if version != 1 {
			return fmt.Errorf("expected fixture migration version 1, got %d", version)
		}
		fmt.Println("Goose applied and recorded fixture migration version 1 over TLS.")
		return nil
	}

	var fixtureExists bool
	if err := pool.QueryRow(ctx, `
		SELECT to_regnamespace('gridmind_preflight_ops') IS NOT NULL
	`).Scan(&fixtureExists); err != nil {
		return fmt.Errorf("locate the disposable fixture schema: %w", err)
	}
	if !fixtureExists {
		fmt.Println("No driver fixture schema to remove.")
		return nil
	}
	if _, err := provider.DownTo(ctx, 0); err != nil {
		return fmt.Errorf("roll back fixture migration: %w", err)
	}
	// Keep the ledger if schema removal is blocked by an extra object so
	// an operator can diagnose the failure and retry cleanup.
	err = pgx.BeginFunc(ctx, pool, func(tx pgx.Tx) error {
		if _, err := tx.Exec(ctx, "DROP TABLE gridmind_preflight_ops.goose_db_version"); err != nil {
			return err
		}
		_, err := tx.Exec(ctx, "DROP SCHEMA gridmind_preflight_ops")
		return err
	})
	if err != nil {
		return fmt.Errorf("remove fixture ledger and schema: %w", err)
	}
	fmt.Println("Goose rolled back the migration and removed the fixture.")
	return nil
}

func checkGoRole(ctx context.Context, pool *pgxpool.Pool) error {
	var canCreate bool
	err := pool.QueryRow(ctx, `
		SELECT has_database_privilege(session_user, current_database(), 'CREATE')
	`).Scan(&canCreate)
	if err != nil {
		return fmt.Errorf("check database CREATE privilege: %w", err)
	}
	if canCreate {
		return errors.New("Go runtime login has database CREATE privilege")
	}

	tx, err := pool.Begin(ctx)
	if err != nil {
		return err
	}
	defer tx.Rollback(ctx)
	const samplePowerKW = 3
	var powerKW int
	err = tx.QueryRow(ctx, `
		INSERT INTO gridmind_preflight_ops.samples (power_kw) VALUES ($1)
		RETURNING power_kw
	`, samplePowerKW).Scan(&powerKW)
	if err != nil {
		return fmt.Errorf("write bound power sample: %w", err)
	}
	if powerKW != samplePowerKW {
		return fmt.Errorf("expected %d kW from the insert, got %d", samplePowerKW, powerKW)
	}

	// A table owner would succeed here. Roll back the transaction in
	// either case so neither the sample nor a column is left behind.
	_, err = tx.Exec(ctx, "ALTER TABLE gridmind_preflight_ops.samples ADD COLUMN extra integer")
	if err == nil {
		return errors.New("Go runtime login can alter the operational fixture")
	}
	var pgErr *pgconn.PgError
	if !errors.As(err, &pgErr) || pgErr.Code != "42501" {
		return fmt.Errorf("expected denied table alteration: %w", err)
	}
	if err := tx.Rollback(ctx); err != nil {
		return fmt.Errorf("roll back runtime probe: %w", err)
	}
	fmt.Println("pgxpool verified TLS, bound writes and runtime privilege denials.")
	return nil
}
