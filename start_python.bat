@echo off
echo Starting Python FastAPI backend...
echo ====================================

cd chatbot-backend

REM Activate virtual environment
call venv\Scripts\activate.bat

REM Set environment variables if .env doesn't exist
if not exist ".env" (
    echo Creating default .env file...
    copy env.example .env
    echo.
    echo Please edit .env file with your database credentials before starting!
    echo Press any key to continue anyway...
    pause >nul
)

REM Start FastAPI server
echo Starting FastAPI server on http://localhost:8001
echo API Documentation available at: http://localhost:8001/docs
echo.
python -m uvicorn app.main:app --host 0.0.0.0 --port 8001 --reload

pause
