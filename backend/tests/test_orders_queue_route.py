from fastapi.testclient import TestClient

from app.api.routes import orders as orders_routes
from app.main import app


def token_for(client: TestClient, persona: str) -> str:
    response = client.post("/api/demo/login", json={"persona": persona})
    assert response.status_code == 200
    return response.json()["access_token"]


class FakeQuery:
    def __init__(self, rows):
        self.rows = list(rows)

    def select(self, *_):
        return self

    def eq(self, column, value):
        self.rows = [r for r in self.rows if r.get(column) == value]
        return self

    def in_(self, column, values):
        allowed = set(values)
        self.rows = [r for r in self.rows if r.get(column) in allowed]
        return self

    def order(self, column):
        self.rows = sorted(self.rows, key=lambda r: r.get(column, 0))
        return self

    def limit(self, n):
        self.rows = self.rows[:n]
        return self

    def execute(self):
        return type("Result", (), {"data": self.rows})()


class FakeQueueSupabase:
    def __init__(self, tables):
        self.tables = tables
        self.table_calls = []

    def table(self, name):
        self.table_calls.append(name)
        return FakeQuery(self.tables.get(name, []))


def _sample_tables():
    return {
        "locations": [
            {"id": "loc-1", "name": "Beanery"},
            {"id": "loc-2", "name": "Bookworms"},
        ],
        "profiles": [
            {"id": "user-1", "display_name": "Demo Student"},
        ],
        "orders": [
            {
                "id": "ord-1",
                "pickup_code": "#B-101",
                "status": "RECEIVED",
                "location_id": "loc-1",
                "user_id": "user-1",
                "total_amount": "5.50",
                "payment_method": "HUSKYBUCKS",
                "estimated_prep_minutes": 8,
                "created_at": "2026-11-30T16:00:00+00:00",
            },
            {
                "id": "ord-2",
                "pickup_code": "#BW-102",
                "status": "PREPPING",
                "location_id": "loc-2",
                "user_id": "user-1",
                "total_amount": "7.00",
                "payment_method": "HUSKYBUCKS",
                "estimated_prep_minutes": 10,
                "created_at": "2026-11-30T16:05:00+00:00",
            },
            {
                "id": "ord-3",
                "pickup_code": "#B-103",
                "status": "READY",
                "location_id": "loc-1",
                "user_id": "user-1",
                "total_amount": "4.25",
                "payment_method": "HUSKYBUCKS",
                "estimated_prep_minutes": 5,
                "created_at": "2026-11-30T16:10:00+00:00",
            },
        ],
        "order_items": [
            {
                "id": "item-1",
                "order_id": "ord-1",
                "menu_item_id": "m-1",
                "item_name": "Iced Latte",
                "quantity": 1,
                "unit_price": "5.50",
                "selected_options": [],
                "notes": None,
                "line_no": 1,
            },
            {
                "id": "item-2",
                "order_id": "ord-2",
                "menu_item_id": "m-2",
                "item_name": "Bagel",
                "quantity": 2,
                "unit_price": "3.50",
                "selected_options": [],
                "notes": "Toasted",
                "line_no": 1,
            },
            {
                "id": "item-3",
                "order_id": "ord-3",
                "menu_item_id": "m-3",
                "item_name": "Espresso",
                "quantity": 1,
                "unit_price": "4.25",
                "selected_options": [],
                "notes": None,
                "line_no": 1,
            },
        ],
    }


def test_get_queue_all_locations_batches_queries(monkeypatch):
    fake = FakeQueueSupabase(_sample_tables())
    monkeypatch.setattr(orders_routes, "get_supabase_client", lambda: fake)

    client = TestClient(app)
    operator = token_for(client, "operator")
    response = client.get("/api/orders/queue", headers={"Authorization": f"Bearer {operator}"})

    assert response.status_code == 200
    body = response.json()
    assert body["location_id"] is None
    assert [o["order_id"] for o in body["received"]] == ["ord-1"]
    assert [o["order_id"] for o in body["prepping"]] == ["ord-2"]
    assert [o["order_id"] for o in body["ready"]] == ["ord-3"]
    assert body["received"][0]["location_name"] == "Beanery"
    assert body["prepping"][0]["items"][0]["item_name"] == "Bagel"
    # Constant 4 queries regardless of order count (orders, locations, order_items, profiles)
    assert fake.table_calls == ["orders", "locations", "order_items", "profiles"]


def test_get_queue_filtered_by_location(monkeypatch):
    fake = FakeQueueSupabase(_sample_tables())
    monkeypatch.setattr(orders_routes, "get_supabase_client", lambda: fake)

    client = TestClient(app)
    operator = token_for(client, "operator")
    response = client.get("/api/orders/queue?location_id=loc-2", headers={"Authorization": f"Bearer {operator}"})

    assert response.status_code == 200
    body = response.json()
    assert body["location_id"] == "loc-2"
    assert body["received"] == []
    assert [o["order_id"] for o in body["prepping"]] == ["ord-2"]
    assert body["ready"] == []
