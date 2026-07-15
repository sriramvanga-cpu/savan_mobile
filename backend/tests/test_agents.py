import pytest
from fastapi.testclient import TestClient

def test_get_agent_registry(client: TestClient):
    """
    Asserts all 14 agents are correctly initialized and registered.
    """
    # 1. Signup Bruce Wayne
    client.post("/api/v1/auth/signup", json={
        "email": "bruce@wayne.com",
        "password": "darkknight101",
        "full_name": "Bruce Wayne"
    })
    
    # 2. Login to get token
    login_res = client.post("/api/v1/auth/login", data={
        "username": "bruce@wayne.com",
        "password": "darkknight101"
    })
    token = login_res.json()["access_token"]
    headers = {"Authorization": f"Bearer {token}"}

    # 3. Retrieve Agent Registry
    res = client.get("/api/v1/agents/registry", headers=headers)
    assert res.status_code == 200
    registry = res.json()
    
    # Assert exact quantity of 14 agents
    assert len(registry) == 14

    # Extract all registered names
    agent_names = {agent["name"] for agent in registry}
    expected_agents = {
        "Planner Agent", "Memory Agent", "Vision Agent", "Coding Agent",
        "Travel Agent", "Calendar Agent", "Health Agent", "Notification Agent",
        "Conversation Agent", "Automation Agent", "Research Agent",
        "Search Agent", "Document Agent", "Reasoning Agent"
    }
    assert agent_names == expected_agents

def test_dynamic_routing_mechanisms(client: TestClient):
    """
    Verifies that the orchestrator routes prompts to appropriate agents based on capabilities/keywords.
    """
    # Signup Bruce
    client.post("/api/v1/auth/signup", json={
        "email": "bruce@wayne.com",
        "password": "darkknight101",
        "full_name": "Bruce Wayne"
    })
    # Login Bruce
    login_res = client.post("/api/v1/auth/login", data={
        "username": "bruce@wayne.com",
        "password": "darkknight101"
    })
    token = login_res.json()["access_token"]
    headers = {"Authorization": f"Bearer {token}"}

    # 1. Route to Coding Agent
    res_code = client.post("/api/v1/agents/dispatch", headers=headers, json={
        "prompt": "write python method to parse files"
    })
    assert res_code.status_code == 200
    assert res_code.json()["result"]["agent_name"] == "Coding Agent"

    # 2. Route to Memory Agent
    res_mem = client.post("/api/v1/agents/dispatch", headers=headers, json={
        "prompt": "remember my office login key"
    })
    assert res_mem.status_code == 200
    assert res_mem.json()["result"]["agent_name"] == "Memory Agent"

    # 3. Default to Conversation Agent
    res_conv = client.post("/api/v1/agents/dispatch", headers=headers, json={
        "prompt": "hello there! how are you?"
    })
    assert res_conv.status_code == 200
    assert res_conv.json()["result"]["agent_name"] == "Conversation Agent"

def test_agent_result_caching(client: TestClient):
    """
    Ensures that identical tasks are fetched from ResultCache on subsequent calls.
    """
    # Signup Bruce
    client.post("/api/v1/auth/signup", json={
        "email": "bruce@wayne.com",
        "password": "darkknight101",
        "full_name": "Bruce Wayne"
    })
    # Login Bruce
    login_res = client.post("/api/v1/auth/login", data={
        "username": "bruce@wayne.com",
        "password": "darkknight101"
    })
    token = login_res.json()["access_token"]
    headers = {"Authorization": f"Bearer {token}"}

    dispatch_payload = {
        "prompt": "verify local database connections",
        "target_agent": "reasoning agent"
    }

    # 1. Run First Dispatch (Cache Miss)
    first_res = client.post("/api/v1/agents/dispatch", headers=headers, json=dispatch_payload)
    assert first_res.status_code == 200
    res_one = first_res.json()

    # 2. Run Second Dispatch (Cache Hit)
    second_res = client.post("/api/v1/agents/dispatch", headers=headers, json=dispatch_payload)
    assert second_res.status_code == 200
    res_two = second_res.json()

    # Assert event ids match or cache payload contents align
    assert res_one["result"]["output"] == res_two["result"]["output"]
