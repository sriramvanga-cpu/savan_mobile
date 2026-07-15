import pytest
import datetime
import json
from fastapi.testclient import TestClient
from app.sync.encryption import EndToEndEncryption

def test_device_registration_platforms(client: TestClient):
    """
    Verifies registration of platform-specific device profiles.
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

    # 3. Register Mac
    mac_reg = client.post("/api/v1/sync/devices/register", headers=headers, json={
        "device_id": "mac_node_99",
        "platform": "Mac",
        "device_name": "Bruce's MacBook Pro",
        "public_key": "pub_key_base64_mac"
    })
    assert mac_reg.status_code == 201
    assert mac_reg.json()["platform"] == "Mac"

    # 4. Register Smart Glasses (Future Smart Glasses)
    glass_reg = client.post("/api/v1/sync/devices/register", headers=headers, json={
        "device_id": "glasses_node_01",
        "platform": "Future Smart Glasses",
        "device_name": "Savaan Smart Lens",
        "public_key": "pub_key_base64_glasses"
    })
    assert glass_reg.status_code == 201
    assert glass_reg.json()["platform"] == "Future Smart Glasses"

    # 5. List Devices
    list_res = client.get("/api/v1/sync/devices", headers=headers)
    assert list_res.status_code == 200
    assert len(list_res.json()) >= 2

def test_e2ee_push_and_conflict_resolution(client: TestClient):
    """
    Verifies E2EE decryption, hash integrity, and Last-Write-Wins conflict checks.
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

    # Register Phone and Watch
    client.post("/api/v1/sync/devices/register", headers=headers, json={
        "device_id": "iphone_node_clark",
        "platform": "iPhone",
        "device_name": "Clark's iPhone",
        "public_key": "pub_key_clark_phone"
    })
    client.post("/api/v1/sync/devices/register", headers=headers, json={
        "device_id": "watch_node_clark",
        "platform": "Watch",
        "device_name": "Clark's Watch",
        "public_key": "pub_key_clark_watch"
    })

    # Initialize E2EE for Clark Kent user id
    me_res = client.get("/api/v1/auth/me", headers=headers)
    user_id = me_res.json()["id"]
    e2ee = EndToEndEncryption(key=user_id)

    # 1. PUSH 1: From iPhone (Timestamp: Now - 10s)
    t1 = datetime.datetime.utcnow() - datetime.timedelta(seconds=10)
    data1 = {"clipboard_text": "Buy groceries in Metropolis"}
    enc1 = e2ee.encrypt(json.dumps(data1))
    hash1 = e2ee.generate_hash(json.dumps(data1))

    push1_res = client.post(
        "/api/v1/sync/push?device_id=iphone_node_clark",
        headers=headers,
        json={
            "sync_type": "clipboard",
            "encrypted_data": enc1,
            "data_hash": hash1,
            "client_timestamp": t1.isoformat()
        }
    )
    assert push1_res.status_code == 200
    assert push1_res.json()["status"] == "SUCCESS"

    # 2. PUSH 2 (CONFLICT): From Watch with OLDER timestamp (Timestamp: Now - 20s)
    t2 = datetime.datetime.utcnow() - datetime.timedelta(seconds=20)
    data2 = {"clipboard_text": "Fly to Daily Planet"}
    enc2 = e2ee.encrypt(json.dumps(data2))
    hash2 = e2ee.generate_hash(json.dumps(data2))

    push2_res = client.post(
        "/api/v1/sync/push?device_id=watch_node_clark",
        headers=headers,
        json={
            "sync_type": "clipboard",
            "encrypted_data": enc2,
            "data_hash": hash2,
            "client_timestamp": t2.isoformat()
        }
    )
    assert push2_res.status_code == 200
    assert push2_res.json()["status"] == "CONFLICT"
    assert "encrypted_server_data" in push2_res.json()

    # 3. Decrypt conflicting server response to verify it returned the correct iPhone data
    server_enc = push2_res.json()["encrypted_server_data"]
    server_raw = e2ee.decrypt(server_enc)
    server_dict = json.loads(server_raw)
    assert server_dict["clipboard_text"] == "Buy groceries in Metropolis"

    # 4. Pull states for Watch
    t_pull = datetime.datetime.utcnow() - datetime.timedelta(seconds=30)
    pull_res = client.post(
        "/api/v1/sync/pull",
        headers=headers,
        json={
            "device_id": "watch_node_clark",
            "last_sync_timestamp": t_pull.isoformat()
        }
    )
    assert pull_res.status_code == 200
    res_json = pull_res.json()
    assert "updates" in res_json
    assert "backlog" in res_json
