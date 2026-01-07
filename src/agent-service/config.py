"""
Configuration management for Agent Service
"""

from pydantic_settings import BaseSettings
from typing import Optional
import os


class Settings(BaseSettings):
    """Application settings loaded from environment variables"""
    
    # Service Settings
    service_name: str = "AgentService"
    service_version: str = "0.1.0"
    environment: str = "development"
    
    # Server Configuration
    host: str = "0.0.0.0"
    port: int = 8000
    reload: bool = True
    log_level: str = "info"
    
    # CORS Settings
    cors_origins: list[str] = ["*"]  # Configure appropriately for production
    
    # Database (PostgreSQL)
    database_url: Optional[str] = None
    
    # Redis Cache
    redis_url: Optional[str] = None
    redis_password: Optional[str] = None
    
    # RabbitMQ
    rabbitmq_url: Optional[str] = None
    rabbitmq_queue_diagnostics: str = "diagnostics.queue"
    rabbitmq_exchange: str = "aec.events"
    
    # LLM Configuration (Ollama)
    ollama_base_url: str = "http://localhost:11434"
    ollama_model: str = "llama2"
    ollama_temperature: float = 0.7
    ollama_max_tokens: int = 2048
    
    # APS (Autodesk Platform Services)
    aps_client_id: Optional[str] = None
    aps_client_secret: Optional[str] = None
    aps_callback_url: str = "http://localhost:8000/callback"
    
    # Agent Configuration
    agent_mode: str = "safe"  # safe, cautious, aggressive
    agent_timeout: int = 300  # seconds
    agent_max_iterations: int = 10
    agent_require_approval: bool = True
    
    # Logging
    log_format: str = "json"  # json or text
    log_file: str = "agent-service.log"
    
    # Security
    secret_key: Optional[str] = None
    api_key: Optional[str] = None
    
    class Config:
        env_file = ".env"
        env_file_encoding = "utf-8"
        case_sensitive = False


# Create global settings instance
settings = Settings()

