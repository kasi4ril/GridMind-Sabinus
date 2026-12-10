// Command migrate inspects and applies SabiGrid EMS's reviewed Goose SQL
// migrations through a dedicated database connection.
package main

import (
	"context"
	"database/sql"
	"errors"
	"fmt"
	"io"
	"io/fs"
	"os"
	"os/signal"
	"path"
	"strings"
	"syscall"
	"time"

	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/stdlib"
	"github.com/pressly/goose/v3"
	"github.com/pressly/goose/v3/lock"
)

const (
	migrationDirectory = "db/migrations"
	migrationTable     = "public.goose_db_version"
)

func main() {
	ctx, stop := signal.NotifyContext(context.Background(), os.Interrupt, syscall.SIGTERM)
	defer stop()
	ctx, cancel := context.WithTimeout(ctx, 5*time.Minute)
	defer cancel()

	if err := run(ctx, os.Args[1:], os.Getenv("DB_URL_MIGRATOR"), os.DirFS(migrationDirectory), os.Stdout); err != nil {
		fmt.Fprintln(os.Stderr, err)
		os.Exit(1)
	}
}

func run(ctx context.Context, args []string, dsn string, migrations fs.FS, output io.Writer) error {
	if len(args) != 1 || (args[0] != "status" && args[0] != "up") {
		return errors.New("usage: gridmind-migrate [status|up]")
	}
	db, err := openMigrationDB(dsn)
	if err != nil {
		return err
	}
	defer db.Close()

	// An absent directory means the command is running from the wrong
	// location. Goose's empty migration result alone cannot distinguish it.
	if _, err := fs.Stat(migrations, "."); err != nil {
		return fmt.Errorf("read %s from the repository root: %w", migrationDirectory, err)
	}

	// A PostgreSQL session lock serialises independent Goose processes that
	// share the version table. Use a direct connection to preserve the session.
	locker, err := lock.NewPostgresSessionLocker()
	if err != nil {
		return fmt.Errorf("configure Goose session lock: %w", err)
	}
	provider, err := goose.NewProvider(goose.DialectPostgres, db, migrations,
		goose.WithTableName(migrationTable),
		goose.WithSessionLocker(locker),
		goose.WithDisableGlobalRegistry(true))
	if errors.Is(err, goose.ErrNoMigrations) {
		if err := db.PingContext(ctx); err != nil {
			return fmt.Errorf("connect to the migration database: %w", err)
		}
		_, err = fmt.Fprintln(output, "Connected. No reviewed application migrations are available.")
		return err
	}
	if err != nil {
		return fmt.Errorf("load Goose migrations: %w", err)
	}

	if args[0] == "status" {
		status, err := provider.Status(ctx)
		if err != nil {
			return fmt.Errorf("read Goose migration status: %w", err)
		}
		for _, migration := range status {
			if _, err := fmt.Fprintf(output, "%s %s\n", migration.State, path.Base(migration.Source.Path)); err != nil {
				return err
			}
		}
		return nil
	}

	applied, err := provider.Up(ctx)
	if err != nil {
		return fmt.Errorf("apply Goose migrations: %w", err)
	}
	if len(applied) == 0 {
		_, err = fmt.Fprintln(output, "Goose migrations are up to date.")
		return err
	}
	for _, migration := range applied {
		if _, err := fmt.Fprintf(output, "applied %s\n", path.Base(migration.Source.Path)); err != nil {
			return err
		}
	}
	return nil
}

func openMigrationDB(dsn string) (*sql.DB, error) {
	// Migration privileges come from a dedicated setting. Reusing the
	// application URL would encourage granting schema writes to runtime logins.
	if strings.TrimSpace(dsn) == "" {
		return nil, errors.New("set DB_URL_MIGRATOR to a migration connection string or service profile")
	}
	config, err := pgx.ParseConfig(dsn)
	if err != nil {
		// Parse errors can contain the supplied DSN, including its password.
		return nil, errors.New("invalid DB_URL_MIGRATOR connection configuration")
	}
	if config.ConnectTimeout == 0 {
		config.ConnectTimeout = 10 * time.Second
	}
	db := stdlib.OpenDB(*config)
	db.SetMaxOpenConns(2)
	return db, nil
}
