from typing import Any, Dict, List, Optional
from pydantic import BaseModel, Field
import datetime

class AgentEvent(BaseModel):
    event_id: str = Field(..., description="Unique UUID for this agent communication event")
    source: str = Field(..., description="Name of the agent or system component that generated the event")
    target: Optional[str] = Field(None, description="Name of the destination agent, or None if routed dynamically")
    event_type: str = Field(..., description="Type of event (e.g. TASK_SUBMITTED, TASK_COMPLETED, DATA_REQUEST)")
    payload: Dict[str, Any] = Field(default_factory=dict, description="Metadata and parameters associated with this event")
    timestamp: datetime.datetime = Field(default_factory=datetime.datetime.utcnow)

class AgentResult(BaseModel):
    task_id: str
    agent_name: str
    status: str  # SUCCESS, FAILED, RETRYING
    output: Dict[str, Any]
    reasoning_logs: List[str] = Field(default_factory=list)
    execution_time_ms: float
    timestamp: datetime.datetime = Field(default_factory=datetime.datetime.utcnow)

class AgentMetadata(BaseModel):
    name: str
    description: str
    capabilities: List[str]
    is_active: bool = True
