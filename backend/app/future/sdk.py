from typing import Dict, Any, Callable, List

class SavaanDeveloperSDK:
    """
    Savaan Ambient Intelligence Developer SDK framework.
    Provides standard hooks for external systems to register webhooks,
    subscribe to agent logs, and inject memory points.
    """
    def __init__(self):
        self.webhooks: Dict[str, List[Callable[[Dict[str, Any]], None]]] = {}

    def register_webhook(self, event_type: str, callback: Callable[[Dict[str, Any]], None]) -> None:
        """
        Subscribes callbacks to specific ambient event triggers.
        """
        if event_type not in self.webhooks:
            self.webhooks[event_type] = []
        self.webhooks[event_type].append(callback)

    def trigger_sdk_event(self, event_type: str, payload: Dict[str, Any]) -> None:
        """
        Fires hooks registered for the event type.
        """
        callbacks = self.webhooks.get(event_type, [])
        for cb in callbacks:
            try:
                cb(payload)
            except Exception:
                # Suppress callback execution exceptions to prevent pipeline blocks
                continue

# Global SDK registry instance
developer_sdk = SavaanDeveloperSDK()
