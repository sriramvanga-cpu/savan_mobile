import pytest
from fastapi.testclient import TestClient

def test_good_morning_brief_endpoint(client: TestClient):
    """
    Verifies that the /brief endpoint aggregates tasks and notifications.
    """
    # 1. Signup & Login Clark Kent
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

    # Create a project and task
    proj_res = client.post("/api/v1/projects", headers=headers, json={
        "name": "Daily Planet Tasks",
        "description": "Daily workload"
    })
    proj_id = proj_res.json()["id"]

    client.post(f"/api/v1/projects/{proj_id}/tasks", headers=headers, json={
        "name": "Investigate Lex Luthor leads",
        "priority": "HIGH"
    })

    # Retrieve brief
    brief_res = client.get("/api/v1/conversation/brief", headers=headers)
    assert brief_res.status_code == 200
    res_data = brief_res.json()
    
    assert "briefing" in res_data
    assert "Investigate Lex Luthor leads" in res_data["briefing"]
    assert res_data["tasks_count"] == 1

def test_companion_chat_context_and_agent_routing(client: TestClient):
    """
    Verifies companion chat fetches memories, dispatches to agents, and auto-saves critical facts.
    """
    # Signup clark
    client.post("/api/v1/auth/signup", json={
        "email": "clark@kent.com",
        "password": "supermanpassword",
        "full_name": "Clark Kent"
    })
    # Login Clark Kent
    login_res = client.post("/api/v1/auth/login", data={
        "username": "clark@kent.com",
        "password": "supermanpassword"
    })
    token = login_res.json()["access_token"]
    headers = {"Authorization": f"Bearer {token}"}

    # 1. Post chat prompt requesting to remember something
    chat_res = client.post("/api/v1/conversation/chat", headers=headers, json={
        "prompt": "Remember to prepare the kryptonite shield for tomorrow's encounter"
    })
    assert chat_res.status_code == 200
    chat_data = chat_res.json()
    
    assert "response" in chat_data
    assert "suggestions" in chat_data
    assert len(chat_data["suggestions"]) >= 2

    # 2. Assert that it auto-saved a memory because of the 'remember' keyword
    search_res = client.get("/api/v1/memories/search?q=kryptonite", headers=headers)
    assert search_res.status_code == 200
    assert len(search_res.json()) >= 1
    assert "kryptonite shield" in search_res.json()[0]["text"]
