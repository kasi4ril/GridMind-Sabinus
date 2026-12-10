package api

import (
	"encoding/json"
	"github.com/kasi4ril/GridMind-Sabinus/internal/validation"
	"log/slog"
	"net/http"
)

// APIResponse represents the standard envelope for API responses.
type APIResponse struct {
	Success bool        `json:"success"`
	Data    interface{} `json:"data,omitempty"`
	Error   *APIError   `json:"error,omitempty"`
}

// APIError represents a structured API error.
type APIError struct {
	Code    string                  `json:"code"`
	Message string                  `json:"message"`
	Details []validation.FieldError `json:"details,omitempty"`
}

// writeJSON writes a JSON response with the supplied HTTP status code.
//
// It centralises response encoding and content-type handling
// so individual handlers do not duplicate this logic.
func writeJSON(
	writer http.ResponseWriter,
	statusCode int,
	response APIResponse,
	logger *slog.Logger,
) {
	writer.Header().Set(
		"Content-Type",
		"application/json; charset=utf-8",
	)

	writer.WriteHeader(statusCode)

	if err := json.NewEncoder(writer).Encode(response); err != nil {
		logger.Error(
			"failed to encode API response",
			"status", statusCode,
			"error", err,
		)
	}
}

// writeSuccess writes a standard successful API response.
func writeSuccess(
	writer http.ResponseWriter,
	statusCode int,
	data interface{},
	logger *slog.Logger,
) {
	writeJSON(writer, statusCode, APIResponse{
		Success: true,
		Data:    data,
	}, logger)
}

// writeError writes a standard API error response.
func writeError(
	writer http.ResponseWriter,
	statusCode int,
	code string,
	message string,
	logger *slog.Logger,
) {
	writeJSON(writer, statusCode, APIResponse{
		Success: false,
		Error: &APIError{
			Code:    code,
			Message: message,
		},
	}, logger)
}

// writeValidationError sends a standard HTTP 400 response containing
// all field-level validation failures.
//
// Keeping this function in the API package ensures that validation
// errors follow the same response structure as other API errors.
func writeValidationError(
	writer http.ResponseWriter,
	validationErrors validation.ValidationErrors,
	logger *slog.Logger,
) {
	writeJSON(writer, http.StatusBadRequest, APIResponse{
		Success: false,
		Error: &APIError{
			Code:    "VALIDATION_ERROR",
			Message: "One or more fields failed validation",
			Details: validationErrors.Errors,
		},
	}, logger)
}
