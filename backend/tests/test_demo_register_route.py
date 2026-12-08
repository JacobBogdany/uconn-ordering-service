from fastapi.testclient import TestClient

from app.api.routes import demo as demo_routes
from app.main import app


class FakeProfilesQuery:
    def __init__(self, profiles):
        self.profiles = profiles
        self._rows = list(profiles)
        self._insert_payload = None

    def select(self, *_):
        return self

    def eq(self, column, value):
        self._rows = [r for r in self._rows if r.get(column) == value]
        return self

    def ilike(self, column, pattern):
        needle = pattern.replace("\\_", "_").replace("\\%", "%").replace("\\\\", "\\").lower()
        self._rows = [r for r in self._rows if str(r.get(column, "")).lower() == needle]
        return self

    def order(self, column):
        self._rows = sorted(self._rows, key=lambda r: r.get(column, ""))
        return self

    def limit(self, n):
        self._rows = self._rows[:n]
        return self

    def insert(self, payload):
        self._insert_payload = payload
        return self

    def execute(self):
        if self._insert_payload is not None:
            self.profiles.append(self._insert_payload)
            return type("Result", (), {"data": [self._insert_payload]})()
        return type("Result", (), {"data": self._rows})()


class FakeAdminAuth:
    def __init__(self):
        self.created = []

    def create_user(self, payload):
        user_id = f"user-{len(self.created) + 1}"
        self.created.append(payload)
        return type("AuthRes", (), {"user": type("User", (), {"id": user_id})()})()


class FakeDemoSupabase:
    def __init__(self, profiles=None):
        self.profiles = list(profiles or [])
        self.admin = FakeAdminAuth()
        self.auth = type("Auth", (), {"admin": self.admin})()

    def table(self, name):
        assert name == "profiles"
        return FakeProfilesQuery(self.profiles)


def test_register_creates_new_account_when_name_unused(monkeypatch):
    fake = FakeDemoSupabase()
    monkeypatch.setattr(demo_routes, "get_supabase_client", lambda: fake)

    client = TestClient(app)
    res = client.post("/api/demo/register", json={"display_name": "Alex Husky"})
    assert res.status_code == 201
    body = res.json()
    assert body["user_id"] == "user-1"
    assert body["display_name"] == "Alex Husky"
    assert body["role"] == "student"
    assert len(fake.admin.created) == 1
    assert len(fake.profiles) == 1


def test_register_reuses_existing_account_case_insensitive(monkeypatch):
    fake = FakeDemoSupabase(
        profiles=[
            {
                "id": "existing-uuid-123",
                "display_name": "Alex Husky",
                "role": "student",
                "created_at": "2026-12-01T10:00:00Z",
            }
        ]
    )
    monkeypatch.setattr(demo_routes, "get_supabase_client", lambda: fake)

    client = TestClient(app)
    res = client.post("/api/demo/register", json={"display_name": "  alex husky  "})
    assert res.status_code == 200
    body = res.json()
    assert body["user_id"] == "existing-uuid-123"
    assert body["display_name"] == "Alex Husky"
    assert body["role"] == "student"
    assert fake.admin.created == []
    assert len(fake.profiles) == 1
