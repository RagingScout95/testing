@echo off
echo Starting Java Spring Boot backend...
echo ===================================

cd java-backend

REM Check if the JAR file exists
if not exist "target\chatbot-integration-1.0.0.jar" (
    echo Building the application...
    if exist "mvnw.cmd" (
        call mvnw.cmd clean package -DskipTests
    ) else (
        mvn clean package -DskipTests
    )
)

echo Starting Spring Boot application on http://localhost:8080
echo Health check available at: http://localhost:8080/api/chatbot/health
echo.

REM Start the Spring Boot application
java -jar target\chatbot-integration-1.0.0.jar

pause
