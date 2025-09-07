"""
Chat endpoints for the enterprise chatbot
Handles natural language queries and returns SQL results with explanations
"""

from fastapi import APIRouter, HTTPException, Depends
from pydantic import BaseModel, Field
from typing import Optional, Dict, Any
import logging

from app.services.database import get_db_service, DatabaseService
from app.services.ollama_service import OllamaService
from app.services.chart_service import chart_service
from app.config import settings

logger = logging.getLogger(__name__)
router = APIRouter()

# Initialize services
ollama_service = OllamaService()

class ChatRequest(BaseModel):
    message: str = Field(..., min_length=1, max_length=settings.MAX_QUERY_LENGTH)
    include_chart: bool = Field(default=True, description="Whether to generate charts when appropriate")
    chart_format: str = Field(default="both", description="Chart format: png, chartjs, or both")

class ChatResponse(BaseModel):
    response: str
    data: Optional[list] = None
    chart: Optional[Dict[str, Any]] = None
    sql_query: Optional[str] = None
    chart_type: Optional[str] = None
    success: bool = True

@router.post("/chat", response_model=ChatResponse)
async def chat_with_bot(
    request: ChatRequest,
    db_service: DatabaseService = Depends(get_db_service)
):
    """
    Main chat endpoint that processes natural language queries
    """
    try:
        logger.info(f"Received chat request: {request.message}")
        
        # Get schema information for LLM context
        schema_info = db_service.get_schema_info()
        
        # Generate SQL query from natural language
        sql_query = await ollama_service.generate_sql_query(
            request.message, 
            schema_info
        )
        
        logger.info(f"Generated SQL: {sql_query}")
        
        # Execute the query
        query_results = await db_service.execute_query(sql_query)
        
        # Determine if chart should be generated
        chart_data = None
        chart_type = None
        
        if request.include_chart and query_results:
            # Let AI suggest chart type
            chart_type = await ollama_service.suggest_chart_type(
                query_results, 
                request.message
            )
            
            if chart_type:
                chart_data = await chart_service.generate_chart(
                    data=query_results,
                    chart_type=chart_type,
                    title=f"Analysis: {request.message}",
                    format_type=request.chart_format
                )
        
        # Generate explanation
        explanation = await ollama_service.explain_results(
            request.message,
            query_results,
            chart_type
        )
        
        return ChatResponse(
            response=explanation,
            data=query_results,
            chart=chart_data,
            sql_query=sql_query,
            chart_type=chart_type,
            success=True
        )
        
    except ValueError as e:
        # SQL validation errors
        logger.warning(f"SQL validation error: {e}")
        raise HTTPException(
            status_code=400,
            detail=f"Invalid query: {str(e)}"
        )
    
    except Exception as e:
        logger.error(f"Chat processing error: {e}")
        raise HTTPException(
            status_code=500,
            detail="Sorry, I encountered an error processing your request. Please try rephrasing your question."
        )

@router.post("/chat/sql-direct")
async def execute_sql_direct(
    sql_query: str,
    db_service: DatabaseService = Depends(get_db_service)
):
    """
    Direct SQL execution endpoint (for debugging/admin use)
    """
    try:
        # Validate and execute query
        results = await db_service.execute_query(sql_query)
        
        return {
            "success": True,
            "data": results,
            "row_count": len(results)
        }
        
    except ValueError as e:
        raise HTTPException(status_code=400, detail=str(e))
    except Exception as e:
        logger.error(f"Direct SQL execution error: {e}")
        raise HTTPException(status_code=500, detail=str(e))

@router.get("/chat/schema")
async def get_schema_info(db_service: DatabaseService = Depends(get_db_service)):
    """
    Get database schema information
    """
    try:
        schema_info = db_service.get_schema_info()
        allowed_tables = settings.ALLOWED_TABLES
        
        return {
            "schema_info": schema_info,
            "allowed_tables": allowed_tables,
            "forbidden_keywords": settings.FORBIDDEN_KEYWORDS
        }
        
    except Exception as e:
        logger.error(f"Schema info error: {e}")
        raise HTTPException(status_code=500, detail=str(e))
