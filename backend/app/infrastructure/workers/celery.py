from celery import Celery
from app.infrastructure.config import settings

# Initialize Celery app instance
celery_app = Celery(
    "savaan_tasks",
    broker=settings.CELERY_BROKER_URL,
    backend=settings.CELERY_RESULT_BACKEND
)

# Optional configuration settings
celery_app.conf.update(
    task_serializer="json",
    accept_content=["json"],
    result_serializer="json",
    timezone="UTC",
    enable_utc=True,
    task_track_started=True
)

# Auto-discover tasks from the workers tasks module
celery_app.autodiscover_tasks(["app.infrastructure.workers"])
