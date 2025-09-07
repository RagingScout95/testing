"""
Health check and system status endpoints
"""

from fastapi import APIRouter, Depends
from pydantic import BaseModel
import logging
from datetime import datetime

from app.services.database import get_db_service, DatabaseService
from app.services.ollama_service import OllamaService
from app.config import settings

logger = logging.getLogger(__name__)
router = APIRouter()

class HealthResponse(BaseModel):
    status: str
    timestamp: str
    version: str
    services: dict

@router.get("/health", response_model=HealthResponse)
async def health_check(db_service: DatabaseService = Depends(get_db_service)):
    """
    Comprehensive health check for all services
    """
    services_status = {}
    overall_status = "healthy"
    
    # Check database
    try:
        db_healthy = await db_service.test_connection()
        services_status["database"] = "healthy" if db_healthy else "unhealthy"
        if not db_healthy:
            overall_status = "unhealthy"
    except Exception as e:
        services_status["database"] = f"error: {str(e)}"
        overall_status = "unhealthy"
    
    # Check Ollama service
    try:
        ollama_service = OllamaService()
        services_status["ollama"] = "healthy" if ollama_service.is_initialized else "not_initialized"
        if not ollama_service.is_initialized:
            overall_status = "degraded"
    except Exception as e:
        services_status["ollama"] = f"error: {str(e)}"
        overall_status = "unhealthy"
    
    # Additional system info
    services_status["config"] = {
        "ollama_model": settings.OLLAMA_MODEL,
        "allowed_tables": len(settings.ALLOWED_TABLES),
        "max_query_length": settings.MAX_QUERY_LENGTH
    }
    
    return HealthResponse(
        status=overall_status,
        timestamp=datetime.utcnow().isoformat(),
        version="1.0.0",
        services=services_status
    )

@router.get("/ping")
async def ping():
    """
    Simple ping endpoint
    """
    return {"message": "pong", "timestamp": datetime.utcnow().isoformat()}
