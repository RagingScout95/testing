@echo off
echo ============================================
echo Offline Deployment Package Preparation
echo ============================================
echo This script will download all dependencies for offline deployment
echo.

set DEPLOY_DIR=enterprise-chatbot-deploy
set OLLAMA_DIR=%DEPLOY_DIR%\ollama
set PYTHON_DIR=%DEPLOY_DIR%\python-deps
set MAVEN_DIR=%DEPLOY_DIR%\maven-deps

REM Create deployment directory structure
echo Creating deployment directory structure...
mkdir "%DEPLOY_DIR%" 2>nul
mkdir "%OLLAMA_DIR%" 2>nul
mkdir "%PYTHON_DIR%" 2>nul
mkdir "%MAVEN_DIR%" 2>nul
mkdir "%DEPLOY_DIR%\scripts" 2>nul
mkdir "%DEPLOY_DIR%\config" 2>nul

echo.
echo Step 1: Downloading Ollama for Windows...
echo ==========================================
cd "%OLLAMA_DIR%"
curl -L https://ollama.ai/download/ollama-windows-amd64.exe -o ollama-windows-amd64.exe
if %errorlevel% neq 0 (
    echo ERROR: Failed to download Ollama
    pause
    exit /b 1
)
cd ..\..

echo.
echo Step 2: Installing and pulling Ollama model locally...
echo =====================================================
REM Install Ollama locally first
"%OLLAMA_DIR%\ollama-windows-amd64.exe" /S

REM Wait for installation
timeout /t 10 /nobreak >nul

REM Start Ollama service
start "Ollama Service" ollama serve

REM Wait for service to start
timeout /t 15 /nobreak >nul

REM Pull the model
echo Downloading Phi-3.5 model (this will take several minutes)...
ollama pull phi3.5:3.8b

REM Export the model for offline use
echo Exporting model for offline deployment...
ollama save phi3.5:3.8b > "%OLLAMA_DIR%\phi3.5-3.8b.tar"

echo.
echo Step 3: Downloading Python dependencies...
echo ==========================================
cd chatbot-backend

REM Create virtual environment
python -m venv temp_venv
call temp_venv\Scripts\activate.bat

REM Download all dependencies to local directory
pip download -r requirements.txt -d "..\%PYTHON_DIR%"

REM Create requirements with exact versions
pip freeze > "..\%DEPLOY_DIR%\requirements-frozen.txt"

call temp_venv\Scripts\deactivate.bat
rmdir /s /q temp_venv

cd ..

echo.
echo Step 4: Building Java application...
echo ====================================
cd java-backend

REM Clean and package
if exist "mvnw.cmd" (
    call mvnw.cmd clean package -DskipTests
) else (
    mvn clean package -DskipTests
)

REM Copy the built JAR
copy "target\chatbot-integration-1.0.0.jar" "..\%DEPLOY_DIR%\chatbot-integration-1.0.0.jar"

REM Download Maven dependencies for offline use
if exist "mvnw.cmd" (
    call mvnw.cmd dependency:go-offline
    call mvnw.cmd dependency:copy-dependencies -DoutputDirectory="..\%MAVEN_DIR%"
) else (
    mvn dependency:go-offline
    mvn dependency:copy-dependencies -DoutputDirectory="..\%MAVEN_DIR%"
)

cd ..

echo.
echo Step 5: Creating deployment package...
echo =====================================

REM Copy application files
xcopy "chatbot-backend" "%DEPLOY_DIR%\chatbot-backend\" /E /I /H /Y /exclude:exclude.txt
xcopy "java-backend\src" "%DEPLOY_DIR%\java-backend\src\" /E /I /H /Y
xcopy "database" "%DEPLOY_DIR%\database\" /E /I /H /Y

REM Copy configuration files
copy "java-backend\pom.xml" "%DEPLOY_DIR%\java-backend\"
copy "java-backend\src\main\resources\application.properties" "%DEPLOY_DIR%\config\"
copy "chatbot-backend\env.example" "%DEPLOY_DIR%\config\"

echo.
echo Step 6: Creating deployment scripts...
echo =====================================

REM Create server installation script
(
echo @echo off
echo echo ============================================
echo echo Enterprise Chatbot - Server Installation
echo echo ============================================
echo echo.
echo.
echo echo Step 1: Installing Ollama...
echo echo ============================
echo ollama\ollama-windows-amd64.exe /S
echo.
echo echo Step 2: Starting Ollama and loading model...
echo echo ============================================
echo start "Ollama Service" ollama serve
echo timeout /t 10 /nobreak ^>nul
echo.
echo echo Loading Phi-3.5 model from file...
echo ollama create phi3.5:3.8b -f ollama\phi3.5-3.8b.tar
echo.
echo echo Step 3: Setting up Python environment...
echo echo ========================================
echo cd chatbot-backend
echo python -m venv venv
echo call venv\Scripts\activate.bat
echo pip install --no-index --find-links ..\python-deps -r requirements.txt
echo copy ..\config\env.example .env
echo echo.
echo echo Please edit .env file with your database credentials!
echo echo.
echo cd ..
echo.
echo echo Step 4: Setting up Java application...
echo echo =====================================
echo echo Java application is ready to run
echo echo JAR file: chatbot-integration-1.0.0.jar
echo echo.
echo echo Installation complete!
echo echo.
echo echo Next steps:
echo echo 1. Configure database connection in chatbot-backend\.env
echo echo 2. Run: start_python_server.bat
echo echo 3. Run: start_java_server.bat
echo pause
) > "%DEPLOY_DIR%\scripts\install_server.bat"

REM Create server startup scripts
(
echo @echo off
echo echo Starting Python FastAPI backend on server...
echo cd chatbot-backend
echo call venv\Scripts\activate.bat
echo python -m uvicorn app.main:app --host 0.0.0.0 --port 8001
echo pause
) > "%DEPLOY_DIR%\scripts\start_python_server.bat"

(
echo @echo off
echo echo Starting Java Spring Boot backend on server...
echo java -jar chatbot-integration-1.0.0.jar
echo pause
) > "%DEPLOY_DIR%\scripts\start_java_server.bat"

REM Create server configuration script
(
echo @echo off
echo echo ============================================
echo echo Server Configuration Helper
echo echo ============================================
echo echo.
echo echo This script will help you configure the system for your server
echo echo.
echo set /p DB_HOST="Enter PostgreSQL host [localhost]: "
echo if "%DB_HOST%"=="" set DB_HOST=localhost
echo.
echo set /p DB_PORT="Enter PostgreSQL port [5432]: "
echo if "%DB_PORT%"=="" set DB_PORT=5432
echo.
echo set /p DB_NAME="Enter database name [enterprise_db]: "
echo if "%DB_NAME%"=="" set DB_NAME=enterprise_db
echo.
echo set /p DB_USER="Enter database username: "
echo set /p DB_PASS="Enter database password: "
echo.
echo echo Creating .env file...
echo ^(
echo echo # Database Configuration
echo echo DATABASE_URL=postgresql://%DB_USER%:%DB_PASS%@%DB_HOST%:%DB_PORT%/%DB_NAME%
echo echo.
echo echo # Application Settings
echo echo HOST=0.0.0.0
echo echo PORT=8001
echo echo DEBUG=false
echo echo.
echo echo # Ollama Configuration
echo echo OLLAMA_HOST=http://localhost:11434
echo echo OLLAMA_MODEL=phi3.5:3.8b
echo echo.
echo echo # Security Settings
echo echo ALLOWED_ORIGINS=["http://localhost:4200", "http://your-server-ip:8080"]
echo echo MAX_QUERY_LENGTH=500
echo echo.
echo echo # Chart Settings
echo echo CHART_OUTPUT_DIR=temp_charts
echo echo CHART_MAX_POINTS=1000
echo ^) ^> chatbot-backend\.env
echo.
echo echo Configuration complete!
echo echo .env file created in chatbot-backend directory
echo pause
) > "%DEPLOY_DIR%\scripts\configure_server.bat"

echo.
echo Step 7: Creating documentation...
echo =================================

REM Create server deployment README
(
echo # Enterprise Chatbot - Server Deployment Guide
echo.
echo ## Offline Installation on Windows Server
echo.
echo This package contains everything needed to deploy the enterprise chatbot on your offline Windows server.
echo.
echo ### Package Contents:
echo - `ollama/` - Ollama installation and Phi-3.5 model
echo - `python-deps/` - All Python dependencies for offline installation
echo - `chatbot-backend/` - Python FastAPI application
echo - `java-backend/` - Java source code
echo - `chatbot-integration-1.0.0.jar` - Built Java application
echo - `database/` - Database schema and sample data
echo - `scripts/` - Server installation and startup scripts
echo - `config/` - Configuration templates
echo.
echo ### Prerequisites on Server:
echo - Windows Server with 16GB+ RAM
echo - Python 3.8+ installed
echo - Java 8+ installed
echo - PostgreSQL 12+ installed and running
echo.
echo ### Installation Steps:
echo.
echo 1. **Copy this entire folder to your Windows server**
echo.
echo 2. **Run database setup:**
echo    ```cmd
echo    psql -U postgres
echo    CREATE DATABASE enterprise_db;
echo    \q
echo    psql -U postgres -d enterprise_db -f database\schema.sql
echo    psql -U postgres -d enterprise_db -f database\sample_data.sql
echo    ```
echo.
echo 3. **Run server installation:**
echo    ```cmd
echo    cd scripts
echo    install_server.bat
echo    ```
echo.
echo 4. **Configure database connection:**
echo    ```cmd
echo    configure_server.bat
echo    ```
echo.
echo 5. **Start services:**
echo    ```cmd
echo    REM Terminal 1:
echo    start_python_server.bat
echo    
echo    REM Terminal 2:
echo    start_java_server.bat
echo    ```
echo.
echo ### Verification:
echo - Python API: http://server-ip:8001/docs
echo - Java API: http://server-ip:8080/api/chatbot/health
echo - Ollama: http://server-ip:11434/api/tags
echo.
echo ### Tomcat Deployment:
echo If deploying to Tomcat instead of standalone:
echo 1. Copy `chatbot-integration-1.0.0.jar` to Tomcat webapps
echo 2. Configure environment variables in Tomcat
echo 3. Restart Tomcat service
echo.
echo ### Troubleshooting:
echo - Check Windows Event Viewer for service errors
echo - Verify all ports are open: 8001, 8080, 11434, 5432
echo - Ensure PostgreSQL service is running
echo - Check Python virtual environment activation
echo.
echo For technical support, contact IT team.
) > "%DEPLOY_DIR%\README_SERVER_DEPLOYMENT.md"

REM Create exclude file for xcopy
(
echo __pycache__
echo *.pyc
echo .git
echo venv
echo temp_venv
echo node_modules
echo target
echo .env
) > exclude.txt

echo.
echo ============================================
echo Deployment package created successfully!
echo ============================================
echo.
echo Package location: %DEPLOY_DIR%\
echo Package size: 
dir "%DEPLOY_DIR%" | find "bytes"
echo.
echo Instructions:
echo 1. Copy the entire '%DEPLOY_DIR%' folder to your Windows server
echo 2. Follow the instructions in README_SERVER_DEPLOYMENT.md
echo 3. Run the installation scripts on the server
echo.
echo The package contains:
echo ✓ Ollama installation + Phi-3.5 model
echo ✓ All Python dependencies (offline)
echo ✓ Built Java application
echo ✓ Database schema and sample data  
echo ✓ Installation and startup scripts
echo ✓ Configuration templates
echo.
pause

REM Cleanup
del exclude.txt
