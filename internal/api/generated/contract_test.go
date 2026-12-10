package generated_test

import (
	"context"
	"encoding/json"
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"

	"github.com/kasi4ril/GridMind-Sabinus/internal/api/generated"
)

// draftHandler exercises the generated transport in isolation from the
// configuration service. Only the draft replacement route is called.
type draftHandler struct {
	generated.StrictServerInterface
	received generated.DraftConfigurationDocument
}

func (h *draftHandler) ReplaceSiteConfigurationDraft(
	_ context.Context,
	request generated.ReplaceSiteConfigurationDraftRequestObject,
) (generated.ReplaceSiteConfigurationDraftResponseObject, error) {
	if request.Body != nil {
		h.received = *request.Body
	}

	response := generated.ReplaceSiteConfigurationDraft400JSONResponse{}
	response.Headers.XRequestID = "draft-transport-test"
	response.Body.Error.Code = "VALIDATION_ERROR"
	response.Body.Error.Message = "Complete the site settings."
	response.Body.Error.Details = &[]generated.FieldError{
		{Field: "site", Message: "Site settings are required."},
	}
	return response, nil
}

func TestGeneratedDraftTransportPreservesDocumentAndError(t *testing.T) {
	// The domain validator needs the complete document, including explicit nulls.
	const draft = `{"schema_version": "1.0", "profile_id": null, "assets": []}`
	const target = "/api/v1/sites/00000000-0000-4000-8000-000000000001/" +
		"configuration/versions/00000000-0000-4000-8000-000000000002"
	service := &draftHandler{}
	router := generated.Handler(generated.NewStrictHandler(service, nil))
	request := httptest.NewRequest(http.MethodPut, target, strings.NewReader(draft))
	request.Header.Set("Content-Type", "application/json")
	response := httptest.NewRecorder()

	router.ServeHTTP(response, request)

	if got := string(service.received); got != draft {
		t.Fatalf("draft body = %q, want %q", got, draft)
	}
	if response.Code != http.StatusBadRequest {
		t.Fatalf("response status = %d, want %d", response.Code, http.StatusBadRequest)
	}
	if got := response.Header().Get("X-Request-ID"); got != "draft-transport-test" {
		t.Errorf("X-Request-ID = %q, want draft-transport-test", got)
	}

	var body generated.ErrorResponse
	if err := json.Unmarshal(response.Body.Bytes(), &body); err != nil {
		t.Fatalf("decode generated error: %v", err)
	}
	if body.Success || body.Error.Code != "VALIDATION_ERROR" ||
		body.Error.Message != "Complete the site settings." {
		t.Errorf("unexpected error envelope: %+v", body)
	}
	want := generated.FieldError{Field: "site", Message: "Site settings are required."}
	if body.Error.Details == nil || len(*body.Error.Details) != 1 ||
		(*body.Error.Details)[0] != want {
		t.Errorf("validation error body = %s, want field detail %+v", response.Body, want)
	}
}

func TestGeneratedForecastPreservesPrecisionAndNullability(t *testing.T) {
	const input = `{"target_code":"FACILITY_DEMAND_KW","forecast_time":"2026-01-15T08:00:00Z","step_index":0,"predicted_value_kw":12.3456789012345,"lower_bound_kw":null}`
	var forecast generated.ForecastValue
	if err := json.Unmarshal([]byte(input), &forecast); err != nil {
		t.Fatalf("decode generated forecast: %v", err)
	}

	encoded, err := json.Marshal(forecast)
	if err != nil {
		t.Fatalf("encode generated forecast: %v", err)
	}
	var fields map[string]json.RawMessage
	if err := json.Unmarshal(encoded, &fields); err != nil {
		t.Fatalf("inspect forecast fields: %v", err)
	}
	if got := string(fields["predicted_value_kw"]); got != "12.3456789012345" {
		t.Errorf("power in kW = %s, want 12.3456789012345", got)
	}
	if got := string(fields["lower_bound_kw"]); got != "null" {
		t.Errorf("lower bound in kW = %s, want explicit null", got)
	}
	if _, present := fields["upper_bound_kw"]; present {
		t.Error("unset upper bound must be omitted")
	}
}

func TestGeneratedEventStreamFlushesFrame(t *testing.T) {
	const frame = "event: stream.reset_required\n" +
		"data: {\"event_type\":\"stream.reset_required\",\"site_id\":\"00000000-0000-4000-8000-000000000001\",\"schema_version\":1,\"reason\":\"CURSOR_EXPIRED\"}\n\n"
	response := generated.StreamSiteEvents200TexteventStreamResponse{}
	response.Body = strings.NewReader(frame)
	response.Headers.XRequestID = "stream-transport-test"
	recorder := httptest.NewRecorder()

	if err := response.VisitStreamSiteEventsResponse(recorder); err != nil {
		t.Fatalf("write generated event stream: %v", err)
	}
	if recorder.Code != http.StatusOK || recorder.Header().Get("Content-Type") != "text/event-stream" {
		t.Fatalf("unexpected stream status %d or headers %v", recorder.Code, recorder.Header())
	}
	if recorder.Body.String() != frame || !recorder.Flushed {
		t.Errorf("stream sent %q with flushed=%t", recorder.Body, recorder.Flushed)
	}
}
