import asyncio
import hashlib
import json
import logging
from typing import Dict, Any, Optional, List
from app.agents.models import AgentEvent, AgentResult, AgentMetadata
from app.agents.base import BaseAgent
from app.agents.implementations import (
    PlannerAgent, MemoryAgent, VisionAgent, CodingAgent, TravelAgent,
    CalendarAgent, HealthAgent, NotificationAgent, ConversationAgent,
    AutomationAgent, ResearchAgent, SearchAgent, DocumentAgent, ReasoningAgent
)

logger = logging.getLogger("agent_orchestrator")

class AgentRegistry:
    def __init__(self):
        self.agents: Dict[str, BaseAgent] = {}
        self._register_default_agents()

    def _register_default_agents(self):
        default_classes = [
            PlannerAgent, MemoryAgent, VisionAgent, CodingAgent, TravelAgent,
            CalendarAgent, HealthAgent, NotificationAgent, ConversationAgent,
            AutomationAgent, ResearchAgent, SearchAgent, DocumentAgent, ReasoningAgent
        ]
        for cls in default_classes:
            agent = cls()
            self.agents[agent.metadata.name.lower()] = agent

    def register(self, agent: BaseAgent):
        self.agents[agent.metadata.name.lower()] = agent

    def get_agent(self, name: str) -> Optional[BaseAgent]:
        return self.agents.get(name.lower())

    def list_agents(self) -> List[AgentMetadata]:
        return [agent.metadata for agent in self.agents.values()]


class ResultCache:
    def __init__(self):
        self.cache: Dict[str, AgentResult] = {}

    def _get_key(self, event: AgentEvent) -> str:
        # Create a unique SHA256 key based on target and payload
        raw = f"{event.target or 'dynamic'}:{json.dumps(event.payload, sort_keys=True)}"
        return hashlib.sha256(raw.encode()).hexdigest()

    def get(self, event: AgentEvent) -> Optional[AgentResult]:
        return self.cache.get(self._get_key(event))

    def set(self, event: AgentEvent, result: AgentResult):
        self.cache[self._get_key(event)] = result

    def clear(self):
        self.cache.clear()


class RetryEngine:
    def __init__(self, max_retries: int = 3, backoff_factor: float = 0.1):
        self.max_retries = max_retries
        self.backoff_factor = backoff_factor

    async def execute_with_retry(self, agent: BaseAgent, event: AgentEvent) -> AgentResult:
        retries = 0
        last_exception = None
        
        while retries <= self.max_retries:
            try:
                # Execute agent operation
                return await agent.execute(event)
            except Exception as e:
                retries += 1
                last_exception = e
                if retries <= self.max_retries:
                    wait_time = self.backoff_factor * (2 ** retries)
                    logger.warning(f"Agent '{agent.metadata.name}' failed. Retrying in {wait_time}s... (Attempt {retries}/{self.max_retries})")
                    await asyncio.sleep(wait_time)
        
        # If all retries fail, return a FAILED result
        import time
        return AgentResult(
            task_id=event.event_id,
            agent_name=agent.metadata.name,
            status="FAILED",
            output={"error": f"Execution aborted after {self.max_retries} retries. Reason: {str(last_exception)}"},
            reasoning_logs=[f"Execution failed: {str(last_exception)}"],
            execution_time_ms=0.0
        )


class AgentRouter:
    def __init__(self, registry: AgentRegistry):
        self.registry = registry

    def route(self, event: AgentEvent) -> BaseAgent:
        """
        Routes the event to the correct agent.
        If target is explicitly defined, retrieves it.
        Otherwise, scans capabilities to match dynamically.
        """
        # Explicit target routing
        if event.target:
            agent = self.registry.get_agent(event.target)
            if agent:
                return agent
            raise ValueError(f"Target agent '{event.target}' not registered.")

        # Dynamic routing based on prompt intent / capabilities
        prompt = event.payload.get("prompt", "").lower()
        if "plan" in prompt or "schedule" in prompt or "organize" in prompt:
            return self.registry.get_agent("Planner Agent")
        if "code" in prompt or "write python" in prompt:
            return self.registry.get_agent("Coding Agent")
        if "see" in prompt or "image" in prompt or "scan" in prompt:
            return self.registry.get_agent("Vision Agent")
        if "remember" in prompt or "recall" in prompt:
            return self.registry.get_agent("Memory Agent")
            
        # Default fallback
        return self.registry.get_agent("Conversation Agent")


class AgentOrchestrator:
    """
    Savaan AI Multi-Agent platform orchestrator.
    """
    def __init__(self):
        self.registry = AgentRegistry()
        self.cache = ResultCache()
        self.retry_engine = RetryEngine()
        self.router = AgentRouter(self.registry)
        self.queue = asyncio.Queue()
        self.events_log: List[AgentEvent] = []
        self.results_log: List[AgentResult] = []

    async def dispatch_event(self, event: AgentEvent) -> AgentResult:
        """
        Main entry point for processing agent activities.
        Checks cache, routes, retries, and records result logs.
        """
        self.events_log.append(event)
        
        # 1. Check Result Cache
        cached_res = self.cache.get(event)
        if cached_res:
            logger.info("Serving agent result from cache.")
            return cached_res

        # 2. Route Event to matching Agent
        try:
            agent = self.router.route(event)
        except Exception as e:
            return AgentResult(
                task_id=event.event_id,
                agent_name="Orchestrator Router",
                status="FAILED",
                output={"error": str(e)},
                execution_time_ms=0.0
            )

        # 3. Execute with Retry Engine
        result = await self.retry_engine.execute_with_retry(agent, event)
        
        # 4. Cache successful results
        if result.status == "SUCCESS":
            self.cache.set(event, result)
            
        self.results_log.append(result)
        return result

# Global orchestrator singleton instance
orchestrator = AgentOrchestrator()
