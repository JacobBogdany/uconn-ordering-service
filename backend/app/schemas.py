from datetime import datetime
from typing import Literal

from pydantic import BaseModel, ConfigDict, Field


DemoPersona = Literal["student", "student2", "tester", "operator"]
PresetDemoPersona = Literal["student", "student2", "operator"]
AppRole = Literal["student", "staff"]


class DemoLoginRequest(BaseModel):
    model_config = ConfigDict(extra="forbid")

    persona: PresetDemoPersona


class DemoAccountCreateRequest(BaseModel):
    model_config = ConfigDict(extra="forbid")

    display_name: str = Field(min_length=2, max_length=60)


class AuthRegisterRequest(BaseModel):
    model_config = ConfigDict(extra="forbid")

    display_name: str = Field(min_length=2, max_length=60)
    email: str = Field(min_length=5, max_length=254)
    password: str = Field(min_length=6, max_length=128)


class AuthLoginRequest(BaseModel):
    model_config = ConfigDict(extra="forbid")

    email: str = Field(min_length=5, max_length=254)
    password: str = Field(min_length=1, max_length=128)
    expected_role: AppRole | None = None


class DemoLoginResponse(BaseModel):
    access_token: str
    token_type: Literal["bearer"] = "bearer"
    persona: DemoPersona
    role: AppRole
    user_id: str
    display_name: str
    expires_at: datetime


class HealthResponse(BaseModel):
    status: Literal["ok"] = "ok"
    service: str = "HuskyBite API"
    supabase_configured: bool = Field(
        description="True when both Supabase URL and server-side service key are configured."
    )
