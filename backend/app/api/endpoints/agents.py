import uuid
from typing import List, Optional, Dict, Any
from fastapi import APIRouter, Depends, HTTPException, Query, status
from pydantic import BaseModel
from app.infrastructure.database.models import User
from app.infrastructure.security.auth import get_current_user
from app.agents.orchestrator import orchestrator
from app.agents.models import AgentEvent, AgentResult, AgentMetadata

router = APIRouter()

class DispatchRequest(BaseModel):
    prompt: str
    target_agent: Optional[str] = None
    payload: Dict[str, Any] = {}

class DispatchResponse(BaseModel):
    event_id: str
    result: AgentResult

@router.get("/registry", response_model=List[AgentMetadata])
def get_agent_registry(current_user: User = Depends(get_current_user)):
    """
    Lists metadata and capabilities for all 14 registered AI agents.
    """
    return orchestrator.registry.list_agents()

@router.post("/dispatch", response_model=DispatchResponse, status_code=status.HTTP_200_OK)
async def dispatch_agent_task(
    request: DispatchRequest,
    current_user: User = Depends(get_current_user)
):
    """
    Dispatches a user prompt/event through the Multi-Agent Orchestrator.
    Dynamically routes or delegates task actions and returns reasoning logs.
    """
    event_id = f"evt_{uuid.uuid4().hex[:12]}"
    
    # Pack event parameters
    payload = {"prompt": request.prompt, "user_id": current_user.id, **request.payload}
    
    event = AgentEvent(
        event_id=event_id,
        source="Gateway API",
        target=request.target_agent,
        event_type="TASK_SUBMITTED",
        payload=payload
    )

    # Process task via dynamic routing and executor pipeline
    result = await orchestrator.dispatch_event(event)
    return DispatchResponse(event_id=event_id, result=result)

@router.get("/history", response_model=List[AgentResult])
def get_orchestration_history(current_user: User = Depends(get_current_user)):
    """
    Returns historical execution results from the agent platform.
    """
    return orchestrator.results_log

@router.post("/cache/clear", status_code=status.HTTP_200_OK)
def clear_agent_cache(current_user: User = Depends(get_current_user)):
    """
    Purges results cache of past agent queries.
    """
    orchestrator.cache.clear()
    return {"message": "Agent execution result cache successfully cleared."}
