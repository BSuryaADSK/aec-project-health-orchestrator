"""
AEC Project Health Orchestrator - Agent Service
FastAPI service for LLM-driven agent workflows and self-healing actions
"""

import logging
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from contextlib import asynccontextmanager

# Import routers
from routers import health, recommendations, auto_heal

# Configure logging
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(name)s - %(levelname)s - %(message)s'
)
logger = logging.getLogger(__name__)


# Lifespan context manager for startup/shutdown events
@asynccontextmanager
async def lifespan(app: FastAPI):
    """Handle startup and shutdown events"""
    # Startup
    logger.info("Agent Service starting up...")
    logger.info("Service initialized successfully")
    # TODO: Initialize LLM connection
    # TODO: Load agent configurations
    # TODO: Connect to message queue
    # TODO: Connect to database
    
    yield
    
    # Shutdown
    logger.info("Agent Service shutting down...")
    # TODO: Close LLM connections
    # TODO: Close database connections
    # TODO: Close message queue connections


# Initialize FastAPI app
app = FastAPI(
    title="AEC Agent Service",
    description="LLM-driven agent service for project health recommendations and self-healing",
    version="0.1.0",
    docs_url="/swagger",
    redoc_url="/redoc",
    lifespan=lifespan
)

# CORS configuration (adjust for production)
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # Configure appropriately for production
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


@app.get("/", tags=["Root"])
async def root():
    """
    Root endpoint - provides service information
    """
    return {
        "service": "AEC Agent Service",
        "version": "0.1.0",
        "status": "operational",
        "docs": "/swagger",
        "health": "/healthz"
    }


# Register routers
app.include_router(health.router)
app.include_router(recommendations.router)
app.include_router(auto_heal.router)


# Main entry point
if __name__ == "__main__":
    import uvicorn
    
    uvicorn.run(
        "main:app",
        host="0.0.0.0",
        port=8000,
        reload=True,
        log_level="info"
    )
