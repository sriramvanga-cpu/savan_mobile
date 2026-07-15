from typing import List, Dict, Set
from app.memory.models import MemoryNode, MemoryEdge, MemoryGraph

class MemoryGraphEngine:
    def __init__(self):
        self.nodes: Dict[str, MemoryNode] = {}
        # Adjacency list: node_id -> Set[MemoryEdge]
        self.adjacency: Dict[str, List[MemoryEdge]] = {}

    def add_node(self, node: MemoryNode):
        self.nodes[node.id] = node
        if node.id not in self.adjacency:
            self.adjacency[node.id] = []

    def add_edge(self, edge: MemoryEdge):
        if edge.source_id in self.nodes and edge.target_id in self.nodes:
            # Prevent duplicates
            exists = any(
                e.source_id == edge.source_id and e.target_id == edge.target_id and e.relationship == edge.relationship
                for e in self.adjacency[edge.source_id]
            )
            if not exists:
                self.adjacency[edge.source_id].append(edge)

    def get_related_node_ids(self, node_id: str) -> Set[str]:
        """
        Retrieves direct neighbor IDs connected to a node.
        """
        related = set()
        # Outgoing edges
        for edge in self.adjacency.get(node_id, []):
            related.add(edge.target_id)
        # Incoming edges
        for src_id, edges in self.adjacency.items():
            for edge in edges:
                if edge.target_id == node_id:
                    related.add(src_id)
        return related

    def fetch_subgraph(self, node_id: str, depth: int = 1) -> MemoryGraph:
        """
        Traverses nodes recursively up to a given depth level.
        """
        visited_nodes = set()
        edges_to_include = []
        
        def traverse(current_id, current_depth):
            if current_depth > depth or current_id not in self.nodes:
                return
            visited_nodes.add(current_id)
            
            for edge in self.adjacency.get(current_id, []):
                edges_to_include.append(edge)
                if edge.target_id not in visited_nodes:
                    traverse(edge.target_id, current_depth + 1)

        traverse(node_id, 0)
        
        nodes_list = [self.nodes[nid] for nid in visited_nodes]
        return MemoryGraph(nodes=nodes_list, edges=edges_to_include)

graph_engine = MemoryGraphEngine()
