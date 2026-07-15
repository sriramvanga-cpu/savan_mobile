from typing import List, Optional
from pydantic import BaseModel, EmailStr, Field
import datetime

# --- TOKEN DTOs ---
class Token(BaseModel):
    access_token: str
    refresh_token: str
    token_type: str = "bearer"

class TokenPayload(BaseModel):
    sub: Optional[str] = None
    type: Optional[str] = None
    exp: Optional[int] = None

class RefreshTokenRequest(BaseModel):
    refresh_token: str

# --- USER DTOs ---
class UserCreate(BaseModel):
    email: EmailStr
    password: str
    full_name: str
    role: Optional[str] = "user"

class UserLogin(BaseModel):
    email: EmailStr
    password: str

class UserResponse(BaseModel):
    id: str
    email: EmailStr
    full_name: str
    role: str
    is_active: bool
    created_at: datetime.datetime

    class Config:
        from_attributes = True

class UserUpdate(BaseModel):
    email: Optional[EmailStr] = None
    full_name: Optional[str] = None
    password: Optional[str] = None
    biometric_public_key: Optional[str] = None

class BiometricUnlockRequest(BaseModel):
    user_id: str
    challenge_signature: str

# --- PROJECT & TASK DTOs ---
class TaskCreate(BaseModel):
    name: str
    description: Optional[str] = None
    priority: Optional[str] = "Medium"
    due_date: Optional[datetime.datetime] = None

class TaskResponse(BaseModel):
    id: str
    project_id: str
    name: str
    description: Optional[str] = None
    priority: str
    is_completed: bool
    due_date: Optional[datetime.datetime] = None
    created_at: datetime.datetime

    class Config:
        from_attributes = True

class ProjectCreate(BaseModel):
    name: str
    description: Optional[str] = None
    color: Optional[int] = 0xFF00F0FF

class ProjectResponse(BaseModel):
    id: str
    user_id: str
    name: str
    description: Optional[str] = None
    color: int
    created_at: datetime.datetime
    tasks: List[TaskResponse] = []

    class Config:
        from_attributes = True

# --- MEMORIES DTOs ---
class MemoryCreate(BaseModel):
    type: str  # Projects, People, Places, Conversations, Files, Meetings, Tasks, Ideas, Bookmarks
    text: str
    tags: Optional[List[str]] = Field(default_factory=list)
    is_favorite: Optional[bool] = False
    is_pinned: Optional[bool] = False

class MemoryResponse(BaseModel):
    id: str
    user_id: str
    type: str
    text: str
    tags: List[str]
    is_favorite: bool
    is_pinned: bool
    created_at: datetime.datetime

    class Config:
        from_attributes = True

class MemorySearchResponse(BaseModel):
    results: List[MemoryResponse]

# --- MESSAGES & CONVERSATION DTOs ---
class MessageCreate(BaseModel):
    content: str
    agent_id: Optional[str] = None

class MessageResponse(BaseModel):
    id: str
    user_id: str
    agent_id: Optional[str] = None
    sender_type: str
    content: str
    reasoning: Optional[str] = None
    created_at: datetime.datetime

    class Config:
        from_attributes = True

# --- DEVICE DTOs ---
class DeviceCreate(BaseModel):
    device_name: str
    system_version: Optional[str] = None
    hardware_id: str

class DeviceResponse(BaseModel):
    id: str
    user_id: str
    device_name: str
    system_version: Optional[str] = None
    hardware_id: str
    registered_at: datetime.datetime

    class Config:
        from_attributes = True

# --- AUTOMATION DTOs ---
class AutomationRuleCreate(BaseModel):
    name: str
    description: Optional[str] = None
    trigger: str
    conditions: Optional[List[str]] = Field(default_factory=list)
    actions: List[str]
    is_active: Optional[bool] = True
    is_template: Optional[bool] = False

class AutomationHistoryResponse(BaseModel):
    id: str
    rule_id: str
    status: str
    log_message: str
    executed_at: datetime.datetime

    class Config:
        from_attributes = True

class AutomationRuleResponse(BaseModel):
    id: str
    user_id: str
    name: str
    description: Optional[str] = None
    trigger: str
    conditions: List[str]
    actions: List[str]
    is_active: bool
    is_template: bool
    created_at: datetime.datetime
    history: List[AutomationHistoryResponse] = []

    class Config:
        from_attributes = True

# --- NOTIFICATION DTOs ---
class NotificationResponse(BaseModel):
    id: str
    user_id: str
    title: str
    content: str
    is_read: bool
    type: str
    created_at: datetime.datetime

    class Config:
        from_attributes = True

# --- PRIVACY & SETTINGS DTOs ---
class PrivacySettingsUpdate(BaseModel):
    telemetry_enabled: bool
    share_analytics: bool
