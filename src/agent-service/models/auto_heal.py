"""
Auto-heal models
"""

from pydantic import BaseModel, Field
from typing import Optional, List, Dict, Any
from datetime import datetime, timezone


class AutoHealRequest(BaseModel):
    """Request model for auto-heal actions"""
    diagnostic_ids: List[str] = Field(..., description="Diagnostic IDs to address")
    mode: str = Field(
        default="safe",
        description="Execution mode: safe, cautious, or aggressive",
        json_schema_extra={"example": "safe"}
    )
    dry_run: bool = Field(default=True, description="If true, simulate without executing")
    approval_required: bool = Field(default=True, description="Require approval before execution")


class HealingAction(BaseModel):
    """Individual healing action model"""
    action_id: str = Field(..., description="Action ID")
    action_type: str = Field(..., description="Type of action", json_schema_extra={"example": "api_call"})
    description: str = Field(..., description="Action description")
    status: str = Field(..., description="Action status", json_schema_extra={"example": "pending"})
    result: Optional[Dict[str, Any]] = Field(None, description="Action result")


class AutoHealResponse(BaseModel):
    """Response model for auto-heal actions"""
    project_id: str = Field(..., description="Project ID")
    workflow_id: str = Field(..., description="Workflow execution ID")
    actions: List[HealingAction] = Field(..., description="List of healing actions")
    status: str = Field(..., description="Overall workflow status", json_schema_extra={"example": "completed"})
    summary: str = Field(..., description="Execution summary")
    executed_at: datetime = Field(default_factory=lambda: datetime.now(timezone.utc), description="Execution timestamp")

