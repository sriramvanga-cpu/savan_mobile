import hashlib
from typing import List

class EmbeddingGenerator:
    def __init__(self, dimension: int = 384):
        self.dimension = dimension

    def generate_embedding(self, text: str) -> List[float]:
        """
        Generates a deterministic 384-dimensional unit vector representing semantic embeddings.
        Ensures identical texts map to identical vectors for testing and simulation.
        """
        # Base vector
        vector = [0.0] * self.dimension
        
        # Hash text to generate pseudo-random numbers
        hasher = hashlib.sha256(text.lower().encode())
        digest = hasher.digest()
        
        for i in range(self.dimension):
            # Seed based on index and text hash segments
            byte_val = digest[i % len(digest)]
            val = (byte_val / 255.0) - 0.5
            vector[i] = val
            
        # Normalize to unit length
        sq_sum = sum(x**2 for x in vector)
        if sq_sum > 0:
            norm = sq_sum ** 0.5
            vector = [x / norm for x in vector]
            
        return vector

embedding_generator = EmbeddingGenerator()
