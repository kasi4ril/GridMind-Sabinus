package api

import (
	"encoding/json"
	"log/slog"
	"net/http"
)

// ReadinessResponse represents the application's readiness state.
type ReadinessResponse struct {
	Status  string `json:"status"`
	Service string `json:"service"`
}

// readinessHandler reports whether the application can currently
// receive HTTP requests.
//
// This is a temporary application-level readiness check.
// Database and private Python service checks will be added later.
func readinessHandler(logger *slog.Logger) http.HandlerFunc {
	return func(writer http.ResponseWriter, request *http.Request) {
		response := ReadinessResponse{
			Status:  "ready",
			Service: "gridmind-api",
		}

		writer.Header().Set("Content-Type", "application/json; charset=utf-8")
		writer.WriteHeader(http.StatusOK)

		if err := json.NewEncoder(writer).Encode(response); err != nil {
			logger.Error(
				"failed to encode readiness response",
				"error", err,
			)
		}
	}
}
