"""Tests for computational service configuration."""

from app.settings import Settings


def test_default_settings() -> None:
    """Verify that the service has safe default configuration."""
    settings = Settings()

    assert settings.service_name == "gridmind-python-compute"
    assert settings.environment == "development"
    assert settings.host == "127.0.0.1"
    assert settings.port == 8001
    assert settings.log_level == "INFO"


def test_custom_settings() -> None:
    """Verify that configuration can be explicitly overridden."""
    settings = Settings(
        service_name="test-service",
        environment="testing",
        port=9000,
    )

    assert settings.service_name == "test-service"
    assert settings.environment == "testing"
    assert settings.port == 9000
