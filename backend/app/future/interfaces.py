import abc
from typing import Dict, Any

class FuturePlatformConnector(abc.ABC):
    """
    Unified Interface for Savaan Future Platforms (Wearables, AR/VR, Smart Glasses, Cars, IoT).
    """
    @abc.abstractmethod
    async def stream_telemetry(self, device_id: str, data: Dict[str, Any]) -> None:
        """
        Streams continuous raw sensors telemetry data (head positioning, GPS, accelerometers) to the backend.
        """
        pass

    @abc.abstractmethod
    async def render_overlay(self, device_id: str, view_spec: Dict[str, Any]) -> Dict[str, Any]:
        """
        Pushes visual or interface templates (HUD parameters, CarPlay screens, AR projection nodes) to devices.
        """
        pass

class SmartGlassesConnector(FuturePlatformConnector):
    """
    AR/VR & Smart Glasses Platform integration interface.
    """
    async def stream_telemetry(self, device_id: str, data: Dict[str, Any]) -> None:
        # Process gaze vector tracking and spatial position parameters
        pass

    async def render_overlay(self, device_id: str, view_spec: Dict[str, Any]) -> Dict[str, Any]:
        # Generate WebXR-compliant spatial rendering commands
        return {"renderer": "WebXR", "projection_nodes": view_spec.get("elements", [])}

class CarPlayConnector(FuturePlatformConnector):
    """
    Automotive Android Auto / Apple CarPlay template rendering engine.
    """
    async def stream_telemetry(self, device_id: str, data: Dict[str, Any]) -> None:
        # Process vehicle speed, location coordinates, and dashboard triggers
        pass

    async def render_overlay(self, device_id: str, view_spec: Dict[str, Any]) -> Dict[str, Any]:
        # Return CPTemplate (CarPlay) / template models (Android Auto)
        return {"car_platform": "CarPlay", "template_type": "GridTemplate", "buttons": view_spec.get("actions", [])}

class IoTConnector(FuturePlatformConnector):
    """
    Smart Home and IoT device connection portal.
    """
    async def stream_telemetry(self, device_id: str, data: Dict[str, Any]) -> None:
        # Process temperature, humidity, and status changes
        pass

    async def render_overlay(self, device_id: str, view_spec: Dict[str, Any]) -> Dict[str, Any]:
        # Translate to MQTT command states
        return {"broker_protocol": "MQTT", "topic": f"savaan/{device_id}/set", "payload": view_spec.get("state")}
