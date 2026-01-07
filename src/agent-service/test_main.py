"""
Tests for Agent Service
"""

import pytest
from fastapi.testclient import TestClient
from main import app

client = TestClient(app)


def test_health_check():
    """Test the health check endpoint"""
    response = client.get("/healthz")
    assert response.status_code == 200
    data = response.json()
    assert data["status"] == "healthy"
    assert data["service"] == "AgentService"
    assert "timestamp" in data


def test_root_endpoint():
    """Test the root endpoint"""
    response = client.get("/")
    assert response.status_code == 200
    data = response.json()
    assert data["service"] == "AEC Agent Service"
    assert data["version"] == "0.1.0"
    assert data["status"] == "operational"


def test_generate_recommendations():
    """Test the recommendations endpoint"""
    request_data = {
        "diagnostics": [
            {
                "diagnostic_type": "clash_overload",
                "severity": "high",
                "details": {
                    "clash_count": 150,
                    "priority_clashes": 15
                }
            }
        ],
        "project_context": {
            "project_name": "Test Project",
            "phase": "coordination"
        }
    }
    
    response = client.post("/agent/projects/test-project-123/recommendations", json=request_data)
    assert response.status_code == 200
    data = response.json()
    assert data["project_id"] == "test-project-123"
    assert "recommendations" in data
    assert len(data["recommendations"]) > 0
    assert "analysis_summary" in data


def test_auto_heal_dry_run():
    """Test the auto-heal endpoint in dry run mode"""
    request_data = {
        "diagnostic_ids": ["diag-001", "diag-002"],
        "mode": "safe",
        "dry_run": True,
        "approval_required": True
    }
    
    response = client.post("/agent/projects/test-project-123/auto-heal", json=request_data)
    assert response.status_code == 200
    data = response.json()
    assert data["project_id"] == "test-project-123"
    assert "workflow_id" in data
    assert "actions" in data
    assert data["status"] == "dry_run_completed"
    assert "dry run" in data["summary"].lower()


def test_auto_heal_safe_mode():
    """Test the auto-heal endpoint in safe mode"""
    request_data = {
        "diagnostic_ids": ["diag-001"],
        "mode": "safe",
        "dry_run": False,
        "approval_required": True
    }
    
    response = client.post("/agent/projects/test-project-123/auto-heal", json=request_data)
    assert response.status_code == 200
    data = response.json()
    assert data["project_id"] == "test-project-123"
    assert data["status"] == "completed"


def test_recommendations_invalid_input():
    """Test recommendations endpoint with invalid input"""
    request_data = {
        "diagnostics": []  # Empty list should still work
    }
    
    response = client.post("/agent/projects/test-project-123/recommendations", json=request_data)
    assert response.status_code == 200  # Should handle gracefully


def test_openapi_docs():
    """Test that OpenAPI docs are accessible"""
    response = client.get("/swagger")
    assert response.status_code == 200
    
    response = client.get("/openapi.json")
    assert response.status_code == 200
    data = response.json()
    assert data["info"]["title"] == "AEC Agent Service"

