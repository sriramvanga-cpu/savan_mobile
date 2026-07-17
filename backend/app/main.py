from fastapi import FastAPI, Depends, Request
from fastapi.staticfiles import StaticFiles
from fastapi.middleware.cors import CORSMiddleware
from fastapi.middleware.gzip import GZipMiddleware
from slowapi import Limiter, _rate_limit_exceeded_handler
from slowapi.util import get_remote_address
from slowapi.errors import RateLimitExceeded

from app.infrastructure.config import settings
from app.infrastructure.database.session import engine, Base
from app.api.endpoints import auth, projects, memories, automations, devices, analytics, conversation, agents, sync, security, plugins

# Initialize Rate Limiter
limiter = Limiter(key_func=get_remote_address)

# Create database tables automatically in Dev/Testing environments
try:
    Base.metadata.create_all(bind=engine)
except Exception:
    pass

# Instantiate FastAPI application
app = FastAPI(
    title=settings.APP_NAME,
    description="Savaan Ambient Intelligence Production Backend API",
    version="1.0.0",
    openapi_url=f"{settings.API_V1_STR}/openapi.json",
    docs_url=f"{settings.API_V1_STR}/docs",
    redoc_url=f"{settings.API_V1_STR}/redoc",
)

# Rate Limiter setup
app.state.limiter = limiter
app.add_exception_handler(RateLimitExceeded, _rate_limit_exceeded_handler)

def get_allowed_cors_origins() -> list[str]:
    app_env = getattr(settings, "APP_ENV", "development").strip().lower()
    raw_origins = getattr(settings, "ALLOWED_CORS_ORIGINS", "")
    
    origins = [origin.strip() for origin in raw_origins.split(",") if origin.strip()] if raw_origins else []
    
    if not origins:
        if app_env == "production":
            raise ValueError("In production mode (APP_ENV=production), ALLOWED_CORS_ORIGINS must be explicitly configured and cannot be empty or '*'.")
        return ["http://localhost:3000", "http://localhost:8000", "http://127.0.0.1:3000", "http://127.0.0.1:8000"]
    
    if app_env == "production" and "*" in origins:
        raise ValueError("In production mode (APP_ENV=production), ALLOWED_CORS_ORIGINS cannot contain '*'.")
        
    return origins

app.add_middleware(
    CORSMiddleware,
    allow_origins=get_allowed_cors_origins(),
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)
app.add_middleware(GZipMiddleware, minimum_size=1000)

# Root Endpoint
@app.get("/")
def read_root():
    return {
        "status": "online",
        "service": settings.APP_NAME,
        "telemetry_state": "normal"
    }

# Mount static legal policies directory
import os
static_dir = os.path.join(os.path.dirname(__file__), "static")
if os.path.exists(static_dir):
    app.mount("/static", StaticFiles(directory=static_dir), name="static")

# Register API routers
app.include_router(auth.router, prefix=f"{settings.API_V1_STR}/auth", tags=["Authentication"])
app.include_router(projects.router, prefix=f"{settings.API_V1_STR}/projects", tags=["Projects & Tasks"])
app.include_router(memories.router, prefix=f"{settings.API_V1_STR}/memories", tags=["Memories Core"])
app.include_router(automations.router, prefix=f"{settings.API_V1_STR}/automations", tags=["Automations"])
app.include_router(devices.router, prefix=f"{settings.API_V1_STR}/devices", tags=["Devices & Permissions"])
app.include_router(analytics.router, prefix=f"{settings.API_V1_STR}/analytics", tags=["Analytics & Privacy"])
app.include_router(conversation.router, prefix=f"{settings.API_V1_STR}/conversation", tags=["Realtime Conversation"])
app.include_router(agents.router, prefix=f"{settings.API_V1_STR}/agents", tags=["AI Agents Platform"])
app.include_router(sync.router, prefix=f"{settings.API_V1_STR}/sync", tags=["Device Synchronization"])
app.include_router(security.router, prefix=f"{settings.API_V1_STR}/security", tags=["Enterprise Security"])
app.include_router(plugins.router, prefix=f"{settings.API_V1_STR}/plugins", tags=["Plugins Platform"])
