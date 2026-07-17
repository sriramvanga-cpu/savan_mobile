import os
from pydantic_settings import BaseSettings
from pydantic import Field, computed_field

class Settings(BaseSettings):
    APP_NAME: str = "Savaan Backend API"
    APP_ENV: str = "development"
    DEBUG: bool = True
    API_V1_STR: str = "/api/v1"
    SECRET_KEY: str = "savaan_super_secret_cryptographic_key_signing_jwt_tokens_change_in_production"
    TOKEN_ENCRYPTION_KEY: str = "f3rn3t_symm3tr1c_k3y_f0r_s3cr3t_tokens_32_bytes_length="
    ACCESS_TOKEN_EXPIRE_MINUTES: int = 30
    REFRESH_TOKEN_EXPIRE_DAYS: int = 7
    RATE_LIMIT_PER_MINUTE: int = 60
    ALLOWED_CORS_ORIGINS: str = ""

    # PostgreSQL DB Connection Parameters
    POSTGRES_SERVER: str = "db"
    POSTGRES_USER: str = "savaan_admin"
    POSTGRES_PASSWORD: str = "savaan_secure_db_pass_1984"
    POSTGRES_DB: str = "savaan_prod"
    POSTGRES_PORT: int = 5432

    # Redis Configurations
    REDIS_HOST: str = "redis"
    REDIS_PORT: int = 6379

    # RabbitMQ Configurations
    RABBITMQ_USER: str = "savaan_broker"
    RABBITMQ_PASSWORD: str = "rabbitmq_secret_auth_pass_99"
    RABBITMQ_HOST: str = "rabbitmq"
    RABBITMQ_PORT: int = 5672

    # Qdrant Configurations
    QDRANT_HOST: str = "qdrant"
    QDRANT_PORT: int = 6333

    @computed_field
    @property
    def DATABASE_URL(self) -> str:
        return f"postgresql://{self.POSTGRES_USER}:{self.POSTGRES_PASSWORD}@{self.POSTGRES_SERVER}:{self.POSTGRES_PORT}/{self.POSTGRES_DB}"

    @computed_field
    @property
    def CELERY_BROKER_URL(self) -> str:
        return f"amqp://{self.RABBITMQ_USER}:{self.RABBITMQ_PASSWORD}@{self.RABBITMQ_HOST}:{self.RABBITMQ_PORT}//"

    @computed_field
    @property
    def CELERY_RESULT_BACKEND(self) -> str:
        return f"redis://{self.REDIS_HOST}:{self.REDIS_PORT}/0"

    class Config:
        case_sensitive = True
        env_file = ".env"
        extra = "ignore"

settings = Settings()
