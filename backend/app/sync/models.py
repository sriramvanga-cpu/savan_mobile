from typing import Any, Dict, List, Optional
from pydantic import BaseModel, Field
import datetime

class DeviceProfile(BaseModel):
    device_id: str = Field(..., description="Unique hardware UUID")
    platform: str = Field(..., description="Android, iPhone, Mac, Windows, Linux, iPad, Watch, Future Smart Glasses")
    device_name: str
    public_key: str = Field(..., description="E2EE public key for this device")
    last_seen: datetime.datetime = Field(default_factory=datetime.datetime.utcnow)
    is_active: bool = True

class SyncPayload(BaseModel):
    sync_id: str
    device_id: str
    sync_type: str  # clipboard, file, conversation, memory, notification, project, session
    encrypted_data: str = Field(..., description="AES/Fernet encrypted base64 payload")
    data_hash: str = Field(..., description="SHA-256 integrity hash")
    client_timestamp: datetime.datetime
    version: int = 1

class SyncConflict(BaseModel):
    conflict_id: str
    sync_type: str
    client_data: Dict[str, Any]
    server_data: Dict[str, Any]
    resolved_by: str = "last_write_wins"  # last_write_wins, merge, client_wins
