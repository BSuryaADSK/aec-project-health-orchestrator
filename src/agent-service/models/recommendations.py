"""
Recommendations models
"""

from pydantic import BaseModel, Field
from typing import Optional, List, Dict, Any
from datetime import datetime, timezone


class DiagnosticInput(BaseModel):
    """Input data for diagnostic analysis"""
    diagnostic_type: str = Field(..., description="Type of diagnostic", json_schema_extra={"example": "clash_overload"})
    severity: str = Field(..., description="Severity level", json_schema_extra={"example": "high"})
    details: Dict[str, Any] = Field(..., description="Diagnostic details")
    context: Optional[Dict[str, Any]] = Field(None, description="Additional context")


class RecommendationRequest(BaseModel):
    """Request model for generating recommendations"""
    diagnostics: List[DiagnosticInput] = Field(..., description="List of diagnostics to analyze")
    project_context: Optional[Dict[str, Any]] = Field(None, description="Project-specific context")
    options: Optional[Dict[str, Any]] = Field(None, description="Analysis options")


class Recommendation(BaseModel):
    """Individual recommendation model"""
    id: str = Field(..., description="Recommendation ID")
    title: str = Field(..., description="Recommendation title")
    description: str = Field(..., description="Detailed description")
    priority: str = Field(..., description="Priority level", json_schema_extra={"example": "high"})
    estimated_effort: Optional[str] = Field(None, description="Estimated effort", json_schema_extra={"example": "2 hours"})
    actions: List[str] = Field(default_factory=list, description="Required actions")
    risks: Optional[List[str]] = Field(None, description="Potential risks")


class RecommendationResponse(BaseModel):
    """Response model for recommendations"""
    project_id: str = Field(..., description="Project ID")
    recommendations: List[Recommendation] = Field(..., description="List of recommendations")
    analysis_summary: str = Field(..., description="Summary of analysis")
    generated_at: datetime = Field(default_factory=lambda: datetime.now(timezone.utc), description="Generation timestamp")

