import datetime
import json
import logging
from typing import Dict, List, Optional, Any
from app.sync.models import DeviceProfile, SyncPayload, SyncConflict

logger = logging.getLogger("sync_engine")

class DeviceManager:
    def __init__(self):
        self.devices: Dict[str, DeviceProfile] = {}

    def register_device(self, profile: DeviceProfile) -> DeviceProfile:
        logger.info(f"Registering device {profile.device_name} ({profile.platform})")
        self.devices[profile.device_id] = profile
        return profile

    def get_device(self, device_id: str) -> Optional[DeviceProfile]:
        return self.devices.get(device_id)

    def list_user_devices(self) -> List[DeviceProfile]:
        return list(self.devices.values())

    def update_heartbeat(self, device_id: str):
        if device_id in self.devices:
            self.devices[device_id].last_seen = datetime.datetime.utcnow()


class SyncEngine:
    def __init__(self, device_manager: DeviceManager):
        self.device_manager = device_manager
        # In-memory storage representing server's last synchronized states
        # Map: sync_type -> last_state
        self.sync_stores: Dict[str, Dict[str, Any]] = {
            "clipboard": {"text": "", "timestamp": datetime.datetime.min, "version": 0},
            "file": {"files": [], "timestamp": datetime.datetime.min, "version": 0},
            "conversation": {"messages": [], "timestamp": datetime.datetime.min, "version": 0},
            "memory": {"memories": [], "timestamp": datetime.datetime.min, "version": 0},
            "notification": {"notifications": [], "timestamp": datetime.datetime.min, "version": 0},
            "project": {"projects": [], "timestamp": datetime.datetime.min, "version": 0},
            "session": {"sessions": [], "timestamp": datetime.datetime.min, "version": 0}
        }
        # Backlog queue for offline synchronization
        # Map: device_id -> List[SyncPayload]
        self.offline_queues: Dict[str, List[SyncPayload]] = {}

    def process_sync_push(self, payload: SyncPayload, decrypted_data_dict: Dict[str, Any]) -> Dict[str, Any]:
        """
        Receives updates from a client device. Resolves any conflicts.
        """
        sync_type = payload.sync_type
        if sync_type not in self.sync_stores:
            raise ValueError(f"Unknown sync category: {sync_type}")

        server_state = self.sync_stores[sync_type]
        client_timestamp = payload.client_timestamp
        server_timestamp = server_state.get("timestamp", datetime.datetime.min)

        self.device_manager.update_heartbeat(payload.device_id)

        # --- CONFLICT RESOLUTION (Last-Write-Wins) ---
        if client_timestamp > server_timestamp:
            # Client has the latest data. Update server state.
            self.sync_stores[sync_type] = {
                **decrypted_data_dict,
                "timestamp": client_timestamp,
                "version": payload.version,
                "device_id": payload.device_id
            }
            # Queue this update for other offline/online devices
            self._broadcast_to_other_devices(payload)
            return {"status": "SUCCESS", "resolution": "server_updated"}
        else:
            # Server has newer data. Return conflict with server data.
            return {
                "status": "CONFLICT",
                "resolution": "last_write_wins",
                "server_data": server_state
            }

    def process_sync_pull(self, device_id: str, last_sync_timestamp: datetime.datetime) -> Dict[str, Any]:
        """
        Pulls updates for a device since its last sync timestamp.
        Also delivers any queued offline backlog payloads.
        """
        self.device_manager.update_heartbeat(device_id)
        
        # 1. Gather updates newer than client's last timestamp
        updates = {}
        for sync_type, state in self.sync_stores.items():
            if state["timestamp"] > last_sync_timestamp and state.get("device_id") != device_id:
                updates[sync_type] = state

        # 2. Check and clear offline backlog queues
        backlog = self.offline_queues.pop(device_id, [])

        return {
            "timestamp": datetime.datetime.utcnow(),
            "updates": updates,
            "backlog_items_count": len(backlog),
            "backlog": backlog
        }

    def _broadcast_to_other_devices(self, payload: SyncPayload):
        """
        Pushes updates to offline device queues so they catch up on reconnect.
        """
        all_devices = self.device_manager.list_user_devices()
        for dev in all_devices:
            if dev.device_id == payload.device_id:
                continue
            # Queue for catch-up
            if dev.device_id not in self.offline_queues:
                self.offline_queues[dev.device_id] = []
            self.offline_queues[dev.device_id].append(payload)

# Singleton managers
device_manager = DeviceManager()
sync_engine = SyncEngine(device_manager)
