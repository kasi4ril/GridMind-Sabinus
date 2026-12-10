"""Health and readiness endpoints for the computational service.

These endpoints report process-level health only. They must not
perform forecasting, optimisation, database operations, or dispatch.
"""

from fastapi import APIRouter

from app.settings import get_settings

router = APIRouter()


@router.get("/healthz")
def health_check() -> dict[str, str]:
    """Confirm that the service process is responding."""
    settings = get_settings()

    return {
        "status": "ok",
        "service": settings.service_name,
    }


@router.get("/readyz")
def readiness_check() -> dict[str, str]:
    """Report application-level readiness.

    External dependency checks will be introduced in a later task.
    """
    return {
        "status": "ready",
    }
