package config

import (
	"fmt"
	"net"
	"os"
	"strconv"
	"strings"
)

const defaultHTTPAddr = "127.0.0.1:8080"

// Config contains application-wide configuration values.
type Config struct {
	HTTPAddr string
}

// Load reads application configuration from environment variables
// and validates the values before the application starts.
func Load() (Config, error) {
	httpAddr := strings.TrimSpace(os.Getenv("HTTP_ADDR"))

	if httpAddr == "" {
		httpAddr = defaultHTTPAddr
	}

	if err := validateHTTPAddr(httpAddr); err != nil {
		return Config{}, err
	}

	return Config{
		HTTPAddr: httpAddr,
	}, nil
}

// validateHTTPAddr checks that HTTP_ADDR has a valid host:port structure
// and a numeric port within the permitted TCP/UDP port range.
func validateHTTPAddr(address string) error {
	_, port, err := net.SplitHostPort(address)
	if err != nil {
		return fmt.Errorf("invalid HTTP_ADDR %q: expected host:port format: %w", address, err)
	}

	portNumber, err := strconv.Atoi(port)
	if err != nil {
		return fmt.Errorf("invalid HTTP_ADDR %q: port must be numeric", address)
	}

	if portNumber < 1 || portNumber > 65535 {
		return fmt.Errorf("invalid HTTP_ADDR %q: port must be between 1 and 65535", address)
	}

	return nil
}
