"""
Recommendations router
"""

import logging
from fastapi import APIRouter, HTTPException, status
from models.recommendations import RecommendationRequest, RecommendationResponse
from services.recommendations_service import RecommendationsService

logger = logging.getLogger(__name__)

router = APIRouter(
    prefix="/agent/projects",
    tags=["Agent"]
)


@router.post(
    "/{project_id}/recommendations",
    response_model=RecommendationResponse,
    status_code=status.HTTP_200_OK
)
async def generate_recommendations(
    project_id: str,
    request: RecommendationRequest
):
    """
    Generate AI-powered recommendations for project diagnostics
    
    This endpoint analyzes diagnostic data and generates actionable recommendations
    using LLM-based analysis.
    
    Args:
        project_id: The project identifier
        request: Recommendation request with diagnostics and context
        
    Returns:
        RecommendationResponse: Generated recommendations
        
    Raises:
        HTTPException: If analysis fails or invalid input
    """
    try:
        return await RecommendationsService.generate_recommendations(project_id, request)
    except Exception as e:
        logger.error(f"Error generating recommendations: {str(e)}", exc_info=True)
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Failed to generate recommendations: {str(e)}"
        )

