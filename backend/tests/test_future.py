import pytest
from app.future.interfaces import SmartGlassesConnector, CarPlayConnector, IoTConnector
from app.future.multitenancy import tenant_context, enforce_tenant_isolation
from app.future.sdk import developer_sdk

@pytest.mark.anyio
async def test_future_platform_connectors():
    """
    Verifies smart glasses, CarPlay, and IoT connectors stream templates correctly.
    """
    glasses = SmartGlassesConnector()
    car = CarPlayConnector()
    iot = IoTConnector()

    res_glasses = await glasses.render_overlay("glasses_10", {"elements": ["HUD_Compass", "Speed"]})
    assert res_glasses["renderer"] == "WebXR"
    assert len(res_glasses["projection_nodes"]) == 2

    res_car = await car.render_overlay("car_99", {"actions": ["Navigate Home", "Call Lois"]})
    assert res_car["car_platform"] == "CarPlay"
    assert "GridTemplate" in res_car["template_type"]

    res_iot = await iot.render_overlay("smart_switch_3", {"state": "OFF"})
    assert res_iot["broker_protocol"] == "MQTT"
    assert res_iot["payload"] == "OFF"

def test_tenant_context_isolation():
    """
    Verifies that contextvars route tenant IDs and middleware checks access controls.
    """
    tenant_context.set("acme_corp")
    assert tenant_context.get() == "acme_corp"

    # Enforce isolation success
    enforce_tenant_isolation("acme_corp_user12", "acme_corp")

    # Enforce isolation block: User belongs to global, but active tenant is acme_corp
    with pytest.raises(Exception):
        enforce_tenant_isolation("global_user", "acme_corp")

def test_developer_sdk_webhooks():
    """
    Verifies that the Developer SDK registers callbacks and executes them.
    """
    executed = []
    def on_task_created(payload):
        executed.append(payload["task_name"])

    developer_sdk.register_webhook("task.created", on_task_created)
    developer_sdk.trigger_sdk_event("task.created", {"task_name": "Calibrate Shield"})

    assert len(executed) == 1
    assert executed[0] == "Calibrate Shield"
