import pytest


def test_root_endpoint(client):
    """اختبار الـ endpoint الرئيسي"""
    response = client.get("/")
    assert response.status_code == 200
    data = response.json()
    assert "message" in data
    assert data["version"] == "1.0.0"


def test_health_check(client):
    """اختبار فحص صحة الخادم"""
    response = client.get("/health")
    assert response.status_code == 200
    data = response.json()
    assert "status" in data
    assert data["status"] == "healthy"
    assert "database" in data


def test_api_docs(client):
    """اختبار وجود API documentation"""
    response = client.get("/docs")
    assert response.status_code == 200


def test_api_redoc(client):
    """اختبار وجود ReDoc documentation"""
    response = client.get("/redoc")
    assert response.status_code == 200


def test_openapi_schema(client):
    """اختبار OpenAPI schema"""
    response = client.get("/openapi.json")
    assert response.status_code == 200
    data = response.json()
    assert "openapi" in data
    assert data["info"]["title"] == "الكينج API"
