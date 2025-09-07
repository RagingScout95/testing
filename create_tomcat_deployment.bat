@echo off
echo ============================================
echo Tomcat Deployment Package Creation
echo ============================================
echo Creating WAR file for Tomcat deployment
echo.

set TOMCAT_DEPLOY_DIR=tomcat-deployment
set WEBAPP_NAME=enterprise-chatbot

REM Create Tomcat deployment directory
echo Creating Tomcat deployment structure...
mkdir "%TOMCAT_DEPLOY_DIR%" 2>nul
mkdir "%TOMCAT_DEPLOY_DIR%\webapps" 2>nul
mkdir "%TOMCAT_DEPLOY_DIR%\conf" 2>nul
mkdir "%TOMCAT_DEPLOY_DIR%\scripts" 2>nul

echo.
echo Step 1: Modifying Java project for WAR packaging...
echo ==================================================

cd java-backend

REM Create a backup of the original pom.xml
copy pom.xml pom.xml.backup

REM Modify pom.xml for WAR packaging
(
echo ^<?xml version="1.0" encoding="UTF-8"?^>
echo ^<project xmlns="http://maven.apache.org/POM/4.0.0"
echo          xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
echo          xsi:schemaLocation="http://maven.apache.org/POM/4.0.0 
echo          http://maven.apache.org/xsd/maven-4.0.0.xsd"^>
echo     ^<modelVersion^>4.0.0^</modelVersion^>
echo.
echo     ^<groupId^>com.enterprise^</groupId^>
echo     ^<artifactId^>chatbot-integration^</artifactId^>
echo     ^<version^>1.0.0^</version^>
echo     ^<packaging^>war^</packaging^>
echo.
echo     ^<name^>Enterprise Chatbot Integration^</name^>
echo     ^<description^>Java backend integration for enterprise chatbot with Python LLM^</description^>
echo.
echo     ^<parent^>
echo         ^<groupId^>org.springframework.boot^</groupId^>
echo         ^<artifactId^>spring-boot-starter-parent^</artifactId^>
echo         ^<version^>2.7.18^</version^>
echo         ^<relativePath/^>
echo     ^</parent^>
echo.
echo     ^<properties^>
echo         ^<java.version^>8^</java.version^>
echo         ^<maven.compiler.source^>8^</maven.compiler.source^>
echo         ^<maven.compiler.target^>8^</maven.compiler.target^>
echo         ^<spring-boot.version^>2.7.18^</spring-boot.version^>
echo     ^</properties^>
echo.
echo     ^<dependencies^>
echo         ^<!-- Spring Boot Starters --^>
echo         ^<dependency^>
echo             ^<groupId^>org.springframework.boot^</groupId^>
echo             ^<artifactId^>spring-boot-starter-web^</artifactId^>
echo         ^</dependency^>
echo         
echo         ^<dependency^>
echo             ^<groupId^>org.springframework.boot^</groupId^>
echo             ^<artifactId^>spring-boot-starter-validation^</artifactId^>
echo         ^</dependency^>
echo         
echo         ^<dependency^>
echo             ^<groupId^>org.springframework.boot^</groupId^>
echo             ^<artifactId^>spring-boot-starter-actuator^</artifactId^>
echo         ^</dependency^>
echo.
echo         ^<!-- Tomcat provided --^>
echo         ^<dependency^>
echo             ^<groupId^>org.springframework.boot^</groupId^>
echo             ^<artifactId^>spring-boot-starter-tomcat^</artifactId^>
echo             ^<scope^>provided^</scope^>
echo         ^</dependency^>
echo.
echo         ^<!-- JSON Processing --^>
echo         ^<dependency^>
echo             ^<groupId^>com.fasterxml.jackson.core^</groupId^>
echo             ^<artifactId^>jackson-databind^</artifactId^>
echo         ^</dependency^>
echo.
echo         ^<!-- HTTP Client --^>
echo         ^<dependency^>
echo             ^<groupId^>org.apache.httpcomponents^</groupId^>
echo             ^<artifactId^>httpclient^</artifactId^>
echo         ^</dependency^>
echo.
echo         ^<!-- Logging --^>
echo         ^<dependency^>
echo             ^<groupId^>org.springframework.boot^</groupId^>
echo             ^<artifactId^>spring-boot-starter-logging^</artifactId^>
echo         ^</dependency^>
echo.
echo         ^<!-- Testing --^>
echo         ^<dependency^>
echo             ^<groupId^>org.springframework.boot^</groupId^>
echo             ^<artifactId^>spring-boot-starter-test^</artifactId^>
echo             ^<scope^>test^</scope^>
echo         ^</dependency^>
echo     ^</dependencies^>
echo.
echo     ^<build^>
echo         ^<finalName^>%WEBAPP_NAME%^</finalName^>
echo         ^<plugins^>
echo             ^<plugin^>
echo                 ^<groupId^>org.springframework.boot^</groupId^>
echo                 ^<artifactId^>spring-boot-maven-plugin^</artifactId^>
echo             ^</plugin^>
echo             
echo             ^<plugin^>
echo                 ^<groupId^>org.apache.maven.plugins^</groupId^>
echo                 ^<artifactId^>maven-compiler-plugin^</artifactId^>
echo                 ^<version^>3.8.1^</version^>
echo                 ^<configuration^>
echo                     ^<source^>8^</source^>
echo                     ^<target^>8^</target^>
echo                 ^</configuration^>
echo             ^</plugin^>
echo         ^</plugins^>
echo     ^</build^>
echo ^</project^>
) > pom.xml

echo.
echo Step 2: Creating ServletInitializer for Tomcat...
echo ================================================

REM Create ServletInitializer class
mkdir "src\main\java\com\enterprise\chatbot" 2>nul
(
echo package com.enterprise.chatbot;
echo.
echo import org.springframework.boot.SpringApplication;
echo import org.springframework.boot.autoconfigure.SpringBootApplication;
echo import org.springframework.boot.builder.SpringApplicationBuilder;
echo import org.springframework.boot.web.servlet.support.SpringBootServletInitializer;
echo.
echo @SpringBootApplication
echo public class ChatbotApplication extends SpringBootServletInitializer {
echo.
echo     @Override
echo     protected SpringApplicationBuilder configure^(SpringApplicationBuilder application^) {
echo         return application.sources^(ChatbotApplication.class^);
echo     }
echo.
echo     public static void main^(String[] args^) {
echo         SpringApplication.run^(ChatbotApplication.class, args^);
echo     }
echo }
) > "src\main\java\com\enterprise\chatbot\ChatbotApplication.java"

echo.
echo Step 3: Building WAR file...
echo ============================

REM Clean and build WAR
if exist "mvnw.cmd" (
    call mvnw.cmd clean package -DskipTests
) else (
    mvn clean package -DskipTests
)

if not exist "target\%WEBAPP_NAME%.war" (
    echo ERROR: WAR file was not created
    pause
    exit /b 1
)

echo.
echo Step 4: Creating Tomcat deployment package...
echo =============================================

REM Copy WAR file
copy "target\%WEBAPP_NAME%.war" "..\%TOMCAT_DEPLOY_DIR%\webapps\"

REM Restore original pom.xml
copy pom.xml.backup pom.xml
del pom.xml.backup

cd ..

REM Create Tomcat configuration files
echo Creating Tomcat configuration...

REM Create context.xml for the application
(
echo ^<?xml version="1.0" encoding="UTF-8"?^>
echo ^<Context^>
echo     ^<!-- Environment variables for the application --^>
echo     ^<Environment name="chatbot.python.backend.url" 
echo                  value="http://localhost:8001" 
echo                  type="java.lang.String" 
echo                  override="false"/^>
echo     
echo     ^<Environment name="spring.profiles.active" 
echo                  value="production" 
echo                  type="java.lang.String" 
echo                  override="false"/^>
echo ^</Context^>
) > "%TOMCAT_DEPLOY_DIR%\conf\context.xml"

REM Create server configuration script
(
echo @echo off
echo echo ============================================
echo echo Tomcat Deployment Configuration
echo echo ============================================
echo echo.
echo echo This script will configure Tomcat for the enterprise chatbot
echo echo.
echo set /p TOMCAT_HOME="Enter Tomcat installation directory: "
echo if not exist "%TOMCAT_HOME%\bin\catalina.bat" ^(
echo     echo ERROR: Invalid Tomcat directory
echo     pause
echo     exit /b 1
echo ^)
echo.
echo echo Step 1: Copying WAR file to Tomcat...
echo copy "webapps\%WEBAPP_NAME%.war" "%TOMCAT_HOME%\webapps\"
echo.
echo echo Step 2: Creating application context...
echo copy "conf\context.xml" "%TOMCAT_HOME%\conf\Catalina\localhost\%WEBAPP_NAME%.xml"
echo.
echo echo Step 3: Setting environment variables...
echo echo Please add these to your Tomcat setenv.bat file:
echo echo.
echo echo set JAVA_OPTS=%%JAVA_OPTS%% -Dchatbot.python.backend.url=http://localhost:8001
echo echo set JAVA_OPTS=%%JAVA_OPTS%% -Dspring.profiles.active=production
echo echo set JAVA_OPTS=%%JAVA_OPTS%% -Xmx4g -Xms2g
echo echo.
echo echo Step 4: Configuring CORS...
echo echo Add this to your Tomcat web.xml ^(in WEB-INF/web.xml^):
echo echo.
echo echo ^<filter^>
echo echo     ^<filter-name^>CorsFilter^</filter-name^>
echo echo     ^<filter-class^>org.apache.catalina.filters.CorsFilter^</filter-class^>
echo echo     ^<init-param^>
echo echo         ^<param-name^>cors.allowed.origins^</param-name^>
echo echo         ^<param-value^>http://localhost:4200,http://your-server-ip:4200^</param-value^>
echo echo     ^</init-param^>
echo echo ^</filter^>
echo echo ^<filter-mapping^>
echo echo     ^<filter-name^>CorsFilter^</filter-name^>
echo echo     ^<url-pattern^>/api/*^</url-pattern^>
echo echo ^</filter-mapping^>
echo echo.
echo echo Configuration complete!
echo echo.
echo echo To deploy:
echo echo 1. Stop Tomcat
echo echo 2. Run this configuration script
echo echo 3. Start Tomcat
echo echo 4. Check: http://your-server:8080/%WEBAPP_NAME%/api/chatbot/health
echo echo.
echo pause
) > "%TOMCAT_DEPLOY_DIR%\scripts\configure_tomcat.bat"

REM Create Tomcat startup script
(
echo @echo off
echo echo Starting Enterprise Chatbot in Tomcat...
echo echo.
echo set /p TOMCAT_HOME="Enter Tomcat installation directory: "
echo if not exist "%TOMCAT_HOME%\bin\catalina.bat" ^(
echo     echo ERROR: Invalid Tomcat directory
echo     pause
echo     exit /b 1
echo ^)
echo.
echo echo Starting Tomcat...
echo cd /d "%TOMCAT_HOME%\bin"
echo call startup.bat
echo.
echo echo Tomcat started!
echo echo.
echo echo Application URLs:
echo echo - Health Check: http://localhost:8080/%WEBAPP_NAME%/api/chatbot/health
echo echo - API Docs: Check logs for endpoints
echo echo.
echo echo To stop Tomcat: %TOMCAT_HOME%\bin\shutdown.bat
echo echo.
echo pause
) > "%TOMCAT_DEPLOY_DIR%\scripts\start_tomcat.bat"

REM Create deployment README
(
echo # Tomcat Deployment Package
echo.
echo This package contains the enterprise chatbot configured for Tomcat deployment.
echo.
echo ## Package Contents:
echo - `webapps/%WEBAPP_NAME%.war` - Web application archive
echo - `conf/context.xml` - Application context configuration
echo - `scripts/configure_tomcat.bat` - Tomcat configuration script
echo - `scripts/start_tomcat.bat` - Tomcat startup script
echo.
echo ## Prerequisites:
echo - Apache Tomcat 9.0+ installed
echo - Java 8+ configured
echo - Python backend running on port 8001
echo.
echo ## Deployment Steps:
echo.
echo 1. **Run configuration script:**
echo    ```cmd
echo    cd scripts
echo    configure_tomcat.bat
echo    ```
echo.
echo 2. **Start Tomcat:**
echo    ```cmd
echo    start_tomcat.bat
echo    ```
echo.
echo 3. **Verify deployment:**
echo    - URL: http://your-server:8080/%WEBAPP_NAME%/api/chatbot/health
echo    - Should return: "Chatbot service is healthy"
echo.
echo ## Configuration Notes:
echo.
echo ### Memory Settings:
echo Add to Tomcat setenv.bat:
echo ```
echo set JAVA_OPTS=%%JAVA_OPTS%% -Xmx4g -Xms2g
echo ```
echo.
echo ### Environment Variables:
echo Configure in Tomcat context or setenv.bat:
echo - `chatbot.python.backend.url=http://localhost:8001`
echo - `spring.profiles.active=production`
echo.
echo ### CORS Configuration:
echo Add CORS filter to web.xml for Angular frontend access.
echo.
echo ## Troubleshooting:
echo - Check Tomcat logs: `logs/catalina.out`
echo - Verify Python backend is running on port 8001
echo - Check firewall settings for ports 8080, 8001
echo - Ensure sufficient memory allocation
echo.
echo ## Integration with Angular:
echo Update Angular service to use:
echo ```typescript
echo private apiUrl = 'http://your-server:8080/%WEBAPP_NAME%/api/chatbot';
echo ```
) > "%TOMCAT_DEPLOY_DIR%\README_TOMCAT.md"

echo.
echo ============================================
echo Tomcat deployment package created!
echo ============================================
echo.
echo Package location: %TOMCAT_DEPLOY_DIR%\
echo WAR file: %TOMCAT_DEPLOY_DIR%\webapps\%WEBAPP_NAME%.war
echo.
echo Package includes:
echo ✓ WAR file ready for Tomcat deployment
echo ✓ Tomcat configuration files
echo ✓ Deployment and startup scripts
echo ✓ Complete documentation
echo.
echo Next steps:
echo 1. Copy '%TOMCAT_DEPLOY_DIR%' folder to your Windows server
echo 2. Follow instructions in README_TOMCAT.md
echo 3. Run configure_tomcat.bat on the server
echo 4. Start Tomcat with start_tomcat.bat
echo.
pause
