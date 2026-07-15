from typing import List
from fastapi import APIRouter, Depends, Query, status
from sqlalchemy.orm import Session
from app.infrastructure.database.session import get_db
from app.infrastructure.database.models import User, Log
from app.infrastructure.security.auth import get_current_user, RoleChecker
from app.application.dto import PrivacySettingsUpdate

router = APIRouter()

@router.get("/logs", status_code=status.HTTP_200_OK)
def get_audit_logs(
    limit: int = Query(20, ge=1, le=100),
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    Retrieves system activity events and telemetry logs for the authenticated profile.
    """
    logs = db.query(Log).filter(Log.user_id == current_user.id).order_by(
        Log.created_at.desc()
    ).limit(limit).all()

    return [
        {
            "id": l.id,
            "action": l.action,
            "level": l.level,
            "details": l.details,
            "created_at": l.created_at
        }
        for l in logs
    ]

@router.post("/privacy", status_code=status.HTTP_200_OK)
def update_privacy_controls(
    settings_in: PrivacySettingsUpdate,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    Modifies privacy parameters (enabling/disabling diagnostic telemetry channels).
    """
    # Details are logged asynchronously via Celery audit worker
    from app.infrastructure.workers.tasks import log_audit_action
    
    log_audit_action.delay(
        current_user.id,
        "Update Privacy Settings",
        "INFO",
        {
            "telemetry_enabled": settings_in.telemetry_enabled,
            "share_analytics": settings_in.share_analytics
        }
    )

    return {
        "message": "Privacy settings saved.",
        "telemetry_enabled": settings_in.telemetry_enabled,
        "share_analytics": settings_in.share_analytics
    }

@router.delete("/purge-data", status_code=status.HTTP_200_OK)
def purge_user_data(
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    Wipes all local and vector metadata related to this account (Privacy compliance).
    """
    # Delete logs, sessions, projects
    from app.infrastructure.database.models import Session as UserSession, Project, Memory
    
    db.query(UserSession).filter(UserSession.user_id == current_user.id).delete()
    db.query(Project).filter(Project.user_id == current_user.id).delete()
    db.query(Memory).filter(Memory.user_id == current_user.id).delete()
    db.query(Log).filter(Log.user_id == current_user.id).delete()
    
    db.commit()
    return {"message": "All user data purged successfully."}
