import math
import datetime
from typing import List, Dict, Any, Tuple
from sqlalchemy.orm import Session
from app.infrastructure.database.models import Memory as DB_Memory, User
from app.infrastructure.services.qdrant import qdrant_service
from app.memory.embeddings import embedding_generator
from app.memory.graph import graph_engine
from app.memory.models import MemoryNode, MemoryEdge, RAGContext

class ProductionMemoryEngine:
    def __init__(self, decay_rate: float = 0.05):
        self.decay_rate = decay_rate

    def compute_recency_score(self, created_at: datetime.datetime) -> float:
        """
        Calculates exponential time-decay score.
        Score decreases as days since creation increases.
        """
        days_old = (datetime.datetime.utcnow() - created_at).days
        return math.exp(-self.decay_rate * days_old)

    def calculate_memory_rank(self, cosine_sim: float, recency: float, is_pinned: bool, is_favorite: bool) -> float:
        """
        Memory Ranking Formula:
        Score = (0.5 * SemanticSim) + (0.3 * Recency) + (0.15 * PinnedBoost) + (0.05 * FavoriteBoost)
        """
        pinned_boost = 1.0 if is_pinned else 0.0
        fav_boost = 1.0 if is_favorite else 0.0
        
        score = (0.5 * cosine_sim) + (0.3 * recency) + (0.15 * pinned_boost) + (0.05 * fav_boost)
        return round(score, 4)

    def hybrid_search(self, db: Session, user_id: str, query_text: str, limit: int = 5) -> List[Tuple[DB_Memory, float]]:
        """
        Hybrid Search:
        Combines SQL full-text/lexical match (ILike) with Qdrant vector semantic search.
        Re-ranks hits using Reciprocal Rank Fusion (RRF) and custom time-decay weights.
        """
        # 1. Lexical SQL Search
        lexical_hits = db.query(DB_Memory).filter(
            DB_Memory.user_id == user_id,
            DB_Memory.text.ilike(f"%{query_text}%")
        ).limit(limit * 2).all()

        # 2. Vector Semantic Search
        query_vector = embedding_generator.generate_embedding(query_text)
        vector_results = qdrant_service.search_memories(query_vector, limit=limit * 2)
        vector_ids = [hit["memory_id"] for hit in vector_results if hit.get("user_id") == user_id]
        vector_hits = db.query(DB_Memory).filter(DB_Memory.id.in_(vector_ids)).all()
        
        # Create score references
        vector_scores = {hit["memory_id"]: (1.0 - (i * 0.05)) for i, hit in enumerate(vector_results)}

        # 3. Combine & Rank (Hybrid Fusion)
        candidates: Dict[str, Tuple[DB_Memory, float]] = {}
        
        # Process Lexical
        for i, mem in enumerate(lexical_hits):
            lex_score = 1.0 - (i * 0.05) # Ranking decay
            recency = self.compute_recency_score(mem.created_at)
            rank_score = self.calculate_memory_rank(lex_score, recency, mem.is_pinned, mem.is_favorite)
            candidates[mem.id] = (mem, rank_score)
            
        # Process Semantic (Overwrite or average rank)
        for i, mem in enumerate(vector_hits):
            sem_score = vector_scores.get(mem.id, 0.8)
            recency = self.compute_recency_score(mem.created_at)
            rank_score = self.calculate_memory_rank(sem_score, recency, mem.is_pinned, mem.is_favorite)
            
            if mem.id in candidates:
                # Hybrid Fusion: choose highest score or average
                candidates[mem.id] = (mem, max(candidates[mem.id][1], rank_score))
            else:
                candidates[mem.id] = (mem, rank_score)

        # Sort by final score descending
        sorted_results = sorted(candidates.values(), key=lambda x: x[1], reverse=True)
        return sorted_results[:limit]

    def build_rag_context(self, db: Session, user_id: str, query_text: str, limit: int = 5) -> RAGContext:
        """
        Context Retrieval: compiles ranked memories into a single RAG-ready context prompt block.
        """
        ranked_hits = self.hybrid_search(db, user_id, query_text, limit)
        
        context_parts = []
        retrieved_nodes = []
        scores_map = {}
        
        for mem, score in ranked_hits:
            # Add to list
            node = MemoryNode(
                id=mem.id,
                user_id=mem.user_id,
                type=mem.type,
                text=mem.text,
                tags=mem.tags or [],
                is_favorite=mem.is_favorite,
                is_pinned=mem.is_pinned,
                created_at=mem.created_at
            )
            retrieved_nodes.append(node)
            scores_map[mem.id] = score
            
            # Format context string
            tag_str = f" [Tags: {', '.join(mem.tags)}]" if mem.tags else ""
            context_parts.append(
                f"- Category: {mem.type} | Text: \"{mem.text}\"{tag_str} (Relevance Score: {score})"
            )
            
        context_text = "\n".join(context_parts) if context_parts else "No relevant background memories found."
        
        return RAGContext(
            context_text=context_text,
            retrieved_memories=retrieved_nodes,
            relevance_scores=scores_map
        )

# Global memory engine singleton
memory_engine = ProductionMemoryEngine()
