import uuid
from typing import List
from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session
from app.infrastructure.database.session import get_db
from app.infrastructure.database.models import User, Device, Permission
from app.infrastructure.security.auth import get_current_user
from app.application.dto import DeviceCreate, DeviceResponse

router = APIRouter()

@router.get("", response_model=List[DeviceResponse])
def list_devices(
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    Lists registered user devices.
    """
    return db.query(Device).filter(Device.user_id == current_user.id).all()

@router.post("", response_model=DeviceResponse, status_code=status.HTTP_201_CREATED)
def register_device(
    device_in: DeviceCreate,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    Registers a new mobile/desktop device nodes.
    """
    existing = db.query(Device).filter(
        Device.hardware_id == device_in.hardware_id,
        Device.user_id == current_user.id
    ).first()
    if existing:
        return existing

    device_id = f"dev_{uuid.uuid4().hex[:12]}"
    device = Device(
        id=device_id,
        user_id=current_user.id,
        device_name=device_in.device_name,
        system_version=device_in.system_version,
        hardware_id=device_in.hardware_id
    )
    db.add(device)
    db.commit()
    db.refresh(device)
    return device

@router.get("/permissions", status_code=status.HTTP_200_OK)
def get_permissions_status(
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    Gathers list of central hardware authorization settings (Camera, Mic, GPS, Files).
    """
    perms = db.query(Permission).filter(Permission.user_id == current_user.id).all()
    return [{"resource": p.resource, "is_granted": p.is_granted} for p in perms]

@router.post("/permissions/grant", status_code=status.HTTP_200_OK)
def update_permission(
    resource: str,
    is_granted: bool,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    Modifies system authorizations.
    """
    perm = db.query(Permission).filter(
        Permission.user_id == current_user.id,
        Permission.resource == resource
    ).first()

    if not perm:
        perm = Permission(
            id=f"perm_{uuid.uuid4().hex[:12]}",
            user_id=current_user.id,
            resource=resource,
            action="access",
            is_granted=is_granted
        )
        db.add(perm)
    else:
        perm.is_granted = is_granted

    db.commit()
    return {"resource": resource, "is_granted": is_granted}
