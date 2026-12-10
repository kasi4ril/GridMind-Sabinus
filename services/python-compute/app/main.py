"""Application entry point for the private computational service.

This module assembles the API and application infrastructure.
It does not own business workflows or execute dispatch commands.
"""

import logging

from fastapi import FastAPI

from app.api.health import router as health_router
from app.logging_config import configure_logging
from app.settings import get_settings

settings = get_settings()

configure_logging(settings.log_level)

logger = logging.getLogger(__name__)

app = FastAPI(
    title="GridMind-Sabinus Computational Service",
    description="Private internal computational service.",
    version="0.1.0",
)

app.include_router(health_router)

logger.info("Computational service application initialized")
