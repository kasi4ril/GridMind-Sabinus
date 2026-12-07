"""Tests for the computational service health endpoints."""

from fastapi.testclient import TestClient

from app.main import app

client = TestClient(app)


def test_health_endpoint() -> None:
    """Verify that the health endpoint reports a healthy service."""
    response = client.get("/healthz")

    assert response.status_code == 200
    assert response.json() == {
        "status": "ok",
        "service": "gridmind-python-compute",
    }


def test_readiness_endpoint() -> None:
    """Verify that the readiness endpoint reports application readiness."""
    response = client.get("/readyz")

    assert response.status_code == 200
    assert response.json() == {"status": "ready"}
