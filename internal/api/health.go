package api

import (
	"encoding/json"
	"log/slog"
	"net/http"
)

// HealthResponse represents the public health-check response.
type HealthResponse struct {
	Status  string `json:"status"`
	Service string `json:"service"`
}

// healthHandler returns the HTTP handler used to verify
// whether the SabiGrid EMS API process is responding.
//
// This endpoint checks application availability only.
// It does not yet verify database or Python service readiness.
func healthHandler(logger *slog.Logger) http.HandlerFunc {
	return func(writer http.ResponseWriter, request *http.Request) {
		response := HealthResponse{
			Status:  "ok",
			Service: "gridmind-api",
		}

		writer.Header().Set(
			"Content-Type",
			"application/json; charset=utf-8",
		)

		writer.WriteHeader(http.StatusOK)

		if err := json.NewEncoder(writer).Encode(response); err != nil {
			logger.Error(
				"failed to encode health response",
				"error", err,
			)
		}
	}
}
