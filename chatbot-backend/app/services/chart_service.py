"""
Chart generation service
Supports both PNG images and Chart.js JSON format
"""

import matplotlib.pyplot as plt
import seaborn as sns
import pandas as pd
import plotly.graph_objects as go
import plotly.express as px
from plotly.utils import PlotlyJSONEncoder
import json
import base64
from io import BytesIO
import os
from typing import List, Dict, Any, Optional, Tuple
import logging

from app.config import settings

logger = logging.getLogger(__name__)

# Set matplotlib backend for headless operation
plt.switch_backend('Agg')

class ChartService:
    def __init__(self):
        self.output_dir = settings.CHART_OUTPUT_DIR
        os.makedirs(self.output_dir, exist_ok=True)
    
    async def generate_chart(
        self, 
        data: List[Dict[str, Any]], 
        chart_type: str, 
        title: str = "Data Analysis",
        format_type: str = "both"  # "png", "chartjs", or "both"
    ) -> Dict[str, Any]:
        """
        Generate chart in specified format(s)
        
        Args:
            data: Query results
            chart_type: Type of chart (bar, line, pie, scatter)
            title: Chart title
            format_type: Output format(s)
            
        Returns:
            Dictionary with chart data in requested format(s)
        """
        if not data:
            return {"error": "No data provided for chart generation"}
        
        try:
            # Convert to DataFrame
            df = pd.DataFrame(data)
            
            # Determine chart configuration
            chart_config = self._analyze_data_for_chart(df, chart_type)
            
            result = {}
            
            if format_type in ["png", "both"]:
                png_b64 = await self._generate_png_chart(df, chart_config, title)
                result["png_base64"] = png_b64
            
            if format_type in ["chartjs", "both"]:
                chartjs_data = await self._generate_chartjs_data(df, chart_config, title)
                result["chartjs_data"] = chartjs_data
            
            return result
            
        except Exception as e:
            logger.error(f"Error generating chart: {e}")
            return {"error": f"Chart generation failed: {str(e)}"}
    
    def _analyze_data_for_chart(self, df: pd.DataFrame, chart_type: str) -> Dict[str, Any]:
        """Analyze DataFrame and determine chart configuration"""
        numeric_columns = df.select_dtypes(include=['number']).columns.tolist()
        categorical_columns = df.select_dtypes(include=['object', 'category']).columns.tolist()
        
        config = {
            "chart_type": chart_type,
            "numeric_columns": numeric_columns,
            "categorical_columns": categorical_columns
        }
        
        # Determine x and y axes based on data types
        if len(categorical_columns) > 0 and len(numeric_columns) > 0:
            config["x_column"] = categorical_columns[0]
            config["y_column"] = numeric_columns[0]
        elif len(numeric_columns) >= 2:
            config["x_column"] = numeric_columns[0]
            config["y_column"] = numeric_columns[1]
        elif len(categorical_columns) >= 2:
            config["x_column"] = categorical_columns[0]
            config["y_column"] = categorical_columns[1]
        else:
            # Fallback: use first two columns
            columns = df.columns.tolist()
            config["x_column"] = columns[0] if len(columns) > 0 else None
            config["y_column"] = columns[1] if len(columns) > 1 else columns[0]
        
        return config
    
    async def _generate_png_chart(self, df: pd.DataFrame, config: Dict[str, Any], title: str) -> str:
        """Generate PNG chart using matplotlib/seaborn"""
        try:
            plt.figure(figsize=(12, 8))
            plt.style.use('seaborn-v0_8')
            
            chart_type = config["chart_type"]
            x_col = config["x_column"]
            y_col = config["y_column"]
            
            if chart_type == "bar":
                if x_col and y_col:
                    # Group by x_col and sum y_col if needed
                    if df[x_col].dtype == 'object':
                        grouped_data = df.groupby(x_col)[y_col].sum().reset_index()
                        plt.bar(grouped_data[x_col], grouped_data[y_col])
                    else:
                        plt.bar(df[x_col], df[y_col])
                    plt.xlabel(x_col)
                    plt.ylabel(y_col)
            
            elif chart_type == "line":
                if x_col and y_col:
                    plt.plot(df[x_col], df[y_col], marker='o')
                    plt.xlabel(x_col)
                    plt.ylabel(y_col)
            
            elif chart_type == "pie":
                if x_col and y_col:
                    # Group data for pie chart
                    grouped_data = df.groupby(x_col)[y_col].sum()
                    plt.pie(grouped_data.values, labels=grouped_data.index, autopct='%1.1f%%')
                elif x_col:
                    # Count occurrences
                    value_counts = df[x_col].value_counts()
                    plt.pie(value_counts.values, labels=value_counts.index, autopct='%1.1f%%')
            
            elif chart_type == "scatter":
                if x_col and y_col:
                    plt.scatter(df[x_col], df[y_col])
                    plt.xlabel(x_col)
                    plt.ylabel(y_col)
            
            plt.title(title)
            plt.xticks(rotation=45)
            plt.tight_layout()
            
            # Convert to base64
            buffer = BytesIO()
            plt.savefig(buffer, format='png', dpi=300, bbox_inches='tight')
            buffer.seek(0)
            
            png_base64 = base64.b64encode(buffer.getvalue()).decode('utf-8')
            
            plt.close()
            return png_base64
            
        except Exception as e:
            logger.error(f"Error generating PNG chart: {e}")
            plt.close()
            raise
    
    async def _generate_chartjs_data(self, df: pd.DataFrame, config: Dict[str, Any], title: str) -> Dict[str, Any]:
        """Generate Chart.js compatible data structure"""
        try:
            chart_type = config["chart_type"]
            x_col = config["x_column"]
            y_col = config["y_column"]
            
            # Prepare data based on chart type
            if chart_type == "pie":
                if x_col and y_col:
                    grouped_data = df.groupby(x_col)[y_col].sum().reset_index()
                    labels = grouped_data[x_col].tolist()
                    data = grouped_data[y_col].tolist()
                elif x_col:
                    value_counts = df[x_col].value_counts()
                    labels = value_counts.index.tolist()
                    data = value_counts.values.tolist()
                else:
                    labels = []
                    data = []
                
                chartjs_data = {
                    "type": "pie",
                    "data": {
                        "labels": labels,
                        "datasets": [{
                            "data": data,
                            "backgroundColor": [
                                "#FF6384", "#36A2EB", "#FFCE56", "#4BC0C0",
                                "#9966FF", "#FF9F40", "#FF6384", "#C9CBCF"
                            ]
                        }]
                    },
                    "options": {
                        "responsive": True,
                        "plugins": {
                            "title": {
                                "display": True,
                                "text": title
                            }
                        }
                    }
                }
            
            else:  # bar, line, scatter
                if x_col and y_col:
                    if chart_type == "bar" and df[x_col].dtype == 'object':
                        # Group categorical data
                        grouped_data = df.groupby(x_col)[y_col].sum().reset_index()
                        labels = grouped_data[x_col].tolist()
                        data = grouped_data[y_col].tolist()
                    else:
                        labels = df[x_col].tolist()
                        data = df[y_col].tolist()
                else:
                    labels = list(range(len(df)))
                    data = df.iloc[:, 0].tolist() if len(df.columns) > 0 else []
                
                chartjs_data = {
                    "type": chart_type if chart_type != "scatter" else "scatter",
                    "data": {
                        "labels": labels,
                        "datasets": [{
                            "label": y_col or "Value",
                            "data": data,
                            "backgroundColor": "#36A2EB",
                            "borderColor": "#36A2EB",
                            "borderWidth": 1
                        }]
                    },
                    "options": {
                        "responsive": True,
                        "plugins": {
                            "title": {
                                "display": True,
                                "text": title
                            }
                        },
                        "scales": {
                            "x": {
                                "title": {
                                    "display": True,
                                    "text": x_col or "X Axis"
                                }
                            },
                            "y": {
                                "title": {
                                    "display": True,
                                    "text": y_col or "Y Axis"
                                }
                            }
                        }
                    }
                }
            
            return chartjs_data
            
        except Exception as e:
            logger.error(f"Error generating Chart.js data: {e}")
            raise

# Global chart service instance
chart_service = ChartService()
