@echo off
echo ============================================
echo Enterprise Chatbot Installation Script
echo ============================================
echo.

REM Check if Python is installed
python --version >nul 2>&1
if %errorlevel% neq 0 (
    echo ERROR: Python is not installed or not in PATH
    echo Please install Python 3.8+ and try again
    pause
    exit /b 1
)

REM Check if Java is installed
java -version >nul 2>&1
if %errorlevel% neq 0 (
    echo ERROR: Java is not installed or not in PATH
    echo Please install Java 8+ and try again
    pause
    exit /b 1
)

REM Check if PostgreSQL is running
echo Checking PostgreSQL connection...
psql --version >nul 2>&1
if %errorlevel% neq 0 (
    echo WARNING: PostgreSQL client not found in PATH
    echo Please ensure PostgreSQL is installed and running
)

echo.
echo Step 1: Installing Ollama...
echo ============================================

REM Download and install Ollama
if not exist "ollama-windows-amd64.exe" (
    echo Downloading Ollama...
    curl -L https://ollama.ai/download/ollama-windows-amd64.exe -o ollama-windows-amd64.exe
)

echo Installing Ollama...
ollama-windows-amd64.exe

echo.
echo Step 2: Setting up Python environment...
echo ============================================

REM Create virtual environment
if not exist "chatbot-backend\venv" (
    echo Creating Python virtual environment...
    cd chatbot-backend
    python -m venv venv
    cd ..
)

REM Activate virtual environment and install dependencies
echo Installing Python dependencies...
cd chatbot-backend
call venv\Scripts\activate.bat
pip install --upgrade pip
pip install -r requirements.txt
cd ..

echo.
echo Step 3: Setting up database...
echo ============================================

REM Create database (you'll need to adjust connection details)
echo Please ensure PostgreSQL is running and create the database manually:
echo.
echo   1. Connect to PostgreSQL as superuser
echo   2. CREATE DATABASE enterprise_db;
echo   3. Run: psql -d enterprise_db -f database\schema.sql
echo   4. Run: psql -d enterprise_db -f database\sample_data.sql
echo.

echo.
echo Step 4: Building Java backend...
echo ============================================

cd java-backend
if exist "mvnw.cmd" (
    call mvnw.cmd clean package
) else (
    mvn clean package
)
cd ..

echo.
echo Step 5: Starting Ollama and downloading model...
echo ============================================

REM Start Ollama service
start "Ollama Service" ollama serve

REM Wait a bit for service to start
timeout /t 5 /nobreak >nul

REM Pull the Phi-3.5 model
echo Downloading Phi-3.5 model (this may take several minutes)...
ollama pull phi3.5:3.8b

echo.
echo ============================================
echo Installation completed!
echo ============================================
echo.
echo Next steps:
echo 1. Configure your database connection in chatbot-backend\env.example and rename to .env
echo 2. Start the Python backend: start_python.bat
echo 3. Start the Java backend: start_java.bat
echo 4. Test the health endpoints
echo.
echo Documentation:
echo - Python API: http://localhost:8001/docs
echo - Java API: http://localhost:8080/api/chatbot/health
echo.
pause
