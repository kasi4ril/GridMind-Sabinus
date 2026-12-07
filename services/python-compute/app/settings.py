"""Central configuration for the private computational service.

This module owns service configuration only. It must not manage
application workflows, database access, user identity, or dispatch.
"""

from functools import lru_cache

from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    """Validated settings loaded from environment variables."""

    model_config = SettingsConfigDict(
        env_prefix="PYTHON_COMPUTE_",
        env_file=None,
        extra="ignore",
    )

    service_name: str = "gridmind-python-compute"
    environment: str = "development"
    host: str = "127.0.0.1"
    port: int = 8001
    log_level: str = "INFO"


@lru_cache
def get_settings() -> Settings:
    """Return the cached application settings."""
    return Settings()
