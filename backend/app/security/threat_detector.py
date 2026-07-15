import datetime
from typing import List, Dict, Any
from sqlalchemy.orm import Session
from app.infrastructure.database.models import Log, Session as UserSession

class ThreatDetector:
    @staticmethod
    def detect_brute_force(db: Session, email: str, window_minutes: int = 10, limit: int = 5) -> bool:
        """
        Scrapes log events to detect multiple rapid login failures for a specific user ID/email.
        """
        since_time = datetime.datetime.utcnow() - datetime.timedelta(minutes=window_minutes)
        logs = db.query(Log).filter(
            Log.action == "Failed Login Attempt",
            Log.created_at >= since_time
        ).all()
        
        failures_count = sum(1 for log in logs if log.details and log.details.get("email") == email)
        
        return failures_count >= limit

    @staticmethod
    def detect_session_hijacking(db: Session, user_id: str) -> List[Dict[str, Any]]:
        """
        Analyzes active sessions for concurrent connections from disparate IP addresses or user agents.
        """
        active_sessions = db.query(UserSession).filter(
            UserSession.user_id == user_id,
            UserSession.is_blocked == False,
            UserSession.expires_at > datetime.datetime.utcnow()
        ).all()

        unique_ips = {s.ip_address for s in active_sessions if s.ip_address}
        threats = []
        if len(unique_ips) > 1:
            threats.append({
                "type": "Concurrent Disparate IPs",
                "severity": "HIGH",
                "details": f"User active across multiple IP addresses: {list(unique_ips)}"
            })
            
        return threats
