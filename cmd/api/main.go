package main

import (
	"context"
	"errors"
	"fmt"
	"log/slog"
	"net/http"
	"os"
	"os/signal"
	"syscall"
	"time"

	"github.com/kasi4ril/GridMind-Sabinus/internal/api"
	"github.com/kasi4ril/GridMind-Sabinus/internal/config"
)

const (
	shutdownTimeout = 10 * time.Second
)

// main is the entry point of the SabiGrid EMS API application.
func main() {
	logger := slog.New(
		slog.NewJSONHandler(os.Stdout, &slog.HandlerOptions{
			Level: slog.LevelInfo,
		}),
	)

	if err := run(logger); err != nil {
		logger.Error("application terminated with an error", "error", err)
		os.Exit(1)
	}
}

// run configures and starts the HTTP server.
//
// It loads application configuration, starts the HTTP server,
// listens for operating-system signals, and gracefully shuts
// down the server when termination is requested.
func run(logger *slog.Logger) error {
	// Load application settings from environment variables.
	cfg, err := config.Load()
	if err != nil {
		return fmt.Errorf("load application configuration: %w", err)
	}

	// Register the API routes and middleware.
	router := api.NewRouter(logger)

	// Configure the HTTP server with appropriate timeouts.
	server := &http.Server{
		Addr:              cfg.HTTPAddr,
		Handler:           router,
		ReadHeaderTimeout: 5 * time.Second,
		ReadTimeout:       15 * time.Second,
		WriteTimeout:      15 * time.Second,
		IdleTimeout:       60 * time.Second,
	}

	// Buffer the channel so the server goroutine cannot block
	// while the main goroutine is handling shutdown.
	serverErrors := make(chan error, 1)

	// Start the HTTP server in a separate goroutine.
	go func() {
		logger.Info(
			"starting GridMind HTTP server",
			"address", cfg.HTTPAddr,
		)

		err := server.ListenAndServe()

		// ErrServerClosed is expected during graceful shutdown.
		if err != nil && !errors.Is(err, http.ErrServerClosed) {
			serverErrors <- fmt.Errorf("HTTP server failed: %w", err)
			return
		}

		serverErrors <- nil
	}()

	// Listen for Ctrl+C and operating-system termination signals.
	shutdownCtx, stop := signal.NotifyContext(
		context.Background(),
		os.Interrupt,
		syscall.SIGTERM,
	)
	defer stop()

	select {
	case err := <-serverErrors:
		return err

	case <-shutdownCtx.Done():
		logger.Info("shutdown signal received")

		// Give active HTTP requests time to finish.
		shutdownCtx, cancel := context.WithTimeout(
			context.Background(),
			shutdownTimeout,
		)
		defer cancel()

		if err := server.Shutdown(shutdownCtx); err != nil {
			logger.Error(
				"graceful shutdown failed; forcing server close",
				"error", err,
			)

			if closeErr := server.Close(); closeErr != nil {
				return fmt.Errorf(
					"shutdown failed: %w; forced close failed: %v",
					err,
					closeErr,
				)
			}

			return fmt.Errorf("graceful shutdown failed: %w", err)
		}

		logger.Info("GridMind HTTP server stopped successfully")
		return nil
	}
}
