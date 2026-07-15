from typing import Any, Dict, List, Optional
from pydantic import BaseModel, Field
import datetime

class MemoryNode(BaseModel):
    id: str
    user_id: str
    type: str  # Project, People, Location, Conversation, Task, etc.
    text: str
    tags: List[str] = Field(default_factory=list)
    entities: List[str] = Field(default_factory=list)
    is_favorite: bool = False
    is_pinned: bool = False
    created_at: datetime.datetime = Field(default_factory=datetime.datetime.utcnow)

class MemoryEdge(BaseModel):
    source_id: str
    target_id: str
    relationship: str  # member_of, located_at, participant_in, related_to
    weight: float = 1.0

class MemoryGraph(BaseModel):
    nodes: List[MemoryNode] = Field(default_factory=list)
    edges: List[MemoryEdge] = Field(default_factory=list)

class MemoryQuery(BaseModel):
    text: str
    filters: Dict[str, Any] = Field(default_factory=dict)
    top_k: int = 5

class RAGContext(BaseModel):
    context_text: str
    retrieved_memories: List[MemoryNode]
    relevance_scores: Dict[str, float]
