package validation

import (
	"errors"
	"fmt"
	"strings"
)

var (
	ErrRequired       = errors.New("field is required")
	ErrMustBePositive = errors.New("value must be greater than zero")
	ErrInvalidValue   = errors.New("value is invalid")
)

// FieldError represents a validation failure for a specific field.
type FieldError struct {
	Field   string `json:"field"`
	Message string `json:"message"`
}

// Error implements the error interface.
func (e FieldError) Error() string {
	return fmt.Sprintf("%s: %s", e.Field, e.Message)
}

// Required checks whether a string field contains a value.
func Required(field string, value string) *FieldError {
	if strings.TrimSpace(value) == "" {
		return &FieldError{
			Field:   field,
			Message: ErrRequired.Error(),
		}
	}

	return nil
}

// Positive checks whether a numeric value is greater than zero.
func Positive[T ~int | ~int32 | ~int64 | ~float32 | ~float64](
	field string,
	value T,
) *FieldError {
	if value <= 0 {
		return &FieldError{
			Field:   field,
			Message: ErrMustBePositive.Error(),
		}
	}

	return nil
}

// ValidationErrors contains multiple field-level validation failures.
type ValidationErrors struct {
	Errors []FieldError `json:"errors"`
}

// Error implements the error interface.
func (e ValidationErrors) Error() string {
	return fmt.Sprintf(
		"validation failed with %d error(s)",
		len(e.Errors),
	)
}

// Add appends a validation error when one exists.
func (e *ValidationErrors) Add(fieldError *FieldError) {
	if fieldError == nil {
		return
	}

	e.Errors = append(e.Errors, *fieldError)
}

// HasErrors reports whether any validation failures were collected.
func (e ValidationErrors) HasErrors() bool {
	return len(e.Errors) > 0
}
