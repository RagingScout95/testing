"""
Production configuration for Python FastAPI backend
Optimized for Windows Server deployment
"""

from pydantic_settings import BaseSettings
from typing import List
import os

class ProductionSettings(BaseSettings):
    # Application settings
    APP_NAME: str = "Enterprise Chatbot"
    HOST: str = "0.0.0.0"  # Listen on all interfaces for server deployment
    PORT: int = 8001
    DEBUG: bool = False  # Disable debug mode in production
    
    # Database settings - Production optimized
    DATABASE_URL: str = "postgresql://chatbot_user:secure_password@localhost:5432/enterprise_db"
    DB_POOL_SIZE: int = 20  # Increased for production load
    DB_MAX_OVERFLOW: int = 40  # Increased for peak loads
    DB_POOL_TIMEOUT: int = 30
    DB_POOL_RECYCLE: int = 3600  # Recycle connections every hour
    
    # Ollama settings - Production optimized
    OLLAMA_HOST: str = "http://localhost:11434"
    OLLAMA_MODEL: str = "phi3.5:3.8b"
    OLLAMA_TIMEOUT: int = 45  # Increased timeout for production
    OLLAMA_MAX_CONCURRENT_REQUESTS: int = 5  # Limit concurrent LLM requests
    
    # Security settings - Production hardened
    ALLOWED_ORIGINS: List[str] = [
        "http://localhost:4200",  # Development Angular
        "http://your-server-ip:8080",  # Production Tomcat
        "http://your-server-ip:4200"   # Production Angular
    ]
    MAX_QUERY_LENGTH: int = 1000  # Increased for complex queries
    MAX_RESPONSE_LENGTH: int = 5000  # Increased for detailed responses
    
    # Chart settings - Production optimized
    CHART_OUTPUT_DIR: str = "temp_charts"
    CHART_MAX_POINTS: int = 2000  # Increased for production datasets
    CHART_CACHE_TTL: int = 300  # Cache charts for 5 minutes
    
    # SQL Security settings - Production hardened
    ALLOWED_TABLES: List[str] = [
        "employees", "employee_skills", "departments", 
        "skills", "projects", "employee_projects",
        "performance_metrics", "training_records",
        "attendance_records", "employee_details",
        "employee_skill_summary", "project_team_summary"
    ]
    
    FORBIDDEN_KEYWORDS: List[str] = [
        "DROP", "DELETE", "UPDATE", "INSERT", "ALTER", 
        "CREATE", "TRUNCATE", "GRANT", "REVOKE", "EXEC",
        "EXECUTE", "CALL", "DECLARE", "CURSOR"
    ]
    
    # Performance settings
    MAX_WORKERS: int = 4  # Number of worker processes
    KEEP_ALIVE: int = 2
    WORKER_CONNECTIONS: int = 1000
    
    # Logging settings
    LOG_LEVEL: str = "INFO"
    LOG_FILE: str = "logs/chatbot.log"
    LOG_MAX_SIZE: int = 100  # MB
    LOG_BACKUP_COUNT: int = 5
    
    # Cache settings
    ENABLE_REDIS: bool = False  # Set to True if Redis is available
    REDIS_URL: str = "redis://localhost:6379/0"
    CACHE_TTL: int = 300  # Default cache TTL in seconds
    
    # Rate limiting
    RATE_LIMIT_ENABLED: bool = True
    RATE_LIMIT_REQUESTS: int = 100  # Requests per minute per IP
    RATE_LIMIT_WINDOW: int = 60  # Window in seconds
    
    # Health check settings
    HEALTH_CHECK_INTERVAL: int = 30  # Seconds
    MAX_DB_CONNECTION_RETRIES: int = 3
    MAX_OLLAMA_RETRIES: int = 3
    
    class Config:
        env_file = ".env"
        case_sensitive = True

# Global production settings instance
production_settings = ProductionSettings()

# Ensure required directories exist
os.makedirs(production_settings.CHART_OUTPUT_DIR, exist_ok=True)
os.makedirs("logs", exist_ok=True)
