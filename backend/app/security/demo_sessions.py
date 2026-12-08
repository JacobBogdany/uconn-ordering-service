from datetime import UTC, datetime, timedelta
from typing import Any
from uuid import UUID

from itsdangerous import BadSignature, SignatureExpired, URLSafeTimedSerializer

from app.config import get_settings
from app.schemas import AppRole, DemoPersona

DEMO_SESSION_SALT = "huskybite.demo-session.v1"


def _serializer() -> URLSafeTimedSerializer:
    secret = get_settings().demo_session_secret
    if not secret:
        raise RuntimeError("DEMO_SESSION_SECRET must be configured when demo mode is enabled.")
    return URLSafeTimedSerializer(secret_key=secret, salt=DEMO_SESSION_SALT)


def issue_demo_session(
    persona: DemoPersona,
    user_id: str | None = None,
    display_name: str | None = None,
) -> tuple[str, str, AppRole, datetime]:
    settings = get_settings()
    token_type = "demo"
    if persona == "tester":
        if not user_id or not display_name:
            raise RuntimeError("Tester sessions require a created student profile.")
        role: AppRole = "student"
        token_type = "tester_demo"
    elif persona == "student":
        user_id = settings.demo_student_user_id
        role: AppRole = "student"
        display_name = "Demo Student"
    elif persona == "student2":
        user_id = settings.demo_second_student_user_id
        role = "student"
        display_name = "Demo Student 2"
    else:
        user_id = settings.demo_operator_user_id
        role = "staff"
        display_name = "Demo Operator"

    expires_at = datetime.now(UTC) + timedelta(minutes=settings.demo_session_ttl_minutes)
    token = _serializer().dumps(
        {
            "sub": user_id,
            "persona": persona,
            "role": role,
            "display_name": display_name,
            "exp": int(expires_at.timestamp()),
            "token_type": token_type,
        }
    )
    return token, user_id, role, expires_at


def issue_user_session(
    user_id: str,
    role: AppRole,
    display_name: str,
) -> tuple[str, str, AppRole, datetime]:
    settings = get_settings()
    persona: DemoPersona = "operator" if role == "staff" else "student"
    expires_at = datetime.now(UTC) + timedelta(minutes=settings.demo_session_ttl_minutes)
    token = _serializer().dumps(
        {
            "sub": user_id,
            "persona": persona,
            "role": role,
            "display_name": display_name,
            "exp": int(expires_at.timestamp()),
            "token_type": "user_auth",
        }
    )
    return token, user_id, role, expires_at


def verify_demo_session(token: str) -> dict[str, Any] | None:
    settings = get_settings()
    try:
        claims = _serializer().loads(
            token,
            max_age=settings.demo_session_ttl_minutes * 60,
        )
    except (BadSignature, SignatureExpired, RuntimeError):
        return None

    if claims.get("role") not in {"student", "staff"}:
        return None
    if claims.get("token_type") == "user_auth":
        try:
            UUID(str(claims.get("sub")))
        except (ValueError, TypeError, AttributeError):
            return None
        if claims.get("display_name"):
            return claims
        return None
    if not settings.demo_mode:
        return None
    if claims.get("token_type") == "tester_demo":
        try:
            UUID(str(claims.get("sub")))
        except (ValueError, TypeError, AttributeError):
            return None
        if claims.get("persona") == "tester" and claims.get("role") == "student" and claims.get("display_name"):
            return claims
        return None
    if claims.get("token_type") != "demo":
        return None
    allowed_sessions = {
        (settings.demo_student_user_id, "student", "student"),
        (settings.demo_second_student_user_id, "student2", "student"),
        (settings.demo_operator_user_id, "operator", "staff"),
    }
    if (claims.get("sub"), claims.get("persona"), claims.get("role")) not in allowed_sessions:
        return None
    return claims
