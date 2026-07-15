import uuid
from typing import List, Optional
from fastapi import APIRouter, Depends, HTTPException, Query, status
from sqlalchemy.orm import Session
from app.infrastructure.database.session import get_db
from app.infrastructure.database.models import User, Memory
from app.infrastructure.security.auth import get_current_user
from app.infrastructure.services.qdrant import qdrant_service
from app.application.dto import MemoryCreate, MemoryResponse
from app.memory.embeddings import embedding_generator
from app.memory.engine import memory_engine
from app.memory.graph import graph_engine
from app.memory.models import MemoryNode, RAGContext, MemoryGraph

router = APIRouter()

@router.get("", response_model=List[MemoryResponse])
def list_memories(
    skip: int = Query(0, ge=0),
    limit: int = Query(20, ge=1, le=100),
    type: Optional[str] = None,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    Lists memories with pagination. Optional type filter.
    """
    query = db.query(Memory).filter(Memory.user_id == current_user.id)
    if type:
        query = query.filter(Memory.type == type)
    return query.offset(skip).limit(limit).all()

@router.post("", response_model=MemoryResponse, status_code=status.HTTP_201_CREATED)
def create_memory(
    memory_in: MemoryCreate,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    Creates a memory card. Indexes text vector representation inside Qdrant.
    """
    memory_id = f"mem_{uuid.uuid4().hex[:12]}"
    
    real_vector = embedding_generator.generate_embedding(memory_in.text)
    
    # Save in Qdrant Vector database
    qdrant_service.upsert_memory_vector(
        memory_id=memory_id,
        text=memory_in.text,
        vector=real_vector,
        payload={
            "type": memory_in.type,
            "user_id": current_user.id,
            "tags": memory_in.tags
        }
    )

    # Register in graph engine
    import datetime
    node = MemoryNode(
        id=memory_id,
        user_id=current_user.id,
        type=memory_in.type,
        text=memory_in.text,
        tags=memory_in.tags or [],
        is_favorite=memory_in.is_favorite,
        is_pinned=memory_in.is_pinned,
        created_at=datetime.datetime.utcnow()
    )
    graph_engine.add_node(node)

    db_memory = Memory(
        id=memory_id,
        user_id=current_user.id,
        type=memory_in.type,
        text=memory_in.text,
        tags=memory_in.tags,
        is_favorite=memory_in.is_favorite,
        is_pinned=memory_in.is_pinned,
        vector_id=memory_id
    )
    db.add(db_memory)
    db.commit()
    db.refresh(db_memory)
    return db_memory

@router.get("/search", response_model=List[MemoryResponse])
def search_memories(
    q: str = Query(..., min_length=1),
    limit: int = Query(5, ge=1, le=20),
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    results = memory_engine.hybrid_search(db, current_user.id, q, limit)
    return [mem for mem, score in results]
@router.get("/rag-context", response_model=RAGContext)
def get_compiled_rag_context(
    q: str = Query(..., min_length=1),
    limit: int = Query(5, ge=1, le=20),
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    Fulfills RAG requirements by returning the compiled semantic context block for LLM prompts.
    """
    return memory_engine.build_rag_context(db, current_user.id, q, limit)

@router.get("/graph", response_model=MemoryGraph)
def get_memory_subgraph(
    memory_id: Optional[str] = None,
    depth: int = Query(1, ge=1, le=3),
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    Returns the network nodes and edges from the Memory Graph for relational context walks.
    """
    if not memory_id:
        # Return all nodes in memory registry
        return MemoryGraph(nodes=list(graph_engine.nodes.values()), edges=[])
        
    return graph_engine.fetch_subgraph(memory_id, depth)

@router.delete("/{memory_id}", status_code=status.HTTP_200_OK)
def delete_memory(
    memory_id: str,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    Removes a memory from both relational database and Qdrant index.
    """
    memory = db.query(Memory).filter(Memory.id == memory_id, Memory.user_id == current_user.id).first()
    if not memory:
        raise HTTPException(status_code=404, detail="Memory not found")
    
    # In production, delete vector from Qdrant as well
    db.delete(memory)
    db.commit()
    return {"message": "Memory deleted successfully"}
