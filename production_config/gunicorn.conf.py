# Gunicorn configuration for production deployment
# Optimized for Windows Server with 16GB RAM and 4-core Xeon processor

import multiprocessing
import os

# Server socket
bind = "0.0.0.0:8001"
backlog = 2048

# Worker processes
workers = 4  # Optimal for 4-core processor
worker_class = "uvicorn.workers.UvicornWorker"
worker_connections = 1000
max_requests = 1000
max_requests_jitter = 50

# Timeout settings
timeout = 60  # Increased for LLM processing
keepalive = 2
graceful_timeout = 30

# Memory and process management
preload_app = True
max_worker_memory = 2000000  # 2GB per worker (in KB)
worker_tmp_dir = "/dev/shm" if os.path.exists("/dev/shm") else None

# Security
limit_request_line = 4096
limit_request_fields = 100
limit_request_field_size = 8190

# Logging
accesslog = "logs/access.log"
errorlog = "logs/error.log"
loglevel = "info"
access_log_format = '%(h)s %(l)s %(u)s %(t)s "%(r)s" %(s)s %(b)s "%(f)s" "%(a)s" %(D)s'

# Process naming
proc_name = "enterprise-chatbot"

# Development settings (set to False in production)
reload = False
reload_engine = "auto"

# SSL (uncomment if using HTTPS)
# keyfile = "/path/to/keyfile"
# certfile = "/path/to/certfile"

# Worker process lifecycle
def on_starting(server):
    """Called just before the master process is initialized."""
    server.log.info("Starting Enterprise Chatbot server...")

def when_ready(server):
    """Called just after the server is started."""
    server.log.info("Enterprise Chatbot server is ready. Listening on %s", server.address)

def worker_int(worker):
    """Called just after a worker exited on SIGINT or SIGQUIT."""
    worker.log.info("Worker received INT or QUIT signal")

def on_exit(server):
    """Called just before exiting."""
    server.log.info("Enterprise Chatbot server is shutting down...")

# Custom worker class configuration
def post_fork(server, worker):
    """Called just after a worker has been forked."""
    server.log.info("Worker spawned (pid: %s)", worker.pid)

def worker_abort(worker):
    """Called when a worker received the SIGABRT signal."""
    worker.log.info("Worker received SIGABRT signal")
