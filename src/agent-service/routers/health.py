"""
Health check router
"""

import logging
from fastapi import APIRouter
from models.health import HealthResponse

logger = logging.getLogger(__name__)

router = APIRouter(tags=["Health"])


@router.get("/healthz", response_model=HealthResponse)
async def health_check():
    """
    Health check endpoint
    
    Returns:
        HealthResponse: Service health status
    """
    logger.info("Health check requested")
    return HealthResponse(
        status="healthy",
        service="AgentService"
    )

