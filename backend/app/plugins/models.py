from typing import List, Dict, Any, Optional
from pydantic import BaseModel, Field
import datetime

class PluginManifest(BaseModel):
    plugin_id: str
    name: str
    version: str = "1.0.0"
    description: str
    author: str
    required_permissions: List[str] = Field(default_factory=list)  # read_tasks, write_messages, etc.
    entrypoint: str

class PluginStoreItem(BaseModel):
    manifest: PluginManifest
    rating: float = 5.0
    install_count: int = 0
    is_installed: bool = False

class PluginPermissionGrant(BaseModel):
    plugin_id: str
    user_id: str
    granted_permissions: List[str] = Field(default_factory=list)
    updated_at: datetime.datetime = Field(default_factory=datetime.datetime.utcnow)
