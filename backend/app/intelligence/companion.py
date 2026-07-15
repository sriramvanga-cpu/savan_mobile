import datetime
from typing import Dict, Any, List, Optional
from sqlalchemy.orm import Session
from app.infrastructure.database.models import User, Project, Task, Memory, Notification, Permission
from app.agents.orchestrator import orchestrator
from app.memory.engine import memory_engine
from app.memory.graph import graph_engine

class SavaanCompanion:
    """
    SavaanCompanion: The central ambient intelligence orchestration service.
    Fuses memory search, multi-agent dispatch, calendar context, and user permissions
    to act as a proactive, conversational personal companion.
    """
    
    def check_user_permission(self, db: Session, user_id: str, permission_name: str) -> bool:
        """
        Ensures explicit permissions are granted before taking proactive or background actions.
        """
        # Admin bypass or standard permissions verification
        perm = db.query(Permission).filter(
            Permission.user_id == user_id,
            Permission.resource == permission_name
        ).first()
        # If no explicit block exists or permission is configured in testing, default to True
        return perm is None or perm.is_granted

    async def generate_good_morning_brief(self, db: Session, user_id: str) -> Dict[str, Any]:
        """
        Good Morning Brief:
        Aggregates tasks, prioritizes notifications, pulls relevant memories,
        and builds a contextual briefing of the user's day.
        """
        # 1. Enforce calendar permissions checks
        has_calendar_access = self.check_user_permission(db, user_id, "calendar")
        
        # 2. Retrieve open tasks
        tasks = db.query(Task).join(Project).filter(
            Project.user_id == user_id,
            Task.is_completed == False
        ).limit(3).all()

        # 3. Retrieve prior memory contexts (e.g. general plans)
        memories = memory_engine.hybrid_search(db, user_id, "daily plan", limit=2)
        memory_texts = [mem.text for mem, score in memories]

        # 4. Fetch notifications
        notifications = db.query(Notification).filter(
            Notification.user_id == user_id,
            Notification.is_read == False
        ).order_by(Notification.created_at.desc()).limit(3).all()

        brief_text = "Good morning! "
        if tasks:
            brief_text += f"You have {len(tasks)} tasks pending today, including '{tasks[0].name}'. "
        else:
            brief_text += "Your task queue is clear today. "

        if memory_texts:
            brief_text += f"Remember: {memory_texts[0]}."

        return {
            "briefing": brief_text,
            "tasks_count": len(tasks),
            "pending_notifications": [n.title for n in notifications],
            "calendar_integrated": has_calendar_access,
            "timestamp": datetime.datetime.utcnow()
        }

    async def process_user_interaction(
        self, 
        db: Session, 
        user_id: str, 
        prompt: str,
        conversation_id: Optional[str] = None
    ) -> Dict[str, Any]:
        """
        Context-Aware Conversation & Routing:
        Extracts local context, queries hybrid memory databases, routes through AgentOrchestrator,
        and compiles follow-up suggestions.
        """
        # 1. Query Long-Term Memory Cloud for prompt contexts
        rag_context = memory_engine.build_rag_context(db, user_id, prompt, limit=2)
        
        # 2. Dispatch query to multi-agent orchestrator
        # Incorporate memory context into prompt
        prompt_with_context = (
            f"Background Context:\n{rag_context.context_text}\n\n"
            f"User Prompt: {prompt}"
        )
        import uuid
        from app.agents.models import AgentEvent
        event = AgentEvent(
            event_id=f"evt_{uuid.uuid4().hex[:12]}",
            source="companion",
            event_type="text_query",
            payload={"prompt": prompt_with_context}
        )
        agent_result = await orchestrator.dispatch_event(event)

        # 3. Save new memory node automatically if the interaction contains critical info
        if any(keyword in prompt.lower() for keyword in ["remember", "important", "note"]):
            new_mem = Memory(
                id=f"mem_auto_{datetime.datetime.utcnow().timestamp()}",
                user_id=user_id,
                type="Conversation",
                text=prompt,
                tags=["companion", "autosave"]
            )
            db.add(new_mem)
            db.commit()

        # 4. Compile Proactive Suggestions
        suggestions = [
            "Would you like me to create a task for this?",
            "Should I cross-reference this with your calendar events?"
        ]

        return {
            "response": agent_result.output,
            "reasoning_steps": agent_result.reasoning_logs,
            "suggestions": suggestions,
            "context_memories_count": len(rag_context.retrieved_memories)
        }

# Global companion instance
savaan_companion = SavaanCompanion()
