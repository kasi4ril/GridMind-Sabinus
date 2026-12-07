package validation

import "testing"

func TestRequired(t *testing.T) {
	tests := []struct {
		name    string
		value   string
		wantErr bool
	}{
		{
			name:    "valid value",
			value:   "installation-001",
			wantErr: false,
		},
		{
			name:    "empty value",
			value:   "",
			wantErr: true,
		},
		{
			name:    "whitespace value",
			value:   "   ",
			wantErr: true,
		},
	}

	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			err := Required("installation_id", tt.value)

			if (err != nil) != tt.wantErr {
				t.Fatalf("Required() error = %v, wantErr = %v", err, tt.wantErr)
			}
		})
	}
}

func TestPositive(t *testing.T) {
	tests := []struct {
		name    string
		value   float64
		wantErr bool
	}{
		{
			name:    "valid positive value",
			value:   200.0,
			wantErr: false,
		},
		{
			name:    "zero value",
			value:   0,
			wantErr: true,
		},
		{
			name:    "negative value",
			value:   -50.0,
			wantErr: true,
		},
	}

	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			err := Positive("battery_capacity_kwh", tt.value)

			if (err != nil) != tt.wantErr {
				t.Fatalf("Positive() error = %v, wantErr = %v", err, tt.wantErr)
			}
		})
	}
}

func TestValidationErrors(t *testing.T) {
	var validationErrors ValidationErrors

	validationErrors.Add(Required("installation_id", ""))
	validationErrors.Add(Positive("battery_capacity_kwh", -200.0))
	validationErrors.Add(Positive("inverter_power_kw", 0.0))

	if !validationErrors.HasErrors() {
		t.Fatal("expected validation errors to be collected")
	}

	if len(validationErrors.Errors) != 3 {
		t.Fatalf(
			"expected 3 validation errors, got %d",
			len(validationErrors.Errors),
		)
	}
}

func TestValidationErrorsIgnoresNil(t *testing.T) {
	var validationErrors ValidationErrors

	validationErrors.Add(nil)

	if validationErrors.HasErrors() {
		t.Fatal("expected no errors after adding nil")
	}
}
