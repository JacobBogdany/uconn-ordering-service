import logging
import re

from fastapi import APIRouter, HTTPException, status
import httpx

from app.config import get_settings
from app.database import get_supabase_client, normalize_supabase_url
from app.schemas import AuthLoginRequest, AuthRegisterRequest, DemoLoginResponse
from app.security.demo_sessions import issue_user_session

router = APIRouter(prefix="/auth", tags=["auth"])
logger = logging.getLogger(__name__)

EMAIL_PATTERN = re.compile(r"^[^@\s]+@[^@\s]+\.[^@\s]+$")


def _require_auth_prereqs():
    settings = get_settings()
    if len(settings.demo_session_secret.strip()) < 32:
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="Session signing secret is not configured.",
        )
    client = get_supabase_client()
    if client is None:
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="Authentication requires a connected Supabase database.",
        )
    return settings, client


def _verify_supabase_password(
    supabase_url: str,
    service_role_key: str,
    email: str,
    password: str,
) -> str:
    """Verify email/password via Supabase Auth without mutating the shared client."""
    base_url = normalize_supabase_url(supabase_url)
    response = httpx.post(
        f"{base_url}/auth/v1/token?grant_type=password",
        headers={
            "apikey": service_role_key,
            "Content-Type": "application/json",
        },
        json={"email": email, "password": password},
        timeout=10.0,
    )
    if response.status_code in (400, 401):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid email or password.",
        )
    if not response.is_success:
        logger.error("Supabase auth token check failed (%s): %s", response.status_code, response.text)
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="Authentication service is temporarily unavailable.",
        )
    user = response.json().get("user") or {}
    user_id = user.get("id")
    if not user_id:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid email or password.",
        )
    return str(user_id)


@router.post("/register", response_model=DemoLoginResponse, status_code=status.HTTP_201_CREATED)
def register_student(payload: AuthRegisterRequest) -> DemoLoginResponse:
    """Create a new student account (admin/worker accounts cannot be self-created)."""
    _, client = _require_auth_prereqs()

    display_name = payload.display_name.strip()
    if len(display_name) < 2:
        raise HTTPException(status_code=422, detail="Enter a name with at least two characters.")

    email = payload.email.strip().lower()
    if not EMAIL_PATTERN.match(email):
        raise HTTPException(status_code=422, detail="Enter a valid email address.")

    user_id: str | None = None
    try:
        auth_response = client.auth.admin.create_user(
            {
                "email": email,
                "password": payload.password,
                "email_confirm": True,
                "user_metadata": {"display_name": display_name},
            }
        )
        user_id = str(auth_response.user.id)
        client.table("profiles").insert(
            {
                "id": user_id,
                "display_name": display_name,
                "email": email,
                "role": "student",
                "huskybucks_balance": 50.00,
                "flex_passes": 10,
                "dining_points": 120,
            }
        ).execute()
    except Exception as exc:
        if user_id:
            try:
                client.auth.admin.delete_user(user_id)
            except Exception:
                logger.exception("Failed to clean up incomplete student account %s", user_id)
        msg = str(exc).lower()
        if "already" in msg and ("registered" in msg or "exists" in msg):
            raise HTTPException(
                status_code=status.HTTP_409_CONFLICT,
                detail="An account with this email already exists. Please sign in instead.",
            ) from exc
        logger.exception("Unable to register student account")
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="Could not create the account. Check Supabase connectivity and try again.",
        ) from exc

    token, user_id, role, expires_at = issue_user_session(user_id, "student", display_name)
    return DemoLoginResponse(
        access_token=token,
        persona="student",
        role=role,
        user_id=user_id,
        display_name=display_name,
        expires_at=expires_at,
    )


@router.post("/login", response_model=DemoLoginResponse)
def login_with_password(payload: AuthLoginRequest) -> DemoLoginResponse:
    """Sign in as a student or admin/worker using Supabase email + password."""
    settings, client = _require_auth_prereqs()
    email = payload.email.strip().lower()
    if not EMAIL_PATTERN.match(email):
        raise HTTPException(status_code=422, detail="Enter a valid email address.")

    user_id = _verify_supabase_password(
        settings.supabase_url or "",
        settings.supabase_service_role_key or "",
        email,
        payload.password,
    )

    rows = (
        client.table("profiles")
        .select("id, display_name, role")
        .eq("id", user_id)
        .limit(1)
        .execute()
        .data
        or []
    )
    if not rows:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Account profile not found. Ensure a profile row exists in Supabase.",
        )

    profile = rows[0]
    role = profile.get("role")
    if role not in ("student", "staff"):
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail="Unsupported account role.")

    if payload.expected_role and role != payload.expected_role:
        if payload.expected_role == "staff":
            raise HTTPException(
                status_code=status.HTTP_403_FORBIDDEN,
                detail="This account does not have admin/worker access.",
            )
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Use the Admin / Worker login tab for staff accounts.",
        )

    display_name = str(profile.get("display_name") or email)
    token, user_id, resolved_role, expires_at = issue_user_session(user_id, role, display_name)
    return DemoLoginResponse(
        access_token=token,
        persona="operator" if resolved_role == "staff" else "student",
        role=resolved_role,
        user_id=user_id,
        display_name=display_name,
        expires_at=expires_at,
    )
