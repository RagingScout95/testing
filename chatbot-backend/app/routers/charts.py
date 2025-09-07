"""
Chart generation endpoints
Dedicated endpoints for chart creation and customization
"""

from fastapi import APIRouter, HTTPException
from pydantic import BaseModel, Field
from typing import List, Dict, Any, Optional
import logging

from app.services.chart_service import chart_service

logger = logging.getLogger(__name__)
router = APIRouter()

class ChartRequest(BaseModel):
    data: List[Dict[str, Any]] = Field(..., description="Data to chart")
    chart_type: str = Field(..., description="Chart type: bar, line, pie, scatter")
    title: str = Field(default="Chart", description="Chart title")
    format_type: str = Field(default="both", description="Output format: png, chartjs, or both")
    x_column: Optional[str] = Field(None, description="X-axis column name")
    y_column: Optional[str] = Field(None, description="Y-axis column name")

class ChartResponse(BaseModel):
    chart_data: Dict[str, Any]
    success: bool = True

@router.post("/charts/generate", response_model=ChartResponse)
async def generate_chart(request: ChartRequest):
    """
    Generate chart from provided data
    """
    try:
        logger.info(f"Generating {request.chart_type} chart with {len(request.data)} data points")
        
        chart_data = await chart_service.generate_chart(
            data=request.data,
            chart_type=request.chart_type,
            title=request.title,
            format_type=request.format_type
        )
        
        if "error" in chart_data:
            raise HTTPException(status_code=400, detail=chart_data["error"])
        
        return ChartResponse(
            chart_data=chart_data,
            success=True
        )
        
    except Exception as e:
        logger.error(f"Chart generation error: {e}")
        raise HTTPException(
            status_code=500,
            detail=f"Chart generation failed: {str(e)}"
        )

@router.get("/charts/types")
async def get_supported_chart_types():
    """
    Get list of supported chart types and their descriptions
    """
    return {
        "supported_types": {
            "bar": {
                "description": "Bar chart for categorical data comparison",
                "best_for": "Comparing quantities across categories"
            },
            "line": {
                "description": "Line chart for trend analysis",
                "best_for": "Showing trends over time or continuous data"
            },
            "pie": {
                "description": "Pie chart for proportion visualization",
                "best_for": "Showing parts of a whole"
            },
            "scatter": {
                "description": "Scatter plot for correlation analysis",
                "best_for": "Showing relationships between two numeric variables"
            }
        },
        "output_formats": {
            "png": "Base64 encoded PNG image",
            "chartjs": "Chart.js compatible JSON data",
            "both": "Both PNG and Chart.js formats"
        }
    }
