import pytest
from fastapi.testclient import TestClient

def test_plugin_store_catalog(client: TestClient):
    """
    Verifies that the plugin store catalog lists the 10 core integration templates.
    """
    # 1. Signup & Login Bruce
    client.post("/api/v1/auth/signup", json={
        "email": "bruce@wayne.com",
        "password": "darkknight101",
        "full_name": "Bruce Wayne"
    })
    login_res = client.post("/api/v1/auth/login", data={
        "username": "bruce@wayne.com",
        "password": "darkknight101"
    })
    token = login_res.json()["access_token"]
    headers = {"Authorization": f"Bearer {token}"}

    # 2. Get store list
    store_res = client.get("/api/v1/plugins/store", headers=headers)
    assert store_res.status_code == 200
    catalog = store_res.json()
    assert len(catalog) == 10

    # Match names
    names = {item["manifest"]["name"] for item in catalog}
    assert "Slack Connect" in names
    assert "Spotify Player" in names
    assert "Home Assistant Core" in names

def test_plugin_installation_and_execution_success(client: TestClient):
    """
    Verifies success lifecycle, initialization hook, and execution sandboxed action.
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

    # 1. Install Slack with granted permissions
    install_res = client.post("/api/v1/plugins/install", headers=headers, json={
        "plugin_id": "slack_plugin",
        "granted_permissions": ["chat:write", "channels:read"]
    })
    assert install_res.status_code == 201
    assert install_res.json()["status"] == "installed"

    # 2. Run action (Success flow)
    exec_res = client.post("/api/v1/plugins/execute", headers=headers, json={
        "plugin_id": "slack_plugin",
        "action_name": "send_message",
        "params": {
            "channel": "#alerts",
            "text": "Intruder detected in the Batcave!"
        }
    })
    assert exec_res.status_code == 200
    assert "posted" in exec_res.json()["message"]

def test_plugin_execution_permissions_blocked(client: TestClient):
    """
    Verifies dynamic sandboxed security blocks actions if requested permissions are missing.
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

    # 1. Install Spotify but omit required "spotify:play" permission
    client.post("/api/v1/plugins/install", headers=headers, json={
        "plugin_id": "spotify_plugin",
        "granted_permissions": ["spotify:read"] # Omitted "spotify:play"
    })

    # 2. Attempt to run play_track. Assert 403 Forbidden permission block
    exec_res = client.post("/api/v1/plugins/execute", headers=headers, json={
        "plugin_id": "spotify_plugin",
        "action_name": "play_track",
        "params": {"track": "Jazz"}
    })
    assert exec_res.status_code == 403
    assert "Permission" in exec_res.json()["detail"]
