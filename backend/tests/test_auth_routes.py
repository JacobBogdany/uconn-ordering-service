from uuid import uuid4

from fastapi.testclient import TestClient

from app.api.routes import auth as auth_routes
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
        self.users = {}

    def create_user(self, payload):
        email = payload["email"]
        if email in self.users:
            raise RuntimeError("User already registered")
        uid = str(uuid4())
        self.users[email] = {"id": uid, "password": payload["password"]}
        return type("AuthRes", (), {"user": type("User", (), {"id": uid})()})()

    def delete_user(self, user_id):
        for email, info in list(self.users.items()):
            if info["id"] == user_id:
                del self.users[email]


class FakeAuthSupabase:
    def __init__(self, profiles=None):
        self.profiles = list(profiles or [])
        self.admin = FakeAdminAuth()
        self.auth = type("Auth", (), {"admin": self.admin})()

    def table(self, name):
        assert name == "profiles"
        return FakeProfilesQuery(self.profiles)


def test_register_student_creates_student_only(monkeypatch):
    fake = FakeAuthSupabase()
    monkeypatch.setattr(auth_routes, "get_supabase_client", lambda: fake)

    client = TestClient(app)
    res = client.post(
        "/api/auth/register",
        json={"display_name": "Alex Husky", "email": "alex@uconn.edu", "password": "secret123"},
    )
    assert res.status_code == 201
    body = res.json()
    assert body["role"] == "student"
    assert body["display_name"] == "Alex Husky"
    assert fake.profiles[0]["role"] == "student"

    # Duplicate email returns 409
    dup = client.post(
        "/api/auth/register",
        json={"display_name": "Alex Husky", "email": "alex@uconn.edu", "password": "secret123"},
    )
    assert dup.status_code == 409

    # Cannot inject role on register
    bad = client.post(
        "/api/auth/register",
        json={"display_name": "Evil", "email": "evil@uconn.edu", "password": "secret123", "role": "staff"},
    )
    assert bad.status_code == 422


def test_login_student_and_admin_enforces_expected_role(monkeypatch):
    student_id = str(uuid4())
    admin_id = str(uuid4())
    fake = FakeAuthSupabase(
        profiles=[
            {"id": student_id, "display_name": "Alex Husky", "role": "student"},
            {"id": admin_id, "display_name": "Dining Admin", "role": "staff"},
        ]
    )
    monkeypatch.setattr(auth_routes, "get_supabase_client", lambda: fake)

    def fake_verify(_url, _key, email, password):
        if email == "alex@uconn.edu" and password == "studentpw":
            return student_id
        if email == "admin@uconn.edu" and password == "adminpw":
            return admin_id
        from fastapi import HTTPException
        raise HTTPException(status_code=401, detail="Invalid email or password.")

    monkeypatch.setattr(auth_routes, "_verify_supabase_password", fake_verify)

    client = TestClient(app)

    # Student login succeeds
    s_res = client.post(
        "/api/auth/login",
        json={"email": "alex@uconn.edu", "password": "studentpw", "expected_role": "student"},
    )
    assert s_res.status_code == 200
    assert s_res.json()["role"] == "student"
    assert s_res.json()["user_id"] == student_id

    # Admin login succeeds
    a_res = client.post(
        "/api/auth/login",
        json={"email": "admin@uconn.edu", "password": "adminpw", "expected_role": "staff"},
    )
    assert a_res.status_code == 200
    assert a_res.json()["role"] == "staff"
    assert a_res.json()["user_id"] == admin_id

    # Student cannot log in via Admin / Worker tab
    denied = client.post(
        "/api/auth/login",
        json={"email": "alex@uconn.edu", "password": "studentpw", "expected_role": "staff"},
    )
    assert denied.status_code == 403

    # Wrong password returns 401
    bad_pw = client.post(
        "/api/auth/login",
        json={"email": "admin@uconn.edu", "password": "wrong", "expected_role": "staff"},
    )
    assert bad_pw.status_code == 401
