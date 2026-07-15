import abc
import time
import datetime
from app.agents.models import AgentEvent, AgentResult, AgentMetadata

class BaseAgent(abc.ABC):
    """
    Abstract Base Class for all AI Orchestration Agents in Savaan.
    """
    def __init__(self, name: str, description: str, capabilities: list[str]):
        self.metadata = AgentMetadata(
            name=name,
            description=description,
            capabilities=capabilities,
            is_active=True
        )

    @abc.abstractmethod
    async def execute(self, event: AgentEvent) -> AgentResult:
        """
        Processes an incoming AgentEvent and returns an AgentResult.
        """
        pass

    def create_result(
        self,
        task_id: str,
        status: str,
        output: dict,
        logs: list[str],
        start_time: float
    ) -> AgentResult:
        """
        Helper method to compile the AgentResult with execution time.
        """
        duration = (time.perf_counter() - start_time) * 1000.0
        return AgentResult(
            task_id=task_id,
            agent_name=self.metadata.name,
            status=status,
            output=output,
            reasoning_logs=logs,
            execution_time_ms=round(duration, 2),
            timestamp=datetime.datetime.utcnow()
        )
