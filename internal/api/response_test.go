package api

import (
	"bytes"
	"encoding/json"
	"github.com/kasi4ril/GridMind-Sabinus/internal/validation"
	"io"
	"log/slog"
	"net/http"
	"net/http/httptest"
	"testing"
)

func TestWriteSuccess(t *testing.T) {
	logger := slog.New(slog.NewTextHandler(io.Discard, nil))

	response := httptest.NewRecorder()

	data := map[string]string{
		"status": "ok",
	}

	writeSuccess(response, http.StatusOK, data, logger)

	if response.Code != http.StatusOK {
		t.Fatalf("expected status %d, got %d", http.StatusOK, response.Code)
	}

	if response.Header().Get("Content-Type") != "application/json; charset=utf-8" {
		t.Errorf("unexpected content type: %s", response.Header().Get("Content-Type"))
	}

	var result APIResponse

	if err := json.Unmarshal(response.Body.Bytes(), &result); err != nil {
		t.Fatalf("failed to decode response: %v", err)
	}

	if !result.Success {
		t.Error("expected success to be true")
	}

	if result.Error != nil {
		t.Error("expected error to be nil")
	}
}

func TestWriteError(t *testing.T) {
	logger := slog.New(slog.NewTextHandler(io.Discard, nil))

	response := httptest.NewRecorder()

	writeError(
		response,
		http.StatusBadRequest,
		"VALIDATION_ERROR",
		"The supplied input is invalid",
		logger,
	)

	if response.Code != http.StatusBadRequest {
		t.Fatalf("expected status %d, got %d", http.StatusBadRequest, response.Code)
	}

	var result APIResponse

	if err := json.Unmarshal(response.Body.Bytes(), &result); err != nil {
		t.Fatalf("failed to decode response: %v", err)
	}

	if result.Success {
		t.Error("expected success to be false")
	}

	if result.Error == nil {
		t.Fatal("expected an API error")
	}

	if result.Error.Code != "VALIDATION_ERROR" {
		t.Errorf("unexpected error code: %s", result.Error.Code)
	}
}

func TestWriteValidationError(t *testing.T) {
	var logOutput bytes.Buffer

	logger := slog.New(slog.NewJSONHandler(&logOutput, nil))

	var validationErrors validation.ValidationErrors

	validationErrors.Add(validation.Required("installation_id", ""))
	validationErrors.Add(validation.Positive("battery_capacity_kwh", -200.0))

	response := httptest.NewRecorder()

	writeValidationError(response, validationErrors, logger)

	if response.Code != http.StatusBadRequest {
		t.Fatalf(
			"expected status %d, got %d",
			http.StatusBadRequest,
			response.Code,
		)
	}

	var result APIResponse

	if err := json.NewDecoder(response.Body).Decode(&result); err != nil {
		t.Fatalf("failed to decode response: %v", err)
	}

	if result.Success {
		t.Fatal("expected success to be false")
	}

	if result.Error == nil {
		t.Fatal("expected an API error")
	}

	if result.Error.Code != "VALIDATION_ERROR" {
		t.Errorf("unexpected error code: %s", result.Error.Code)
	}

	if len(result.Error.Details) != 2 {
		t.Fatalf("expected 2 validation errors, got %d", len(result.Error.Details))
	}
}
