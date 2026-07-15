import logging
from typing import Dict, List, Optional, Any
from app.plugins.models import PluginManifest, PluginStoreItem, PluginPermissionGrant
from app.plugins.sdk import BasePlugin
from app.plugins.implementations import (
    SlackPlugin, GitHubPlugin, JiraPlugin, NotionPlugin, GoogleDrivePlugin,
    GoogleCalendarPlugin, OutlookPlugin, TeamsPlugin, SpotifyPlugin, HomeAssistantPlugin
)

logger = logging.getLogger("plugin_manager")

class PluginManager:
    def __init__(self):
        # Catalog of all available plugins in the Store
        self.store_catalog: Dict[str, PluginStoreItem] = {}
        # User-specific active installations: user_id -> Dict[plugin_id, BasePlugin]
        self.user_installations: Dict[str, Dict[str, BasePlugin]] = {}
        # User-specific granted permissions: user_id -> Dict[plugin_id, PluginPermissionGrant]
        self.user_permissions: Dict[str, Dict[str, PluginPermissionGrant]] = {}
        
        self._initialize_store_catalog()

    def _initialize_store_catalog(self):
        examples = [
            SlackPlugin, GitHubPlugin, JiraPlugin, NotionPlugin, GoogleDrivePlugin,
            GoogleCalendarPlugin, OutlookPlugin, TeamsPlugin, SpotifyPlugin, HomeAssistantPlugin
        ]
        for cls in examples:
            plugin = cls()
            item = PluginStoreItem(
                manifest=plugin.manifest,
                rating=4.8,
                install_count=1200 + hash(plugin.manifest.name) % 800,
                is_installed=False
            )
            self.store_catalog[plugin.manifest.plugin_id] = item

    def get_store_catalog(self, user_id: str) -> List[PluginStoreItem]:
        """
        Returns store items, flag-checking if they are installed for the user.
        """
        user_installs = self.user_installations.get(user_id, {})
        results = []
        for pid, item in self.store_catalog.items():
            copied = item.model_copy()
            copied.is_installed = pid in user_installs
            results.append(copied)
        return results

    def install_plugin(self, user_id: str, plugin_id: str, granted_perms: List[str]) -> BasePlugin:
        """
        Plugin Lifecycle: INSTALL. Installs a plugin and registers its sandboxed permissions.
        """
        if plugin_id not in self.store_catalog:
            raise ValueError(f"Plugin '{plugin_id}' not found in store catalog.")

        # Create concrete plugin instance dynamically
        plugin_class = self._get_plugin_class(plugin_id)
        plugin_instance = plugin_class()
        
        # Save installation
        if user_id not in self.user_installations:
            self.user_installations[user_id] = {}
        self.user_installations[user_id][plugin_id] = plugin_instance
        
        # Save granted permissions
        if user_id not in self.user_permissions:
            self.user_permissions[user_id] = {}
            
        import datetime
        self.user_permissions[user_id][plugin_id] = PluginPermissionGrant(
            plugin_id=plugin_id,
            user_id=user_id,
            granted_permissions=granted_perms,
            updated_at=datetime.datetime.utcnow()
        )
        
        # Execute initialize lifecycle hook
        import asyncio
        try:
            loop = asyncio.get_running_loop()
            loop.create_task(plugin_instance.initialize())
        except RuntimeError:
            plugin_instance.status = "ACTIVE"
        
        logger.info(f"Plugin '{plugin_id}' successfully installed for user '{user_id}'.")
        return plugin_instance

    def uninstall_plugin(self, user_id: str, plugin_id: str):
        """
        Plugin Lifecycle: UNINSTALL. Disposes and purges active plugin nodes.
        """
        user_installs = self.user_installations.get(user_id, {})
        if plugin_id in user_installs:
            plugin = user_installs.pop(plugin_id)
            import asyncio
            try:
                loop = asyncio.get_running_loop()
                loop.create_task(plugin.dispose())
            except RuntimeError:
                plugin.status = "DISPOSED"
            
        if user_id in self.user_permissions and plugin_id in self.user_permissions[user_id]:
            self.user_permissions[user_id].pop(plugin_id)

    async def execute_plugin_action(
        self,
        user_id: str,
        plugin_id: str,
        action_name: str,
        params: Dict[str, Any]
    ) -> Dict[str, Any]:
        """
        Plugin Permissions & Sandboxing:
        Checks permissions list before invoking execute actions.
        """
        user_installs = self.user_installations.get(user_id, {})
        if plugin_id not in user_installs:
            raise LookupError(f"Plugin '{plugin_id}' is not installed for this user.")

        plugin = user_installs[plugin_id]
        
        # 1. Enforce Sandboxed Permissions Check
        user_grants = self.user_permissions.get(user_id, {}).get(plugin_id)
        if not user_grants:
            raise PermissionError("No permissions granted for this plugin.")

        # Match required permissions for this plugin
        required_perms = plugin.manifest.required_permissions
        for perm in required_perms:
            if perm not in user_grants.granted_permissions:
                raise PermissionError(
                    f"Sandboxed Permission Blocked: Plugin requires '{perm}' permission, "
                    "which has not been authorized by the user."
                )

        # 2. Execute Action
        return await plugin.execute_action(action_name, params)

    def _get_plugin_class(self, plugin_id: str):
        mapping = {
            "slack_plugin": SlackPlugin,
            "github_plugin": GitHubPlugin,
            "jira_plugin": JiraPlugin,
            "notion_plugin": NotionPlugin,
            "drive_plugin": GoogleDrivePlugin,
            "google_calendar_plugin": GoogleCalendarPlugin,
            "outlook_plugin": OutlookPlugin,
            "teams_plugin": TeamsPlugin,
            "spotify_plugin": SpotifyPlugin,
            "home_assistant_plugin": HomeAssistantPlugin
        }
        return mapping[plugin_id]

# Global manager instance
plugin_manager = PluginManager()
