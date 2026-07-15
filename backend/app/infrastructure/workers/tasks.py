import uuid
import datetime
from app.infrastructure.workers.celery import celery_app
from app.infrastructure.database.session import SessionLocal
from app.infrastructure.database.models import Log, Notification, AutomationRule, AutomationHistory

@celery_app.task(name="app.infrastructure.workers.tasks.log_audit_action")
def log_audit_action(user_id: str, action: str, level: str, details: dict, ip_address: str = None):
    """
    Asynchronously writes security audit logs and diagnostics telemetry entries.
    """
    db = SessionLocal()
    try:
        log_entry = Log(
            user_id=user_id,
            action=action,
            level=level,
            details=details,
            ip_address=ip_address
        )
        db.add(log_entry)
        db.commit()
    except Exception:
        db.rollback()
    finally:
        db.close()

@celery_app.task(name="app.infrastructure.workers.tasks.dispatch_push_notification")
def dispatch_push_notification(user_id: str, title: str, content: str, notification_type: str):
    """
    Saves a notification to the database and simulates sending a push notification.
    """
    db = SessionLocal()
    try:
        notif = Notification(
            id=f"notif_{uuid.uuid4().hex[:12]}",
            user_id=user_id,
            title=title,
            content=content,
            type=notification_type,
            is_read=False
        )
        db.add(notif)
        db.commit()
    except Exception:
        db.rollback()
    finally:
        db.close()

@celery_app.task(name="app.infrastructure.workers.tasks.execute_automation_rule")
def execute_automation_rule(rule_id: str):
    """
    Executes automation rule actions, writes logs and updates history.
    """
    db = SessionLocal()
    try:
        rule = db.query(AutomationRule).filter(AutomationRule.id == rule_id).first()
        if not rule or not rule.is_active:
            return f"Rule {rule_id} skip: inactive or not found."

        # Simulate executing actions
        action_logs = []
        for action in rule.actions:
            action_logs.append(f"Completed Action: '{action}' successfully.")

        log_msg = f"Trigger '{rule.trigger}' activated. {len(rule.actions)} actions executed. " + " ".join(action_logs)
        
        hist = AutomationHistory(
            id=f"hist_{uuid.uuid4().hex[:12]}",
            rule_id=rule_id,
            status="Success",
            log_message=log_msg,
            executed_at=datetime.datetime.utcnow()
        )
        db.add(hist)
        
        # Dispatch visual push notification of action
        dispatch_push_notification.delay(
            user_id=rule.user_id,
            title=f"Rule: {rule.name} Executed",
            content=f"Trigger '{rule.trigger}' successfully processed.",
            notification_type="routine"
        )
        
        db.commit()
        return f"Rule {rule.name} executed successfully."
    except Exception as e:
        db.rollback()
        # Record failure entry in history
        try:
            hist = AutomationHistory(
                id=f"hist_{uuid.uuid4().hex[:12]}",
                rule_id=rule_id,
                status="Failed",
                log_message=f"Execution error: {str(e)}",
                executed_at=datetime.datetime.utcnow()
            )
            db.add(hist)
            db.commit()
        except Exception:
            pass
        return f"Rule {rule_id} execution failed: {str(e)}"
    finally:
        db.close()
