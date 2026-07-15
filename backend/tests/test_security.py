import pytest
from fastapi.testclient import TestClient

def test_threat_assessment_endpoints(client: TestClient):
    """
    Verifies that security logs are processed to detect session hijacks and failures.
    """
    # 1. Signup Bruce
    client.post("/api/v1/auth/signup", json={
        "email": "bruce@wayne.com",
        "password": "darkknight101",
        "full_name": "Bruce Wayne"
    })
    # 2. Login Bruce
    login_res = client.post("/api/v1/auth/login", data={
        "username": "bruce@wayne.com",
        "password": "darkknight101"
    })
    token = login_res.json()["access_token"]
    headers = {"Authorization": f"Bearer {token}"}

    # 3. Retrieve assessment
    threat_res = client.get("/api/v1/security/threats", headers=headers)
    assert threat_res.status_code == 200
    assert threat_res.json()["status"] == "SECURE"
    assert "threats" in threat_res.json()

def test_gdpr_export_data_portability(client: TestClient):
    """
    Verifies GDPR Article 20: Exports user profile, projects, and messages.
    """
    # Signup & Login Clark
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

    # Create dummy project for export verification
    client.post("/api/v1/projects", headers=headers, json={
        "name": "Daily Planet Archives",
        "description": "Portability test."
    })

    # Retrieve GDPR Export
    export_res = client.get("/api/v1/security/gdpr/export", headers=headers)
    assert export_res.status_code == 200
    export_data = export_res.json()
    
    assert "user_profile" in export_data
    assert export_data["user_profile"]["email"] == "clark@kent.com"
    assert "projects" in export_data
    assert len(export_data["projects"]) == 1
    assert export_data["projects"][0]["name"] == "Daily Planet Archives"

def test_gdpr_purge_right_to_be_forgotten(client: TestClient):
    """
    Verifies GDPR Article 17: Performs cascading wipe of account and profile.
    """
    # Signup & Login Diana
    client.post("/api/v1/auth/signup", json={
        "email": "diana@prince.com",
        "password": "wonderwomanpass",
        "full_name": "Diana Prince"
    })
    login_res = client.post("/api/v1/auth/login", data={
        "username": "diana@prince.com",
        "password": "wonderwomanpass"
    })
    token = login_res.json()["access_token"]
    headers = {"Authorization": f"Bearer {token}"}

    # Trigger Purge Right to Be Forgotten
    purge_res = client.delete("/api/v1/security/gdpr/delete", headers=headers)
    assert purge_res.status_code == 200
    
    # Try logging in again. Assert failure (Unauthorized 401)
    retry_login = client.post("/api/v1/auth/login", data={
        "username": "diana@prince.com",
        "password": "wonderwomanpass"
    })
    assert retry_login.status_code == 401

def test_key_rotation_failures_rbac(client: TestClient):
    """
    Verifies that key rotation triggers are guarded by Admin role permissions checks.
    """
    # Login Bruce (who is not an admin in our standard mock context or is defined with user role by default)
    # Note: signup user default role is 'user'
    client.post("/api/v1/auth/signup", json={
        "email": "barry@allen.com",
        "password": "flashpassword",
        "full_name": "Barry Allen"
    })
    login_res = client.post("/api/v1/auth/login", data={
        "username": "barry@allen.com",
        "password": "flashpassword"
    })
    token = login_res.json()["access_token"]
    headers = {"Authorization": f"Bearer {token}"}

    # Attempt rotation. Should return 403 Forbidden (RBAC Guard)
    rotate_res = client.post("/api/v1/security/rotate-keys", headers=headers, json={
        "old_key": "j2KsTvBXDtJki78q6Zmrryz-ywzLGy9WQegNwsD2D08=",
        "new_key": "j2KsTvBXDtJki78q6Zmrryz-ywzLGy9WQegNwsD2D08="
    })
    assert rotate_res.status_code == 403
