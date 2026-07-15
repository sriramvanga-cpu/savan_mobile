import uuid
from typing import List, Dict, Any, Optional
from qdrant_client import QdrantClient
from qdrant_client.models import Distance, VectorParams, PointStruct
from app.infrastructure.config import settings

class QdrantService:
    def __init__(self):
        self.client = QdrantClient(
            host=settings.QDRANT_HOST,
            port=settings.QDRANT_PORT
        )
        self.collection_name = "savaan_memories"
        # Dim = 384 for modern fast sentence-transformers or miniLM models
        self.vector_dim = 384 
        self._ensure_collection_exists()

    def _ensure_collection_exists(self):
        try:
            collections = self.client.get_collections().collections
            collection_names = [col.name for col in collections]
            if self.collection_name not in collection_names:
                self.client.create_collection(
                    collection_name=self.collection_name,
                    vectors_config=VectorParams(
                        size=self.vector_dim,
                        distance=Distance.COSINE
                    )
                )
        except Exception:
            # Safe fallthrough if Qdrant isn't fully ready yet in Dev env
            pass

    def upsert_memory_vector(self, memory_id: str, text: str, vector: List[float], payload: Dict[str, Any]):
        """
        Indexes a memory text vector representation in Qdrant for semantic search.
        """
        try:
            self.client.upsert(
                collection_name=self.collection_name,
                points=[
                    PointStruct(
                        id=str(uuid.uuid5(uuid.NAMESPACE_DNS, memory_id)),
                        vector=vector,
                        payload={
                            "memory_id": memory_id,
                            "text": text,
                            **payload
                        }
                    )
                ]
            )
        except Exception:
            pass

    def search_memories(self, query_vector: List[float], limit: int = 5) -> List[Dict[str, Any]]:
        """
        Retrieves matching memory IDs through cosine vector similarity search.
        """
        try:
            results = self.client.search(
                collection_name=self.collection_name,
                query_vector=query_vector,
                limit=limit
            )
            return [hit.payload for hit in results]
        except Exception:
            return []

qdrant_service = QdrantService()
