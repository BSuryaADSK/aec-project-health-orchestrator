"""
Auto-heal router
"""

import logging
from fastapi import APIRouter, HTTPException, status
from models.auto_heal import AutoHealRequest, AutoHealResponse
from services.auto_heal_service import AutoHealService

logger = logging.getLogger(__name__)

router = APIRouter(
    prefix="/agent/projects",
    tags=["Agent"]
)


@router.post(
    "/{project_id}/auto-heal",
    response_model=AutoHealResponse,
    status_code=status.HTTP_200_OK
)
async def execute_auto_heal(
    project_id: str,
    request: AutoHealRequest
):
    """
    Execute automated self-healing actions for project issues
    
    This endpoint orchestrates LLM-driven agents to automatically address
    project health issues through controlled, tool-based actions.
    
    Args:
        project_id: The project identifier
        request: Auto-heal request with diagnostic IDs and execution mode
        
    Returns:
        AutoHealResponse: Execution results and status
        
    Raises:
        HTTPException: If execution fails or invalid input
    """
    try:
        return await AutoHealService.execute_auto_heal(project_id, request)
    except Exception as e:
        logger.error(f"Error executing auto-heal: {str(e)}", exc_info=True)
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Failed to execute auto-heal: {str(e)}"
        )

