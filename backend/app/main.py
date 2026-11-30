import logging

from fastapi import FastAPI, Request, status
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
import httpx
try:
    from postgrest.exceptions import APIError
except ImportError:  # pragma: no cover
    APIError = None

from app.api.router import api_router
from app.config import get_settings

logger = logging.getLogger(__name__)

settings = get_settings()
app = FastAPI(title=settings.app_name, version="0.1.0")

app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.cors_origins,
    allow_origin_regex=r"https://.*\.onrender\.com",
    allow_credentials=True,
    allow_methods=["GET", "POST", "PATCH", "OPTIONS"],
    allow_headers=["*"],
)


@app.exception_handler(httpx.RequestError)
async def httpx_exception_handler(request: Request, exc: httpx.RequestError):
    logger.error("Supabase connection error: %s", exc)
    return JSONResponse(
        status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
        content={
            "code": "DOWNSTREAM_UNAVAILABLE",
            "message": "Supabase database is unreachable or paused. Check project status in the Supabase dashboard.",
            "detail": str(exc),
        },
    )


if APIError:
    @app.exception_handler(APIError)
    async def postgrest_exception_handler(request: Request, exc: APIError):
        logger.error("Supabase API error: %s", exc)
        return JSONResponse(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            content={
                "code": "DATABASE_ERROR",
                "message": getattr(exc, "message", str(exc)),
                "details": getattr(exc, "details", None),
                "hint": getattr(exc, "hint", None),
            },
        )


@app.exception_handler(Exception)
async def global_exception_handler(request: Request, exc: Exception):
    logger.exception("Unhandled server error: %s", exc)
    return JSONResponse(
        status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
        content={
            "code": "INTERNAL_SERVER_ERROR",
            "message": "An internal server error occurred.",
            "detail": str(exc),
        },
    )


app.include_router(api_router)


