@echo off
echo ============================================
echo Enterprise Chatbot - Complete Deployment Guide
echo ============================================
echo.
echo This guide will help you deploy the chatbot system to your offline Windows server
echo.

:MENU
echo.
echo Please select deployment option:
echo.
echo 1. Create OFFLINE deployment package (run on local machine with internet)
echo 2. Create TOMCAT deployment package (WAR file for Tomcat)
echo 3. Show deployment instructions for server
echo 4. Exit
echo.
set /p choice="Enter your choice (1-4): "

if "%choice%"=="1" goto OFFLINE_DEPLOYMENT
if "%choice%"=="2" goto TOMCAT_DEPLOYMENT
if "%choice%"=="3" goto SHOW_INSTRUCTIONS
if "%choice%"=="4" goto EXIT
goto MENU

:OFFLINE_DEPLOYMENT
echo.
echo ============================================
echo Creating Offline Deployment Package
echo ============================================
echo.
echo This will download all dependencies and create a complete package
echo for deployment on your offline Windows server.
echo.
echo Requirements:
echo - Internet connection (for downloading dependencies)
echo - Python 3.8+ installed
echo - Java 8+ installed
echo - Maven installed
echo.
set /p confirm="Continue? (y/n): "
if /i not "%confirm%"=="y" goto MENU

call prepare_offline_deployment.bat
echo.
echo Offline deployment package created successfully!
echo.
echo Next steps:
echo 1. Copy the 'enterprise-chatbot-deploy' folder to your Windows server
echo 2. Follow the instructions in README_SERVER_DEPLOYMENT.md
echo.
pause
goto MENU

:TOMCAT_DEPLOYMENT
echo.
echo ============================================
echo Creating Tomcat Deployment Package
echo ============================================
echo.
echo This will create a WAR file for deployment to Apache Tomcat.
echo.
set /p confirm="Continue? (y/n): "
if /i not "%confirm%"=="y" goto MENU

call create_tomcat_deployment.bat
echo.
echo Tomcat deployment package created successfully!
echo.
echo Next steps:
echo 1. Copy the 'tomcat-deployment' folder to your Windows server
echo 2. Follow the instructions in README_TOMCAT.md
echo.
pause
goto MENU

:SHOW_INSTRUCTIONS
echo.
echo ============================================
echo Server Deployment Instructions
echo ============================================
echo.
echo OPTION A: Standalone Deployment (Recommended)
echo ============================================
echo.
echo On your LOCAL MACHINE (with internet):
echo 1. Run: deploy_to_server.bat
echo 2. Choose option 1 (Create offline deployment package)
echo 3. Wait for download and packaging to complete
echo.
echo On your WINDOWS SERVER (offline):
echo 1. Copy 'enterprise-chatbot-deploy' folder to server
echo 2. Ensure PostgreSQL is installed and running
echo 3. Create database: CREATE DATABASE enterprise_db;
echo 4. Run: cd enterprise-chatbot-deploy\scripts
echo 5. Run: install_server.bat
echo 6. Run: configure_server.bat
echo 7. Start services:
echo    - start_python_server.bat
echo    - start_java_server.bat
echo.
echo OPTION B: Tomcat Deployment
echo ============================
echo.
echo On your LOCAL MACHINE:
echo 1. Run: deploy_to_server.bat
echo 2. Choose option 2 (Create Tomcat deployment)
echo.
echo On your WINDOWS SERVER:
echo 1. Copy 'tomcat-deployment' folder to server
echo 2. Ensure Tomcat is installed
echo 3. Run: cd tomcat-deployment\scripts
echo 4. Run: configure_tomcat.bat
echo 5. Run: start_tomcat.bat
echo.
echo Production Configuration:
echo =========================
echo.
echo For Windows Service (Production):
echo 1. Install Python backend as Windows service
echo 2. Configure automatic startup
echo 3. Set up monitoring and logging
echo 4. Configure firewall rules
echo.
echo Required Ports:
echo - 5432: PostgreSQL
echo - 8001: Python FastAPI backend
echo - 8080: Java backend (or Tomcat)
echo - 11434: Ollama LLM service
echo.
echo System Requirements:
echo - Windows Server 2016+ or Windows 10+
echo - 16GB RAM (minimum)
echo - 4+ CPU cores
echo - 50GB free disk space
echo - PostgreSQL 12+
echo - Java 8+
echo - Python 3.8+
echo.
echo Security Notes:
echo - All services run locally (no internet required)
echo - Database access is read-only for chatbot
echo - SQL injection protection enabled
echo - CORS configured for your frontend
echo.
pause
goto MENU

:EXIT
echo.
echo Thank you for using Enterprise Chatbot deployment!
echo.
echo For support, refer to:
echo - README.md (General overview)
echo - README_SERVER_DEPLOYMENT.md (Server deployment)
echo - README_TOMCAT.md (Tomcat deployment)
echo.
exit /b 0
