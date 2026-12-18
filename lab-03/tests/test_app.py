from unittest.mock import Mock

import pytest
import requests
import app as shop


@pytest.fixture
def client(monkeypatch, tmp_path):
    monkeypatch.setattr(shop, "DATABASE_URL", None)
    monkeypatch.setattr(shop, "COUNTER_FILE", tmp_path / "visits.txt")

    return shop.app.test_client()


def test_health(client):
    response = client.get("/health")

    assert response.status_code == 200
    assert response.data.decode().strip() == "ok"


def test_ready(client):
    response = client.get("/ready")

    assert response.status_code == 200
    assert response.get_json()["ready"] is True


def test_visits(client):
    first = client.get("/visits")
    second = client.get("/visits")

    assert first.status_code == 200
    assert second.status_code == 200
    assert first.get_json()["visits"] == 1
    assert second.get_json()["visits"] == 2
    assert second.get_json()["store"] == "file"


def test_price_success(client, monkeypatch):
    mock_response = Mock()
    mock_response.json.return_value = {
        "price": 100,
        "currency": "USD",
    }

    mock_get = Mock(return_value=mock_response)
    monkeypatch.setattr(shop.requests, "get", mock_get)

    response = client.get("/price/ship-01")

    assert response.status_code == 200
    assert response.get_json()["price"] == 100
    assert response.get_json()["currency"] == "USD"

    mock_get.assert_called_once_with(
        f"{shop.PARTNER_URL}/v1/catalog/ship-01",
        timeout=shop.PARTNER_TIMEOUT,
    )


def test_price_failure(client, monkeypatch):
    mock_get = Mock(side_effect=requests.Timeout("Partner timeout"))
    monkeypatch.setattr(shop.requests, "get", mock_get)

    response = client.get("/price/ship-01")

    assert response.status_code == 502
    assert response.get_json()["error"] == "Timeout"
