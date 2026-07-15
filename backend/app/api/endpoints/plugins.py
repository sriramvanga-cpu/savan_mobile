from typing import List, Dict, Any, Optional
from fastapi import APIRouter, Depends, HTTPException, Query, status
from pydantic import BaseModel
from app.infrastructure.database.models import User
from app.infrastructure.security.auth import get_current_user
from app.plugins.models import PluginStoreItem, PluginManifest
from app.plugins.manager import plugin_manager
from app.infrastructure.workers.tasks import log_audit_action

router = APIRouter()

class InstallRequest(BaseModel):
    plugin_id: str
    granted_permissions: List[str]

class ExecuteRequest(BaseModel):
    plugin_id: str
    action_name: str
    params: Dict[str, Any] = {}

@router.get("/store", response_model=List[PluginStoreItem])
def list_plugin_store(current_user: User = Depends(get_current_user)):
    """
    Returns available integrations inside the Savaan Plugin Store.
    """
    return plugin_manager.get_store_catalog(current_user.id)

@router.post("/install", status_code=status.HTTP_201_CREATED)
def install_store_plugin(
    request: InstallRequest,
    current_user: User = Depends(get_current_user)
):
    """
    Installs a plugin and initializes its lifecycle process. Saves granted permissions.
    """
    try:
        plugin = plugin_manager.install_plugin(
            user_id=current_user.id,
            plugin_id=request.plugin_id,
            granted_perms=request.granted_permissions
        )
        log_audit_action.delay(current_user.id, "Plugin Installation", "INFO", {"plugin_id": request.plugin_id})
        return {
            "status": "installed",
            "plugin_id": request.plugin_id,
            "manifest": plugin.manifest
        }
    except Exception as e:
        raise HTTPException(status_code=400, detail=str(e))

@router.delete("/uninstall", status_code=status.HTTP_200_OK)
def uninstall_plugin_node(
    plugin_id: str = Query(...),
    current_user: User = Depends(get_current_user)
):
    """
    Uninstalls a plugin, running cleanup hooks and dropping privileges.
    """
    plugin_manager.uninstall_plugin(current_user.id, plugin_id)
    log_audit_action.delay(current_user.id, "Plugin Uninstall", "INFO", {"plugin_id": plugin_id})
    return {"message": f"Plugin '{plugin_id}' successfully uninstalled."}

@router.post("/execute", status_code=status.HTTP_200_OK)
async def execute_plugin_action_endpoint(
    request: ExecuteRequest,
    current_user: User = Depends(get_current_user)
):
    """
    Executes a sandboxed plugin action. Validates permission scopes before calling.
    """
    try:
        result = await plugin_manager.execute_plugin_action(
            user_id=current_user.id,
            plugin_id=request.plugin_id,
            action_name=request.action_name,
            params=request.params
        )
        log_audit_action.delay(
            current_user.id,
            "Plugin Action Execution",
            "INFO",
            {"plugin_id": request.plugin_id, "action": request.action_name}
        )
        return result
    except LookupError as e:
        raise HTTPException(status_code=404, detail=str(e))
    except PermissionError as e:
        raise HTTPException(status_code=403, detail=str(e))
    except Exception as e:
        raise HTTPException(status_code=400, detail=str(e))
