import pytest
from fastapi.testclient import TestClient
from app.memory.embeddings import embedding_generator
from app.memory.graph import graph_engine
from app.memory.models import MemoryNode, MemoryEdge

def test_embedding_generator_dimension():
    """
    Verifies that the generator outputs exactly 384-dimensional unit length float vectors.
    """
    vector = embedding_generator.generate_embedding("calibrations are complete")
    assert len(vector) == 384
    # Check unit normalization: sum of squares should equal 1.0 (with floating-point threshold)
    sq_sum = sum(x**2 for x in vector)
    assert abs(sq_sum - 1.0) < 1e-4

def test_memory_graph_engine():
    """
    Verifies node addition, edge linking, and depth traversal in the Memory Graph.
    """
    # 1. Clear state
    graph_engine.nodes.clear()
    graph_engine.adjacency.clear()

    # 2. Add nodes
    node1 = MemoryNode(id="node_a", user_id="usr_1", type="People", text="Tony Stark")
    node2 = MemoryNode(id="node_b", user_id="usr_1", type="Project", text="Savaan Core")
    
    graph_engine.add_node(node1)
    graph_engine.add_node(node2)
    
    # 3. Add edge
    edge = MemoryEdge(source_id="node_a", target_id="node_b", relationship="member_of")
    graph_engine.add_edge(edge)
    
    # 4. Traverse
    subgraph = graph_engine.fetch_subgraph("node_a", depth=1)
    assert len(subgraph.nodes) == 2
    assert len(subgraph.edges) == 1
    assert subgraph.edges[0].relationship == "member_of"

def test_hybrid_search_endpoints(client: TestClient):
    """
    Verifies hybrid search and RAG context retrieval API responses.
    """
    # Signup & Login Clark Kent
    client.post("/api/v1/auth/signup", json={
        "email": "clark@kent.com",
        "password": "supermanpassword",
        "full_name": "Clark Kent"
    })
    login_res = client.post("/api/v1/auth/login", data={
        "username": "clark@kent.com",
        "password": "supermanpassword"
    })
    token = login_res.json()["access_token"]
    headers = {"Authorization": f"Bearer {token}"}

    # 1. Create memories via API
    client.post("/api/v1/memories", headers=headers, json={
        "type": "People",
        "text": "Lois Lane is a reporter",
        "tags": ["Lois", "Reporter"]
    })
    client.post("/api/v1/memories", headers=headers, json={
        "type": "Location",
        "text": "The Fortress of Solitude is located in the Arctic",
        "tags": ["Fortress", "Arctic"]
    })

    # 2. Run Hybrid Search
    search_res = client.get("/api/v1/memories/search?q=Solitude", headers=headers)
    assert search_res.status_code == 200
    assert len(search_res.json()) >= 1
    assert "Fortress" in search_res.json()[0]["text"]

    # 3. Run RAG Context Extraction
    rag_res = client.get("/api/v1/memories/rag-context?q=Solitude", headers=headers)
    assert rag_res.status_code == 200
    rag_data = rag_res.json()
    assert "context_text" in rag_data
    assert "Fortress" in rag_data["context_text"]
    assert len(rag_data["retrieved_memories"]) >= 1
