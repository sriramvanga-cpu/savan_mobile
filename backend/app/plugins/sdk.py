import abc
from typing import Dict, Any
from app.plugins.models import PluginManifest

class BasePlugin(abc.ABC):
    """
    Abstract Base Class representing the Savaan Plugin SDK.
    All integration plugins must subclass this template.
    """
    def __init__(self, manifest: PluginManifest):
        self.manifest = manifest
        self.status = "LOADED" # LOADED, ACTIVE, DISPOSED

    async def initialize(self) -> None:
        """
        Initialization hook called by the PluginManager during activation.
        """
        self.status = "ACTIVE"

    async def dispose(self) -> None:
        """
        Cleanup hook called by the PluginManager during plugin termination.
        """
        self.status = "DISPOSED"

    @abc.abstractmethod
    async def execute_action(self, action_name: str, params: Dict[str, Any]) -> Dict[str, Any]:
        """
        Executes a specific integration action.
        """
        pass
