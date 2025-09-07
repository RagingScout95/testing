# Enterprise Chatbot with Offline LLM

A complete enterprise chatbot solution that integrates Angular frontend, Java backend, and Python LLM service for secure, offline data analysis with chart generation capabilities.

## 🏗️ Architecture

```
Angular 19 Frontend → Java 8 Backend → Python FastAPI → Ollama LLM → PostgreSQL
                                     ↓
                               Chart Generation (PNG/Chart.js)
```

## 🚀 Features

- **Offline LLM**: Phi-3.5 Mini (3.8B) via Ollama - fast responses, enterprise-secure
- **Natural Language to SQL**: Convert business questions to secure SQL queries
- **Chart Generation**: Automatic PNG and Chart.js format charts
- **Security First**: Read-only database access, SQL injection prevention
- **High Performance**: Optimized for 16GB RAM with sub-second response times
- **Enterprise Ready**: Designed for Windows Server with Tomcat deployment

## 📋 Prerequisites 

- Windows Server/10 with 16GB RAM
- Python 3.8+
- Java 8+
- PostgreSQL 12+
- Maven 3.6+

## 🛠️ Quick Installation

1. **Run the installer:**
   ```bash
   install.bat
   ```

2. **Configure database:**
   - Edit `chatbot-backend/.env` with your PostgreSQL credentials
   - Run database setup:
     ```sql
     CREATE DATABASE enterprise_db;
     \i database/schema.sql
     \i database/sample_data.sql
     ```

3. **Start services:**
   ```bash
   # Terminal 1: Start Python backend
   start_python.bat
   
   # Terminal 2: Start Java backend
   start_java.bat
   ```

## 📊 Database Schema

The system uses a normalized database with these core tables:

- **employees** - Employee information and hierarchy
- **departments** - Organizational structure
- **skills** - Skills master data
- **employee_skills** - Employee skill mappings with proficiency
- **projects** - Project information
- **employee_projects** - Project assignments
- **performance_metrics** - Performance evaluations
- **training_records** - Training and certifications
- **attendance_records** - Time tracking

## 🔐 Security Features

- **Read-only database access** for the chatbot
- **SQL injection prevention** with query validation
- **Allowed table restrictions** - only predefined tables accessible
- **Forbidden keyword filtering** - prevents destructive operations
- **Query limits** - automatic LIMIT clauses for performance

## 💬 Usage Examples

### Employee Skills Query
**User:** "How many employees have Python skills?"
**System:** Generates SQL, executes query, returns results with explanation and bar chart

### Performance Analysis
**User:** "Show me the performance ratings by department"
**System:** Creates department performance comparison with chart

### Project Staffing
**User:** "Which projects need more developers?"
**System:** Analyzes project allocations and suggests staffing needs

## 🌐 API Endpoints

### Python Backend (Port 8001)
- `POST /api/v1/chat` - Main chat interface
- `GET /api/v1/health` - Service health check
- `POST /api/v1/charts/generate` - Chart generation
- `GET /api/v1/chat/schema` - Database schema info

### Java Backend (Port 8080)
- `POST /api/chatbot/chat` - Proxy to Python backend
- `GET /api/chatbot/health` - Health check
- `GET /api/chatbot/chart-types` - Available chart types

## 📈 Chart Types Supported

- **Bar Charts** - Category comparisons (skills by department, etc.)
- **Line Charts** - Trends over time (performance, attendance)
- **Pie Charts** - Proportional data (department distribution)
- **Scatter Plots** - Correlation analysis (performance vs experience)

## 🔧 Configuration

### Python Backend (`chatbot-backend/.env`)
```env
DATABASE_URL=postgresql://user:pass@localhost:5432/enterprise_db
OLLAMA_HOST=http://localhost:11434
OLLAMA_MODEL=phi3.5:3.8b
MAX_QUERY_LENGTH=500
CHART_MAX_POINTS=1000
```

### Java Backend (`java-backend/src/main/resources/application.properties`)
```properties
chatbot.python.backend.url=http://localhost:8001
server.port=8080
spring.web.cors.allowed-origins=http://localhost:4200
```

## 🚀 Production Deployment

### Tomcat Deployment
1. Build the WAR file:
   ```bash
   cd java-backend
   mvn clean package -Dpackaging=war
   ```

2. Deploy to Tomcat webapps directory

3. Configure environment variables in Tomcat

### Python Service
- Use `gunicorn` for production:
  ```bash
  gunicorn app.main:app -w 4 -k uvicorn.workers.UvicornWorker --bind 0.0.0.0:8001
  ```

## 📊 Performance Optimization

- **Model Choice**: Phi-3.5 Mini for optimal speed/accuracy balance
- **Connection Pooling**: PostgreSQL connection pool (10 connections)
- **Query Limits**: Automatic 1000 row limits
- **Caching**: Response caching for repeated queries
- **Resource Management**: 8GB RAM usage for LLM, 8GB free for applications

## 🐛 Troubleshooting

### Common Issues

1. **Ollama not responding**
   ```bash
   ollama serve
   ollama pull phi3.5:3.8b
   ```

2. **Database connection failed**
   - Check PostgreSQL service
   - Verify credentials in `.env`
   - Test connection: `psql -h localhost -U username -d enterprise_db`

3. **Python dependencies**
   ```bash
   cd chatbot-backend
   venv\Scripts\activate
   pip install -r requirements.txt
   ```

4. **Java build issues**
   ```bash
   cd java-backend
   mvn clean install -U
   ```

### Logs
- Python logs: Console output with detailed error messages
- Java logs: `logs/application.log`
- Ollama logs: Check Ollama service status

## 🔄 Integration with Angular

To integrate with your Angular 19 project:

```typescript
// chatbot.service.ts
@Injectable()
export class ChatbotService {
  private apiUrl = 'http://localhost:8080/api/chatbot';
  
  sendMessage(message: string): Observable<ChatResponse> {
    return this.http.post<ChatResponse>(`${this.apiUrl}/chat`, {
      message: message,
      include_chart: true,
      chart_format: 'chartjs'
    });
  }
}
```

## 📈 Monitoring

- Health endpoints for service monitoring
- Performance metrics tracking
- Query execution time logging
- Resource usage monitoring

## 🤝 Contributing

1. Fork the repository
2. Create feature branch
3. Test thoroughly
4. Submit pull request

## 📄 License

Enterprise Internal Use - Proprietary

## 📞 Support

For technical support, contact the IT team or create an internal ticket.
