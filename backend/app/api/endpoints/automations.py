import uuid
from typing import List, Optional
from fastapi import APIRouter, Depends, HTTPException, Query, status
from sqlalchemy.orm import Session
from app.infrastructure.database.session import get_db
from app.infrastructure.database.models import User, AutomationRule, AutomationHistory
from app.infrastructure.security.auth import get_current_user
from app.application.dto import (
    AutomationRuleCreate,
    AutomationRuleResponse,
    AutomationHistoryResponse,
)
from app.infrastructure.workers.tasks import execute_automation_rule

router = APIRouter()

@router.get("", response_model=List[AutomationRuleResponse])
def list_rules(
    is_template: Optional[bool] = None,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    Returns automation rules configured by the user or preset templates.
    """
    query = db.query(AutomationRule).filter(AutomationRule.user_id == current_user.id)
    if is_template is not None:
        query = query.filter(AutomationRule.is_template == is_template)
    return query.all()

@router.post("", response_model=AutomationRuleResponse, status_code=status.HTTP_201_CREATED)
def create_rule(
    rule_in: AutomationRuleCreate,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    Saves a new custom routine workflow.
    """
    rule_id = f"rule_{uuid.uuid4().hex[:12]}"
    rule = AutomationRule(
        id=rule_id,
        user_id=current_user.id,
        name=rule_in.name,
        description=rule_in.description,
        trigger=rule_in.trigger,
        conditions=rule_in.conditions,
        actions=rule_in.actions,
        is_active=rule_in.is_active,
        is_template=rule_in.is_template
    )
    db.add(rule)
    db.commit()
    db.refresh(rule)
    return rule

@router.patch("/{rule_id}/toggle", response_model=AutomationRuleResponse)
def toggle_rule(
    rule_id: str,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    Toggles a rule's active state.
    """
    rule = db.query(AutomationRule).filter(AutomationRule.id == rule_id, AutomationRule.user_id == current_user.id).first()
    if not rule:
        raise HTTPException(status_code=404, detail="Rule not found")
    
    rule.is_active = not rule.is_active
    db.commit()
    db.refresh(rule)
    return rule

@router.post("/{rule_id}/run", status_code=status.HTTP_202_ACCEPTED)
def trigger_rule_manually(
    rule_id: str,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    Dispatches a Celery task to run the routine actions asynchronously.
    """
    rule = db.query(AutomationRule).filter(AutomationRule.id == rule_id, AutomationRule.user_id == current_user.id).first()
    if not rule:
        raise HTTPException(status_code=404, detail="Rule not found")

    # Enqueue task in RabbitMQ broker for Celery worker
    task = execute_automation_rule.delay(rule.id)
    return {
        "message": f"Execution task for rule '{rule.name}' successfully dispatched.",
        "task_id": task.id
    }

@router.delete("/{rule_id}", status_code=status.HTTP_200_OK)
def delete_rule(
    rule_id: str,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    Deletes an automation routine.
    """
    rule = db.query(AutomationRule).filter(AutomationRule.id == rule_id, AutomationRule.user_id == current_user.id).first()
    if not rule:
        raise HTTPException(status_code=404, detail="Rule not found")
    db.delete(rule)
    db.commit()
    return {"message": "Rule deleted successfully"}

@router.get("/history", response_model=List[AutomationHistoryResponse])
def get_global_history(
    limit: int = Query(20, ge=1, le=100),
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    Gathers logs of historical automation events.
    """
    return db.query(AutomationHistory).join(AutomationRule).filter(
        AutomationRule.user_id == current_user.id
    ).order_by(AutomationHistory.executed_at.desc()).limit(limit).all()
