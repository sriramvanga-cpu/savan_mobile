import pytest
from fastapi.testclient import TestClient

def test_read_root(client: TestClient):
    """
    Verifies root endpoint runs successfully.
    """
    response = client.get("/")
    assert response.status_code == 200
    assert response.json()["status"] == "online"

def test_auth_signup_and_login(client: TestClient):
    """
    Tests signup validation and JWT session login.
    """
    # 1. Signup
    signup_data = {
        "email": "bruce@wayne.com",
        "password": "darkknight101",
        "full_name": "Bruce Wayne",
        "role": "admin"
    }
    signup_res = client.post("/api/v1/auth/signup", json=signup_data)
    assert signup_res.status_code == 201
    assert signup_res.json()["email"] == "bruce@wayne.com"
    assert signup_res.json()["role"] == "admin"

    # 2. Login
    login_data = {
        "username": "bruce@wayne.com",
        "password": "darkknight101"
    }
    login_res = client.post("/api/v1/auth/login", data=login_data)
    assert login_res.status_code == 200
    token_json = login_res.json()
    assert "access_token" in token_json
    assert "refresh_token" in token_json
    assert token_json["token_type"] == "bearer"

def test_projects_crud_authenticated(client: TestClient):
    """
    Verifies project lifecycle node creation and task overrides.
    """
    # 1. Create User
    client.post("/api/v1/auth/signup", json={
        "email": "clark@kent.com",
        "password": "supermanpassword",
        "full_name": "Clark Kent"
    })
    
    # 2. Login to get token
    login_res = client.post("/api/v1/auth/login", data={
        "username": "clark@kent.com",
        "password": "supermanpassword"
    })
    token = login_res.json()["access_token"]
    headers = {"Authorization": f"Bearer {token}"}

    # 3. Create Project
    proj_res = client.post("/api/v1/projects", headers=headers, json={
        "name": "Daily Planet Archives",
        "description": "Keep track of news articles.",
        "color": 4278251775
    })
    assert proj_res.status_code == 201
    proj_json = proj_res.json()
    proj_id = proj_json["id"]
    assert proj_json["name"] == "Daily Planet Archives"

    # 4. List Projects
    list_res = client.get("/api/v1/projects", headers=headers)
    assert list_res.status_code == 200
    assert len(list_res.json()) >= 1

    # 5. Create Task
    task_res = client.post(f"/api/v1/projects/{proj_id}/tasks", headers=headers, json={
        "name": "Write Metropolis editorial",
        "description": "Focus on Lex Luthor's industrial expansions.",
        "priority": "High"
    })
    assert task_res.status_code == 201
    task_json = task_res.json()
    task_id = task_json["id"]
    assert task_json["name"] == "Write Metropolis editorial"
    assert task_json["is_completed"] is False

    # 6. Toggle Task completion
    toggle_res = client.patch(f"/api/v1/projects/{proj_id}/tasks/{task_id}?completed=true", headers=headers)
    assert toggle_res.status_code == 200
    assert toggle_res.json()["is_completed"] is True

def test_memories_indexing_and_searching(client: TestClient):
    """
    Verifies memories search operations.
    """
    # Signup clark
    client.post("/api/v1/auth/signup", json={
        "email": "clark@kent.com",
        "password": "supermanpassword",
        "full_name": "Clark Kent"
    })
    # Login Kent
    login_res = client.post("/api/v1/auth/login", data={
        "username": "clark@kent.com",
        "password": "supermanpassword"
    })
    token = login_res.json()["access_token"]
    headers = {"Authorization": f"Bearer {token}"}

    # Create memory card
    mem_res = client.post("/api/v1/memories", headers=headers, json={
        "type": "Ideas",
        "text": "Find Kryptonite locations in Metropolis",
        "tags": ["Krypton", "Metropolis"],
        "is_pinned": True
    })
    assert mem_res.status_code == 201
    assert mem_res.json()["text"] == "Find Kryptonite locations in Metropolis"

    # Search memories
    search_res = client.get("/api/v1/memories/search?q=Kryptonite", headers=headers)
    assert search_res.status_code == 200
    assert len(search_res.json()) >= 1

def test_privacy_controls_auditing(client: TestClient):
    """
    Verifies settings update and logs telemetry checks.
    """
    # Signup clark
    client.post("/api/v1/auth/signup", json={
        "email": "clark@kent.com",
        "password": "supermanpassword",
        "full_name": "Clark Kent"
    })
    # Login Kent
    login_res = client.post("/api/v1/auth/login", data={
        "username": "clark@kent.com",
        "password": "supermanpassword"
    })
    token = login_res.json()["access_token"]
    headers = {"Authorization": f"Bearer {token}"}

    # Update Privacy
    privacy_res = client.post("/api/v1/analytics/privacy", headers=headers, json={
        "telemetry_enabled": False,
        "share_analytics": True
    })
    assert privacy_res.status_code == 200
    assert privacy_res.json()["telemetry_enabled"] is False

    # Fetch logs
    logs_res = client.get("/api/v1/analytics/logs", headers=headers)
    assert logs_res.status_code == 200

def test_static_legal_policy_endpoints(client: TestClient):
    """
    Verifies that the static Privacy Policy and Terms of Service endpoints return 200 OK.
    """
    privacy_res = client.get("/static/privacy.html")
    assert privacy_res.status_code == 200
    assert "Privacy Policy" in privacy_res.text

    terms_res = client.get("/static/terms.html")
    assert terms_res.status_code == 200
    assert "Terms of Service" in terms_res.text
