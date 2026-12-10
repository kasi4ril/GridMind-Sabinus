package api

import (
	"bytes"
	"context"
	"encoding/json"
	"log/slog"
	"net/http"
	"net/http/httptest"
	"testing"

	"github.com/go-chi/chi/v5/middleware"
)

func TestRequestLoggingMiddleware(t *testing.T) {
	// Capture structured log output in memory for inspection.
	var logOutput bytes.Buffer

	logger := slog.New(
		slog.NewJSONHandler(&logOutput, nil),
	)

	// Create a handler that returns a successful response.
	handler := requestLoggingMiddleware(logger)(
		http.HandlerFunc(func(writer http.ResponseWriter, request *http.Request) {
			writer.WriteHeader(http.StatusOK)
			_, _ = writer.Write([]byte("ok"))
		}),
	)

	// Create a simulated HTTP GET request.
	request := httptest.NewRequest(
		http.MethodGet,
		"/healthz",
		nil,
	)

	// Attach a predictable request ID to the request context.
	request = request.WithContext(
		context.WithValue(
			request.Context(),
			middleware.RequestIDKey,
			"test-request-123",
		),
	)

	// Record the HTTP response.
	response := httptest.NewRecorder()

	// Execute the middleware and handler.
	handler.ServeHTTP(response, request)

	// Verify the HTTP response status.
	if response.Code != http.StatusOK {
		t.Fatalf(
			"expected status %d, got %d",
			http.StatusOK,
			response.Code,
		)
	}

	// Decode the structured JSON log entry.
	var logEntry map[string]any

	if err := json.Unmarshal(logOutput.Bytes(), &logEntry); err != nil {
		t.Fatalf("failed to decode log output: %v", err)
	}

	// Verify that the request ID was recorded.
	if logEntry["request_id"] != "test-request-123" {
		t.Errorf("unexpected request ID: %v", logEntry["request_id"])
	}

	// Verify the HTTP method.
	if logEntry["method"] != http.MethodGet {
		t.Errorf("unexpected method: %v", logEntry["method"])
	}

	// Verify the requested URL path.
	if logEntry["path"] != "/healthz" {
		t.Errorf("unexpected path: %v", logEntry["path"])
	}

	// Verify the HTTP response status in the log.
	if logEntry["status"] != float64(http.StatusOK) {
		t.Errorf("unexpected status: %v", logEntry["status"])
	}
}

func TestPanicRecoveryIsLogged(t *testing.T) {
	// Capture structured log output in memory.
	var logOutput bytes.Buffer

	logger := slog.New(
		slog.NewJSONHandler(&logOutput, nil),
	)

	// Create a handler that deliberately panics.
	panicHandler := http.HandlerFunc(
		func(writer http.ResponseWriter, request *http.Request) {
			panic("simulated handler failure")
		},
	)

	// Recover from the panic before returning to the logging middleware.
	recoveryHandler := middleware.Recoverer(panicHandler)

	// Place logging outside recovery so it can record the recovered response.
	handler := requestLoggingMiddleware(logger)(recoveryHandler)

	// Create a simulated HTTP request.
	request := httptest.NewRequest(
		http.MethodGet,
		"/test-panic",
		nil,
	)

	// Attach a predictable request ID.
	request = request.WithContext(
		context.WithValue(
			request.Context(),
			middleware.RequestIDKey,
			"panic-request-456",
		),
	)

	// Record the HTTP response.
	response := httptest.NewRecorder()

	// Execute the middleware chain.
	handler.ServeHTTP(response, request)

	// Confirm that the panic was converted into HTTP 500.
	if response.Code != http.StatusInternalServerError {
		t.Fatalf(
			"expected status %d, got %d",
			http.StatusInternalServerError,
			response.Code,
		)
	}

	// Confirm that the request ID is returned to the client.
	if got := response.Header().Get("X-Request-ID"); got != "panic-request-456" {
		t.Errorf(
			"expected request ID %q, got %q",
			"panic-request-456",
			got,
		)
	}

	// Decode the structured request log.
	var logEntry map[string]any

	if err := json.Unmarshal(logOutput.Bytes(), &logEntry); err != nil {
		t.Fatalf("failed to decode log output: %v", err)
	}

	// Confirm that the recovered request was logged.
	if logEntry["request_id"] != "panic-request-456" {
		t.Errorf("unexpected request ID in log: %v", logEntry["request_id"])
	}

	if logEntry["status"] != float64(http.StatusInternalServerError) {
		t.Errorf("expected logged status 500, got %v", logEntry["status"])
	}
}
