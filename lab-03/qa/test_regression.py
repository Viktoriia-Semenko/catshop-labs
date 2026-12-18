import os

import requests
from decimal import Decimal


BASE = os.environ.get("QA_BASE_URL", "http://localhost:8080")
PARTNER = os.environ.get("QA_PROFILE", "") == "partner"


def test_postgres_storage_backend():
    ready = requests.get(f"{BASE}/ready", timeout=5)
    visits = requests.get(f"{BASE}/visits", timeout=5)

    assert ready.status_code == 200
    assert ready.json()["ready"] is True
    assert ready.json()["store"] == "postgres"

    assert visits.status_code == 200
    assert visits.json()["store"] == "postgres"
    assert isinstance(visits.json()["visits"], int)


def test_unsupported_method_does_not_change_counter():
    before = requests.get(f"{BASE}/visits", timeout=5)
    assert before.status_code == 200

    rejected = requests.post(f"{BASE}/visits", timeout=5)
    assert rejected.status_code == 405

    after = requests.get(f"{BASE}/visits", timeout=5)
    assert after.status_code == 200

    assert after.json()["visits"] == before.json()["visits"] + 1


def test_partner_response_contract_and_resilience():
    response = requests.get(f"{BASE}/price/MK-II", timeout=10)
    body = response.json()

    assert body["sku"] == "MK-II"
    assert body["source"].endswith("/v1/catalog/MK-II")

    if PARTNER:
        assert response.status_code == 200
        assert isinstance(body["price"], str)
        assert Decimal(body["price"]) == Decimal("1234.56")
        assert body["currency"]
    else:
        assert response.status_code == 502
        assert body["error"]
        assert body["detail"]
        assert "price" not in body

    health = requests.get(f"{BASE}/health", timeout=5)
    assert health.status_code == 200
    assert health.text.strip() == "ok"

    ready = requests.get(f"{BASE}/ready", timeout=5)
    assert ready.status_code == 200
    assert ready.json()["ready"] is True
