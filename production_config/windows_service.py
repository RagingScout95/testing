"""
Windows Service wrapper for Enterprise Chatbot Python backend
Allows running the chatbot as a Windows service for production deployment
"""

import win32serviceutil
import win32service
import win32event
import servicemanager
import socket
import os
import sys
import subprocess
import time
from pathlib import Path

class EnterpriseChatbotService(win32serviceutil.ServiceFramework):
    _svc_name_ = "EnterpriseChatbot"
    _svc_display_name_ = "Enterprise Chatbot Python Backend"
    _svc_description_ = "Python FastAPI backend for Enterprise LLM Chatbot with Ollama integration"
    
    def __init__(self, args):
        win32serviceutil.ServiceFramework.__init__(self, args)
        self.hWaitStop = win32event.CreateEvent(None, 0, 0, None)
        self.process = None
        
        # Service configuration
        self.service_dir = Path(__file__).parent.parent / "chatbot-backend"
        self.python_exe = self.service_dir / "venv" / "Scripts" / "python.exe"
        self.gunicorn_cmd = [
            str(self.python_exe),
            "-m", "gunicorn",
            "app.main:app",
            "-c", "../production_config/gunicorn.conf.py"
        ]
        
    def SvcStop(self):
        """Stop the service"""
        self.ReportServiceStatus(win32service.SERVICE_STOP_PENDING)
        win32event.SetEvent(self.hWaitStop)
        
        # Terminate the gunicorn process
        if self.process:
            try:
                self.process.terminate()
                self.process.wait(timeout=30)
            except subprocess.TimeoutExpired:
                self.process.kill()
            except Exception as e:
                servicemanager.LogErrorMsg(f"Error stopping process: {e}")
    
    def SvcDoRun(self):
        """Run the service"""
        servicemanager.LogMsg(
            servicemanager.EVENTLOG_INFORMATION_TYPE,
            servicemanager.PYS_SERVICE_STARTED,
            (self._svc_name_, '')
        )
        
        # Change to service directory
        os.chdir(self.service_dir)
        
        # Start the main service loop
        self.main()
    
    def main(self):
        """Main service loop"""
        try:
            # Ensure virtual environment exists
            if not self.python_exe.exists():
                servicemanager.LogErrorMsg(
                    f"Python virtual environment not found at {self.python_exe}"
                )
                return
            
            # Start Ollama service if not running
            self.ensure_ollama_running()
            
            # Start the gunicorn server
            servicemanager.LogInfoMsg("Starting Enterprise Chatbot Python backend...")
            
            self.process = subprocess.Popen(
                self.gunicorn_cmd,
                cwd=self.service_dir,
                stdout=subprocess.PIPE,
                stderr=subprocess.PIPE,
                creationflags=subprocess.CREATE_NEW_PROCESS_GROUP
            )
            
            servicemanager.LogInfoMsg(
                f"Enterprise Chatbot started with PID {self.process.pid}"
            )
            
            # Wait for stop signal or process termination
            while True:
                # Check if stop was requested
                if win32event.WaitForSingleObject(self.hWaitStop, 5000) == win32event.WAIT_OBJECT_0:
                    break
                
                # Check if process is still running
                if self.process.poll() is not None:
                    servicemanager.LogErrorMsg(
                        f"Enterprise Chatbot process terminated unexpectedly with code {self.process.returncode}"
                    )
                    # Try to restart the process
                    time.sleep(5)
                    self.restart_process()
                    
        except Exception as e:
            servicemanager.LogErrorMsg(f"Error in main service loop: {e}")
            
    def ensure_ollama_running(self):
        """Ensure Ollama service is running"""
        try:
            # Try to start Ollama service
            subprocess.run(
                ["net", "start", "ollama"],
                capture_output=True,
                timeout=30
            )
        except subprocess.TimeoutExpired:
            servicemanager.LogWarningMsg("Timeout starting Ollama service")
        except Exception as e:
            servicemanager.LogWarningMsg(f"Could not start Ollama service: {e}")
    
    def restart_process(self):
        """Restart the gunicorn process"""
        try:
            if self.process:
                self.process.terminate()
                self.process.wait(timeout=10)
            
            self.process = subprocess.Popen(
                self.gunicorn_cmd,
                cwd=self.service_dir,
                stdout=subprocess.PIPE,
                stderr=subprocess.PIPE,
                creationflags=subprocess.CREATE_NEW_PROCESS_GROUP
            )
            
            servicemanager.LogInfoMsg(
                f"Enterprise Chatbot restarted with PID {self.process.pid}"
            )
            
        except Exception as e:
            servicemanager.LogErrorMsg(f"Error restarting process: {e}")

def install_service():
    """Install the service"""
    try:
        win32serviceutil.InstallService(
            EnterpriseChatbotService,
            EnterpriseChatbotService._svc_name_,
            EnterpriseChatbotService._svc_display_name_,
            startType=win32service.SERVICE_AUTO_START,
            description=EnterpriseChatbotService._svc_description_
        )
        print(f"Service '{EnterpriseChatbotService._svc_display_name_}' installed successfully")
        print("Use 'net start EnterpriseChatbot' to start the service")
    except Exception as e:
        print(f"Error installing service: {e}")

def remove_service():
    """Remove the service"""
    try:
        win32serviceutil.RemoveService(EnterpriseChatbotService._svc_name_)
        print(f"Service '{EnterpriseChatbotService._svc_display_name_}' removed successfully")
    except Exception as e:
        print(f"Error removing service: {e}")

if __name__ == '__main__':
    if len(sys.argv) == 1:
        servicemanager.Initialize()
        servicemanager.PrepareToHostSingle(EnterpriseChatbotService)
        servicemanager.StartServiceCtrlDispatcher()
    else:
        command = sys.argv[1].lower()
        if command == 'install':
            install_service()
        elif command == 'remove':
            remove_service()
        elif command == 'start':
            win32serviceutil.StartService(EnterpriseChatbotService._svc_name_)
            print("Service started")
        elif command == 'stop':
            win32serviceutil.StopService(EnterpriseChatbotService._svc_name_)
            print("Service stopped")
        elif command == 'restart':
            win32serviceutil.RestartService(EnterpriseChatbotService._svc_name_)
            print("Service restarted")
        else:
            win32serviceutil.HandleCommandLine(EnterpriseChatbotService)
