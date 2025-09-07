"""
Ollama LLM service for fast offline inference
Optimized for business queries and SQL generation
"""

import ollama
import asyncio
import logging
from typing import Dict, Any, Optional
from app.config import settings

logger = logging.getLogger(__name__)

class OllamaService:
    def __init__(self):
        self.client = None
        self.model = settings.OLLAMA_MODEL
        self.is_initialized = False
        
    async def initialize(self):
        """Initialize Ollama connection and ensure model is available"""
        try:
            # Initialize Ollama client
            self.client = ollama.AsyncClient(host=settings.OLLAMA_HOST)
            
            # Check if model exists, if not pull it
            models = await self.client.list()
            model_names = [model['name'] for model in models['models']]
            
            if self.model not in model_names:
                logger.info(f"Pulling model {self.model}...")
                await self.client.pull(self.model)
                logger.info(f"Model {self.model} pulled successfully")
            
            # Test the model with a simple query
            test_response = await self.client.generate(
                model=self.model,
                prompt="Test: What is 2+2?",
                options={"temperature": 0.1, "num_predict": 50}
            )
            
            if test_response:
                self.is_initialized = True
                logger.info(f"Ollama service initialized with model {self.model}")
            else:
                raise Exception("Model test failed")
                
        except Exception as e:
            logger.error(f"Failed to initialize Ollama: {e}")
            raise
    
    async def generate_sql_query(self, user_question: str, schema_info: str) -> str:
        """Generate SQL query from natural language question"""
        if not self.is_initialized:
            raise Exception("Ollama service not initialized")
        
        prompt = f"""You are a SQL expert. Convert the following natural language question into a PostgreSQL query.

Database Schema:
{schema_info}

Security Rules:
- Only use SELECT statements
- Only query from allowed tables
- Use proper JOIN conditions
- Limit results to maximum 1000 rows
- Always include WHERE clauses when filtering

User Question: {user_question}

Generate ONLY the SQL query without any explanation:"""

        try:
            response = await self.client.generate(
                model=self.model,
                prompt=prompt,
                options={
                    "temperature": 0.1,  # Low temperature for consistent SQL
                    "num_predict": 200,
                    "stop": ["\n\n", "```"]
                }
            )
            
            sql_query = response['response'].strip()
            
            # Remove any SQL code block markers
            if sql_query.startswith("```sql"):
                sql_query = sql_query[6:]
            if sql_query.startswith("```"):
                sql_query = sql_query[3:]
            if sql_query.endswith("```"):
                sql_query = sql_query[:-3]
                
            return sql_query.strip()
            
        except Exception as e:
            logger.error(f"Error generating SQL: {e}")
            raise
    
    async def explain_results(self, user_question: str, query_results: list, chart_type: Optional[str] = None) -> str:
        """Generate human-friendly explanation of query results"""
        if not self.is_initialized:
            raise Exception("Ollama service not initialized")
        
        # Limit results for explanation (first 10 rows)
        sample_results = query_results[:10] if len(query_results) > 10 else query_results
        total_rows = len(query_results)
        
        prompt = f"""You are a business analyst. Explain the following data results in a clear, professional manner.

User Question: {user_question}

Data Results ({total_rows} total rows):
{sample_results}

Instructions:
- Provide a clear, business-friendly explanation
- Highlight key insights and patterns
- Keep response under 300 words
- If chart was generated, mention it
- Be specific about numbers and trends

Chart Type: {chart_type if chart_type else 'None'}

Explanation:"""

        try:
            response = await self.client.generate(
                model=self.model,
                prompt=prompt,
                options={
                    "temperature": 0.3,  # Slightly higher for more natural language
                    "num_predict": 400
                }
            )
            
            return response['response'].strip()
            
        except Exception as e:
            logger.error(f"Error explaining results: {e}")
            return f"Found {total_rows} results for your query about '{user_question}'"
    
    async def suggest_chart_type(self, query_results: list, user_question: str) -> Optional[str]:
        """Suggest appropriate chart type based on data and question"""
        if not query_results or len(query_results) == 0:
            return None
            
        # Simple heuristics for chart type
        sample_row = query_results[0] if query_results else {}
        num_columns = len(sample_row)
        
        # Count numeric vs text columns
        numeric_cols = 0
        for value in sample_row.values():
            if isinstance(value, (int, float)):
                numeric_cols += 1
        
        question_lower = user_question.lower()
        
        # Chart type suggestions
        if "trend" in question_lower or "over time" in question_lower:
            return "line"
        elif "compare" in question_lower or "comparison" in question_lower:
            return "bar"
        elif "distribution" in question_lower or "percentage" in question_lower:
            return "pie"
        elif numeric_cols >= 2:
            return "scatter"
        elif numeric_cols == 1:
            return "bar"
        else:
            return "bar"  # Default fallback
