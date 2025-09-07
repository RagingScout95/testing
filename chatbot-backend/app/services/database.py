"""
Database service with security-first approach
Read-only access with query validation
"""

from sqlalchemy import create_engine, text, MetaData, inspect
from sqlalchemy.orm import sessionmaker
from sqlalchemy.pool import QueuePool
import logging
from typing import List, Dict, Any, Optional
import re

from app.config import settings

logger = logging.getLogger(__name__)

class DatabaseService:
    def __init__(self):
        self.engine = None
        self.SessionLocal = None
        self.metadata = None
        self.schema_info = ""
        
    async def initialize(self):
        """Initialize database connection with read-only user"""
        try:
            # Create engine with connection pooling
            self.engine = create_engine(
                settings.DATABASE_URL,
                poolclass=QueuePool,
                pool_size=settings.DB_POOL_SIZE,
                max_overflow=settings.DB_MAX_OVERFLOW,
                pool_pre_ping=True,
                echo=settings.DEBUG
            )
            
            # Create session factory
            self.SessionLocal = sessionmaker(
                autocommit=False,
                autoflush=False,
                bind=self.engine
            )
            
            # Load metadata and schema info
            self.metadata = MetaData()
            self.metadata.reflect(bind=self.engine)
            
            # Generate schema information for LLM
            await self._generate_schema_info()
            
            logger.info("Database service initialized successfully")
            
        except Exception as e:
            logger.error(f"Failed to initialize database: {e}")
            raise
    
    async def _generate_schema_info(self):
        """Generate schema information for LLM context"""
        try:
            inspector = inspect(self.engine)
            schema_parts = []
            
            for table_name in settings.ALLOWED_TABLES:
                if table_name in inspector.get_table_names():
                    # Get table columns
                    columns = inspector.get_columns(table_name)
                    
                    column_info = []
                    for col in columns:
                        col_type = str(col['type'])
                        nullable = "NULL" if col['nullable'] else "NOT NULL"
                        column_info.append(f"  {col['name']} {col_type} {nullable}")
                    
                    table_schema = f"Table: {table_name}\n" + "\n".join(column_info)
                    schema_parts.append(table_schema)
            
            self.schema_info = "\n\n".join(schema_parts)
            logger.info("Schema information generated for LLM")
            
        except Exception as e:
            logger.error(f"Error generating schema info: {e}")
            self.schema_info = "Schema information unavailable"
    
    def validate_sql_query(self, query: str) -> bool:
        """Validate SQL query for security"""
        query_upper = query.upper().strip()
        
        # Check for forbidden keywords
        for keyword in settings.FORBIDDEN_KEYWORDS:
            if keyword in query_upper:
                logger.warning(f"Forbidden keyword '{keyword}' found in query")
                return False
        
        # Must start with SELECT
        if not query_upper.startswith('SELECT'):
            logger.warning("Query must start with SELECT")
            return False
        
        # Check table names
        query_tables = self._extract_table_names(query)
        for table in query_tables:
            if table not in settings.ALLOWED_TABLES:
                logger.warning(f"Table '{table}' not in allowed list")
                return False
        
        # Add LIMIT if not present
        if 'LIMIT' not in query_upper:
            if not query.rstrip().endswith(';'):
                query += f" LIMIT {settings.CHART_MAX_POINTS}"
            else:
                query = query.rstrip()[:-1] + f" LIMIT {settings.CHART_MAX_POINTS};"
        
        return True
    
    def _extract_table_names(self, query: str) -> List[str]:
        """Extract table names from SQL query"""
        # Simple regex to find table names after FROM and JOIN
        pattern = r'(?:FROM|JOIN)\s+(\w+)'
        matches = re.findall(pattern, query, re.IGNORECASE)
        return [match.lower() for match in matches]
    
    async def execute_query(self, query: str) -> List[Dict[str, Any]]:
        """Execute validated SQL query and return results"""
        if not self.validate_sql_query(query):
            raise ValueError("Invalid or unsafe SQL query")
        
        try:
            with self.engine.connect() as connection:
                # Set transaction to read-only
                connection.execute(text("SET TRANSACTION READ ONLY"))
                
                # Execute query
                result = connection.execute(text(query))
                
                # Convert to list of dictionaries
                columns = result.keys()
                rows = []
                for row in result:
                    row_dict = {}
                    for i, column in enumerate(columns):
                        row_dict[column] = row[i]
                    rows.append(row_dict)
                
                logger.info(f"Query executed successfully, returned {len(rows)} rows")
                return rows
                
        except Exception as e:
            logger.error(f"Error executing query: {e}")
            raise
    
    def get_schema_info(self) -> str:
        """Get schema information for LLM context"""
        return self.schema_info
    
    async def test_connection(self) -> bool:
        """Test database connection"""
        try:
            with self.engine.connect() as connection:
                connection.execute(text("SELECT 1"))
            return True
        except Exception as e:
            logger.error(f"Database connection test failed: {e}")
            return False

# Global database service instance
db_service = DatabaseService()

async def init_db():
    """Initialize database service"""
    await db_service.initialize()

def get_db_service() -> DatabaseService:
    """Get database service instance"""
    return db_service
