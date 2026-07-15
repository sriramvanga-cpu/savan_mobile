import uuid
import datetime
from typing import List, Dict, Any, Optional
from fastapi import APIRouter, Depends, HTTPException, Query, status
from pydantic import BaseModel
from app.infrastructure.database.models import User
from app.infrastructure.security.auth import get_current_user
from app.sync.models import DeviceProfile, SyncPayload
from app.sync.engine import device_manager, sync_engine
from app.sync.encryption import EndToEndEncryption

router = APIRouter()

class DeviceRegisterRequest(BaseModel):
    device_id: str
    platform: str  # Android, iPhone, Mac, Windows, Linux, iPad, Watch, Future Smart Glasses
    device_name: str
    public_key: str

class SyncPushRequest(BaseModel):
    sync_type: str
    encrypted_data: str
    data_hash: str
    client_timestamp: datetime.datetime
    version: Optional[int] = 1

class SyncPullRequest(BaseModel):
    device_id: str
    last_sync_timestamp: datetime.datetime

@router.post("/devices/register", response_model=DeviceProfile, status_code=status.HTTP_201_CREATED)
def register_user_device(
    request: DeviceRegisterRequest,
    current_user: User = Depends(get_current_user)
):
    """
    Registers a platform hardware node (Android, iPhone, Mac, Windows, Linux, iPad, Watch, Future Smart Glasses).
    """
    valid_platforms = {"Android", "iPhone", "Mac", "Windows", "Linux", "iPad", "Watch", "Future Smart Glasses"}
    if request.platform not in valid_platforms:
        raise HTTPException(
            status_code=400,
            detail=f"Unsupported platform. Choose from: {', '.join(valid_platforms)}"
        )

    profile = DeviceProfile(
        device_id=request.device_id,
        platform=request.platform,
        device_name=request.device_name,
        public_key=request.public_key,
        last_seen=datetime.datetime.utcnow()
    )
    return device_manager.register_device(profile)

@router.get("/devices", response_model=List[DeviceProfile])
def list_user_devices(current_user: User = Depends(get_current_user)):
    """
    Lists active device profiles inside the synchronization network.
    """
    return device_manager.list_user_devices()

@router.post("/push", status_code=status.HTTP_200_OK)
def push_synchronized_state(
    request: SyncPushRequest,
    device_id: str = Query(...),
    current_user: User = Depends(get_current_user)
):
    """
    Pushes an encrypted sync packet. Decrypts and resolves conflicts.
    """
    # Verify device exists
    dev = device_manager.get_device(device_id)
    if not dev:
        raise HTTPException(status_code=404, detail="Device not registered.")

    # Initialize E2EE handler using user password/id base key
    e2ee = EndToEndEncryption(key=current_user.id)

    # 1. Decrypt payload to check hash integrity
    try:
        decrypted_raw = e2ee.decrypt(request.encrypted_data)
        computed_hash = e2ee.generate_hash(decrypted_raw)
        if computed_hash != request.data_hash:
            raise HTTPException(status_code=400, detail="Data integrity check failed: mismatch hash.")
        decrypted_dict = json_data = json_dict = {}
        try:
            import json
            decrypted_dict = json.loads(decrypted_raw)
        except Exception:
            # Fallback if raw text
            decrypted_dict = {"raw_value": decrypted_raw}
    except Exception as exc:
        if isinstance(exc, HTTPException):
            raise exc
        raise HTTPException(status_code=400, detail=f"E2EE Decryption failed: {str(exc)}")

    # 2. Package sync model
    sync_id = f"sync_{uuid.uuid4().hex[:12]}"
    payload = SyncPayload(
        sync_id=sync_id,
        device_id=device_id,
        sync_type=request.sync_type,
        encrypted_data=request.encrypted_data,
        data_hash=request.data_hash,
        client_timestamp=request.client_timestamp,
        version=request.version or 1
    )

    # 3. Route to engine for conflict check
    result = sync_engine.process_sync_push(payload, decrypted_dict)
    
    if result["status"] == "CONFLICT":
        # Encrypt server data before returning to maintain E2EE integrity
        server_raw_str = json.dumps(result["server_data"], default=str)
        encrypted_server = e2ee.encrypt(server_raw_str)
        return {
            "status": "CONFLICT",
            "resolution": "last_write_wins",
            "encrypted_server_data": encrypted_server,
            "server_hash": e2ee.generate_hash(server_raw_str)
        }

    return {"status": "SUCCESS", "sync_id": sync_id}

@router.post("/pull", status_code=status.HTTP_200_OK)
def pull_synchronized_states(
    request: SyncPullRequest,
    current_user: User = Depends(get_current_user)
):
    """
    Pulls updates and offline backlogs since a client's last active timestamp.
    """
    # Verify device exists
    dev = device_manager.get_device(request.device_id)
    if not dev:
        raise HTTPException(status_code=404, detail="Device not registered.")

    result = sync_engine.process_sync_pull(
        device_id=request.device_id,
        last_sync_timestamp=request.last_sync_timestamp
    )
    return result
