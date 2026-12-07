package config

import "testing"

func TestLoad(t *testing.T) {
	tests := []struct {
		name     string
		envValue string
		want     string
		wantErr  bool
	}{
		{
			name:     "empty value uses default address",
			envValue: "",
			want:     "127.0.0.1:8080",
		},
		{
			name:     "configured address is used",
			envValue: "127.0.0.1:8081",
			want:     "127.0.0.1:8081",
		},
		{
			name:     "surrounding whitespace is removed",
			envValue: " 127.0.0.1:8081 ",
			want:     "127.0.0.1:8081",
		},
		{
			name:     "hostname is accepted",
			envValue: "localhost:8081",
			want:     "localhost:8081",
		},
		{
			name:     "IPv6 address is accepted",
			envValue: "[::1]:8081",
			want:     "[::1]:8081",
		},
		{
			name:     "missing port is rejected",
			envValue: "127.0.0.1",
			wantErr:  true,
		},
		{
			name:     "non-numeric port is rejected",
			envValue: "127.0.0.1:abc",
			wantErr:  true,
		},
		{
			name:     "zero port is rejected",
			envValue: "127.0.0.1:0",
			wantErr:  true,
		},
		{
			name:     "port above maximum is rejected",
			envValue: "127.0.0.1:70000",
			wantErr:  true,
		},
	}

	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			t.Setenv("HTTP_ADDR", tt.envValue)

			got, err := Load()

			if tt.wantErr {
				if err == nil {
					t.Fatal("expected configuration error, got nil")
				}
				return
			}

			if err != nil {
				t.Fatalf("unexpected configuration error: %v", err)
			}

			if got.HTTPAddr != tt.want {
				t.Errorf(
					"Load().HTTPAddr = %q, want %q",
					got.HTTPAddr,
					tt.want,
				)
			}
		})
	}
}
