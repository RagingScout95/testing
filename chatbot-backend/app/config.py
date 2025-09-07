"""
Configuration settings for the chatbot backend
"""

from pydantic_settings import BaseSettings
from typing import List
import os

class Settings(BaseSettings):
    # Application settings
    APP_NAME: str = "Enterprise Chatbot"
    HOST: str = "localhost"
    PORT: int = 8001
    DEBUG: bool = False
    
    # Database settings
    DATABASE_URL: str = "postgresql://username:password@localhost:5432/enterprise_db"
    DB_POOL_SIZE: int = 10
    DB_MAX_OVERFLOW: int = 20
    
    # Ollama settings
    OLLAMA_HOST: str = "http://localhost:11434"
    OLLAMA_MODEL: str = "phi3.5:3.8b"  # Fast and efficient for business queries
    OLLAMA_TIMEOUT: int = 30
    
    # Security settings
    ALLOWED_ORIGINS: List[str] = ["http://localhost:4200", "http://localhost:8080"]
    MAX_QUERY_LENGTH: int = 500
    MAX_RESPONSE_LENGTH: int = 2000
    
    # Chart settings
    CHART_OUTPUT_DIR: str = "temp_charts"
    CHART_MAX_POINTS: int = 1000
    
    # SQL Security settings
    ALLOWED_TABLES: List[str] = [
        "employees", "employee_skills", "departments", 
        "skills", "projects", "employee_projects",
        "performance_metrics", "training_records"
    ]
    
    FORBIDDEN_KEYWORDS: List[str] = [
        "DROP", "DELETE", "UPDATE", "INSERT", "ALTER", 
        "CREATE", "TRUNCATE", "GRANT", "REVOKE"
    ]
    
    class Config:
        env_file = ".env"
        case_sensitive = True

# Global settings instance
settings = Settings()

# Ensure chart directory exists
os.makedirs(settings.CHART_OUTPUT_DIR, exist_ok=True)
