import datetime
from typing import List, Dict, Any
from fastapi import APIRouter, Depends, HTTPException, Query, status
from pydantic import BaseModel
from sqlalchemy.orm import Session
from app.infrastructure.database.session import get_db
from app.infrastructure.database.models import (
    User, Project, Task, Memory, Message, Device, Permission, Session as UserSession, AutomationRule
)
from app.infrastructure.security.auth import get_current_user, RoleChecker
from app.security.threat_detector import ThreatDetector
from app.security.key_rotator import KeyRotator
from app.infrastructure.workers.tasks import log_audit_action

router = APIRouter()

class KeyRotationRequest(BaseModel):
    old_key: str
    new_key: str

class BiometricSetupRequest(BaseModel):
    public_key_pem: str

@router.get("/threats", status_code=status.HTTP_200_OK)
def get_threat_assessment(
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    Analyzes logs and sessions for brute-force attacks or session hijacking concurrent IPs.
    """
    hijacking_threats = ThreatDetector.detect_session_hijacking(db, current_user.id)
    brute_force_active = ThreatDetector.detect_brute_force(db, current_user.email)
    
    threats = list(hijacking_threats)
    if brute_force_active:
        threats.append({
            "type": "Brute Force Detected",
            "severity": "CRITICAL",
            "details": f"Multiple failed login attempts within 10 minutes for {current_user.email}."
        })
        
    log_audit_action.delay(current_user.id, "Security Threat Assessment", "INFO", {"threats_count": len(threats)})
    return {
        "status": "SECURE" if not threats else "WARNING",
        "threats": threats,
        "assessment_timestamp": datetime.datetime.utcnow()
    }

@router.post("/rotate-keys", status_code=status.HTTP_200_OK)
def trigger_token_key_rotation(
    request: KeyRotationRequest,
    current_user: User = Depends(get_current_user),
    admin_check: User = Depends(RoleChecker(allowed_roles=["admin"])),
    db: Session = Depends(get_db)
):
    """
    Enforces secret updates, re-encrypting existing session keys. (Requires Admin RBAC).
    """
    try:
        rotated = KeyRotator.rotate_session_tokens(db, request.old_key, request.new_key)
        log_audit_action.delay(current_user.id, "Cryptographic Key Rotation", "INFO", {"rotated_sessions": rotated})
        return {
            "status": "SUCCESS",
            "rotated_sessions_count": rotated,
            "message": "Key rotation process completed successfully."
        }
    except Exception as e:
        raise HTTPException(status_code=400, detail=f"Key rotation failed: {str(e)}")

@router.post("/biometric-setup", status_code=status.HTTP_200_OK)
def setup_biometric_credential(
    request: BiometricSetupRequest,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    Registers a new public biometric signature key to secure logins.
    """
    user = db.query(User).filter(User.id == current_user.id).first()
    if not user:
        raise HTTPException(status_code=404, detail="User not found")
        
    user.biometric_public_key = request.public_key_pem
    db.commit()
    log_audit_action.delay(current_user.id, "Biometrics Credentials Setup", "INFO", {})
    return {"message": "Biometrics public key credential updated successfully."}

@router.get("/gdpr/export", status_code=status.HTTP_200_OK)
def export_user_data_portability(
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    GDPR Article 20: Aggregates and returns all user-related records for data portability.
    """
    user_id = current_user.id
    
    projects = db.query(Project).filter(Project.user_id == user_id).all()
    memories = db.query(Memory).filter(Memory.user_id == user_id).all()
    messages = db.query(Message).filter(Message.user_id == user_id).all()
    devices = db.query(Device).filter(Device.user_id == user_id).all()
    automations = db.query(AutomationRule).filter(AutomationRule.user_id == user_id).all()

    export_bundle = {
        "user_profile": {
            "email": current_user.email,
            "full_name": current_user.full_name,
            "role": current_user.role,
            "created_at": current_user.created_at.isoformat()
        },
        "projects": [
            {
                "name": p.name,
                "description": p.description,
                "color": p.color,
                "created_at": p.created_at.isoformat(),
                "tasks": [{"name": t.name, "priority": t.priority, "completed": t.is_completed} for t in p.tasks]
            }
            for p in projects
        ],
        "memories": [{"type": m.type, "text": m.text, "tags": m.tags, "created_at": m.created_at.isoformat()} for m in memories],
        "messages": [{"sender": msg.sender_type, "content": msg.content, "created_at": msg.created_at.isoformat()} for msg in messages],
        "devices": [{"name": d.device_name, "platform": d.platform} for d in devices if hasattr(d, 'platform')],
        "automations": [{"name": a.name, "trigger": a.trigger, "actions": a.actions} for a in automations]
    }
    
    log_audit_action.delay(current_user.id, "GDPR Data Portability Export", "INFO", {})
    return export_bundle

@router.delete("/gdpr/delete", status_code=status.HTTP_200_OK)
def delete_user_account_forgotten(
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    GDPR Article 17: Performs complete cascading purge of user metadata (Right to be Forgotten).
    """
    user_id = current_user.id
    
    # Delete User (cascades sessions, projects, memories, notifications, permissions, automations)
    user = db.query(User).filter(User.id == user_id).first()
    db.delete(user)
    db.commit()
    
    return {"message": "Account and all associated GDPR personal records permanently purged."}
