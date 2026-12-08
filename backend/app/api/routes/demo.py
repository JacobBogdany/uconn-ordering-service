import logging
from uuid import uuid4

from fastapi import APIRouter, HTTPException, Response, status

from app.config import get_settings
from app.database import get_supabase_client
from app.schemas import DemoAccountCreateRequest, DemoLoginRequest, DemoLoginResponse
from app.security.demo_sessions import issue_demo_session

router = APIRouter(prefix="/demo", tags=["demo"])
logger = logging.getLogger(__name__)


@router.post("/login", response_model=DemoLoginResponse)
def login_as_demo_persona(payload: DemoLoginRequest) -> DemoLoginResponse:
    settings = get_settings()
    if not settings.demo_mode:
        raise HTTPException(status_code=404, detail="Demo login is disabled.")
    if len(settings.demo_session_secret.strip()) < 32:
        raise HTTPException(status_code=503, detail="Set a private demo signing secret with at least 32 characters.")
    try:
        token, user_id, role, expires_at = issue_demo_session(payload.persona)
    except RuntimeError as exc:
        raise HTTPException(status_code=503, detail=str(exc)) from exc

    display_name = {
        "student": "Demo Student",
        "student2": "Demo Student 2",
        "operator": "Demo Operator",
    }[payload.persona]
    return DemoLoginResponse(
        access_token=token,
        persona=payload.persona,
        role=role,
        user_id=user_id,
        display_name=display_name,
        expires_at=expires_at,
    )


@router.post("/register", response_model=DemoLoginResponse, status_code=status.HTTP_201_CREATED)
def create_tester_account(payload: DemoAccountCreateRequest, response: Response) -> DemoLoginResponse:
    """Create a passwordless student account or sign back into an existing one by name."""
    settings = get_settings()
    if not settings.demo_mode:
        raise HTTPException(status_code=404, detail="Demo account creation is disabled.")
    if len(settings.demo_session_secret.strip()) < 32:
        raise HTTPException(status_code=503, detail="Demo account creation is not configured.")

    client = get_supabase_client()
    if client is None:
        raise HTTPException(status_code=503, detail="Tester accounts require a connected Supabase database.")

    display_name = payload.display_name.strip()
    if len(display_name) < 2:
        raise HTTPException(status_code=422, detail="Enter a name with at least two characters.")

    escaped_name = display_name.replace("\\", "\\\\").replace("%", "\\%").replace("_", "\\_")
    try:
        existing = (
            client.table("profiles")
            .select("id, display_name")
            .eq("role", "student")
            .ilike("display_name", escaped_name)
            .order("created_at")
            .limit(1)
            .execute()
            .data
            or []
        )
    except Exception as exc:
        logger.exception("Unable to look up existing tester account")
        raise HTTPException(
            status_code=503,
            detail="Could not look up tester account. Check Supabase connectivity and try again.",
        ) from exc

    if existing:
        existing_row = existing[0]
        existing_id = str(existing_row["id"])
        existing_name = str(existing_row["display_name"])
        token, user_id, role, expires_at = issue_demo_session("tester", existing_id, existing_name)
        response.status_code = status.HTTP_200_OK
        return DemoLoginResponse(
            access_token=token,
            persona="tester",
            role=role,
            user_id=user_id,
            display_name=existing_name,
            expires_at=expires_at,
        )

    # The example.com address is unique and never receives mail; this demo account
    # has no password or email sign-in, only the short-lived signed app session.
    email = f"tester-{uuid4().hex}@example.com"
    user_id: str | None = None
    try:
        auth_response = client.auth.admin.create_user(
            {
                "email": email,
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
        token, user_id, role, expires_at = issue_demo_session("tester", user_id, display_name)
    except Exception as exc:
        if user_id:
            try:
                client.auth.admin.delete_user(user_id)
            except Exception:
                logger.exception("Failed to clean up incomplete tester account %s", user_id)
        logger.exception("Unable to create tester demo account")
        raise HTTPException(
            status_code=503,
            detail="Could not create the tester account. Check Supabase connectivity and try again.",
        ) from exc

    return DemoLoginResponse(
        access_token=token,
        persona="tester",
        role=role,
        user_id=user_id,
        display_name=display_name,
        expires_at=expires_at,
    )
