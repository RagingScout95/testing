# Enterprise Chatbot - Offline Deployment Guide

Complete guide for deploying the Enterprise Chatbot system to an offline Windows server.

## 🎯 Deployment Overview

Since your Windows server has **no internet access**, you'll need to:
1. **Prepare everything on your local machine** (with internet)
2. **Copy the complete package** to your Windows server
3. **Install and configure** on the offline server

## 🏗️ Architecture Reminder

```
Angular 19 Frontend → Java 8 Backend → Python FastAPI → Ollama LLM → PostgreSQL
                                     ↓
                               Chart Generation (PNG/Chart.js)
```

## 📋 Prerequisites

### Local Machine (with internet):
- Windows 10/11
- Python 3.8+
- Java 8+
- Maven 3.6+
- Internet connection

### Windows Server (offline):
- Windows Server 2016+ or Windows 10+
- 16GB RAM minimum
- 4+ CPU cores
- 50GB free disk space
- PostgreSQL 12+ installed
- Java 8+ installed
- Python 3.8+ installed

## 🚀 Step-by-Step Deployment

### Phase 1: Prepare on Local Machine

1. **Clone/Download the project:**
   ```cmd
   # Download all project files to your local machine
   ```

2. **Run the deployment preparation:**
   ```cmd
   deploy_to_server.bat
   ```
   Choose option 1: "Create OFFLINE deployment package"

3. **What this does:**
   - Downloads Ollama for Windows
   - Downloads and exports Phi-3.5 model
   - Downloads all Python dependencies
   - Builds Java application
   - Creates complete offline package

4. **Package created:**
   ```
   enterprise-chatbot-deploy/
   ├── ollama/                    # Ollama installer + model
   ├── python-deps/               # All Python packages
   ├── chatbot-backend/           # Python application
   ├── java-backend/              # Java source
   ├── chatbot-integration-1.0.0.jar  # Built Java app
   ├── database/                  # SQL scripts
   ├── scripts/                   # Installation scripts
   ├── config/                    # Configuration templates
   └── README_SERVER_DEPLOYMENT.md
   ```

### Phase 2: Copy to Windows Server

1. **Transfer the package:**
   ```cmd
   # Copy entire 'enterprise-chatbot-deploy' folder to your Windows server
   # Use USB drive, network share, or any available method
   ```

### Phase 3: Install on Windows Server

1. **Setup PostgreSQL database:**
   ```cmd
   # Connect to PostgreSQL
   psql -U postgres

   # Create database
   CREATE DATABASE enterprise_db;
   \q

   # Import schema and data
   psql -U postgres -d enterprise_db -f database\schema.sql
   psql -U postgres -d enterprise_db -f database\sample_data.sql
   ```

2. **Run server installation:**
   ```cmd
   cd enterprise-chatbot-deploy\scripts
   install_server.bat
   ```

3. **Configure database connection:**
   ```cmd
   configure_server.bat
   ```
   This will prompt for your database credentials.

4. **Start the services:**
   ```cmd
   # Terminal 1: Start Python backend
   start_python_server.bat

   # Terminal 2: Start Java backend  
   start_java_server.bat
   ```

### Phase 4: Verify Installation

1. **Check services:**
   ```cmd
   # Python API health check
   curl http://localhost:8001/api/v1/health

   # Java API health check
   curl http://localhost:8080/api/chatbot/health

   # Ollama service
   curl http://localhost:11434/api/tags
   ```

2. **Test the chatbot:**
   ```cmd
   # Send a test message
   curl -X POST http://localhost:8080/api/chatbot/chat \
     -H "Content-Type: application/json" \
     -d '{"message": "How many employees do we have?"}'
   ```

## 🏭 Production Deployment Options

### Option A: Standalone Services (Recommended)

**Advantages:**
- Easy to manage and debug
- Full control over each service
- Better for development/testing

**Setup:**
- Run Python and Java as separate processes
- Use provided startup scripts
- Configure as Windows services for auto-start

### Option B: Tomcat Deployment

**Advantages:**
- Enterprise standard
- Better for production environments
- Integrated with existing Tomcat infrastructure

**Setup:**
1. **Create Tomcat package:**
   ```cmd
   # On local machine
   deploy_to_server.bat
   # Choose option 2: "Create TOMCAT deployment package"
   ```

2. **Deploy to Tomcat:**
   ```cmd
   # Copy tomcat-deployment folder to server
   cd tomcat-deployment\scripts
   configure_tomcat.bat
   start_tomcat.bat
   ```

## ⚙️ Production Configuration

### Windows Service Setup

For production, run Python backend as Windows service:

```cmd
# Install service
cd production_config
python windows_service.py install

# Start service
net start EnterpriseChatbot
```

### Performance Optimization

1. **JVM Settings (Java):**
   ```cmd
   set JAVA_OPTS=-Xmx4g -Xms2g -XX:+UseG1GC
   ```

2. **Python Workers:**
   ```cmd
   # Gunicorn with 4 workers (optimal for 4-core CPU)
   gunicorn app.main:app -c production_config/gunicorn.conf.py
   ```

3. **Database Connection Pooling:**
   - Pool size: 20 connections
   - Max overflow: 40 connections
   - Connection recycling: 1 hour

### Security Configuration

1. **Firewall Rules:**
   ```cmd
   # Allow required ports
   netsh advfirewall firewall add rule name="Chatbot Python" dir=in action=allow protocol=TCP localport=8001
   netsh advfirewall firewall add rule name="Chatbot Java" dir=in action=allow protocol=TCP localport=8080
   netsh advfirewall firewall add rule name="Ollama" dir=in action=allow protocol=TCP localport=11434
   ```

2. **Database Security:**
   - Create read-only user for chatbot
   - Restrict to allowed tables only
   - Enable connection logging

### Monitoring Setup

1. **Health Checks:**
   - `/api/v1/health` - Python service
   - `/api/chatbot/health` - Java service
   - Monitor every 30 seconds

2. **Logging:**
   - Python logs: `logs/chatbot.log`
   - Java logs: `logs/application.log`
   - Ollama logs: Windows Event Viewer

## 🔧 Troubleshooting

### Common Issues

1. **Ollama not starting:**
   ```cmd
   # Check if service is running
   ollama serve
   
   # Reload model
   ollama pull phi3.5:3.8b
   ```

2. **Database connection failed:**
   ```cmd
   # Test connection
   psql -h localhost -U username -d enterprise_db
   
   # Check .env file
   cat chatbot-backend\.env
   ```

3. **Python dependencies missing:**
   ```cmd
   cd chatbot-backend
   venv\Scripts\activate
   pip install --no-index --find-links ..\python-deps -r requirements.txt
   ```

4. **Java build issues:**
   ```cmd
   cd java-backend
   mvn clean install -U
   ```

### Log Locations

- **Python:** `chatbot-backend/logs/`
- **Java:** `java-backend/logs/`
- **Ollama:** Windows Event Viewer
- **Tomcat:** `%CATALINA_HOME%/logs/`

### Performance Issues

1. **Slow LLM responses:**
   - Check available RAM (should have 8GB+ free)
   - Monitor CPU usage during queries
   - Consider upgrading to larger Ollama model

2. **Database slow queries:**
   - Check connection pool status
   - Review query execution plans
   - Consider adding indexes

## 📱 Angular Integration

To integrate with your Angular 19 frontend:

```typescript
// environment.ts
export const environment = {
  production: true,
  chatbotApiUrl: 'http://your-server-ip:8080/api/chatbot'
};

// chatbot.service.ts
@Injectable()
export class ChatbotService {
  private apiUrl = environment.chatbotApiUrl;
  
  sendMessage(message: string): Observable<ChatResponse> {
    return this.http.post<ChatResponse>(`${this.apiUrl}/chat`, {
      message: message,
      include_chart: true,
      chart_format: 'chartjs'
    });
  }
}
```

## 📊 System Monitoring

### Key Metrics to Monitor

1. **Response Times:**
   - Python API: < 5 seconds
   - Java API: < 1 second
   - Ollama LLM: < 10 seconds

2. **Resource Usage:**
   - RAM: < 14GB used (2GB free minimum)
   - CPU: < 80% sustained
   - Disk: Monitor log file sizes

3. **Error Rates:**
   - HTTP 5xx errors < 1%
   - Database connection errors: 0
   - LLM timeouts < 5%

## 🔄 Updates and Maintenance

### Updating the System

1. **Update Python dependencies:**
   ```cmd
   # On local machine with internet
   pip download -r requirements.txt -d python-deps-new
   # Copy to server and reinstall
   ```

2. **Update Java application:**
   ```cmd
   # Rebuild JAR file
   mvn clean package
   # Replace on server
   ```

3. **Update Ollama model:**
   ```cmd
   # Download new model locally
   ollama pull new-model:latest
   ollama save new-model:latest > new-model.tar
   # Copy to server and load
   ```

## 📞 Support

For issues or questions:

1. **Check logs** first (locations above)
2. **Verify services** are running
3. **Test connectivity** between components
4. **Review configuration** files

## ✅ Deployment Checklist

### Pre-deployment:
- [ ] Local machine has internet access
- [ ] All prerequisites installed locally
- [ ] Deployment package created successfully

### Server setup:
- [ ] PostgreSQL installed and running
- [ ] Database created and populated
- [ ] Java 8+ installed
- [ ] Python 3.8+ installed
- [ ] Required ports available

### Installation:
- [ ] Package copied to server
- [ ] `install_server.bat` completed successfully
- [ ] Database configuration completed
- [ ] Services started without errors

### Verification:
- [ ] Health checks pass
- [ ] Test query successful
- [ ] Chart generation working
- [ ] Angular integration tested

### Production:
- [ ] Windows services configured
- [ ] Monitoring setup
- [ ] Backups configured
- [ ] Security settings applied

---

**Congratulations!** Your Enterprise Chatbot is now deployed and ready for use on your offline Windows server.
