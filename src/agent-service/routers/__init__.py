"""
Routers package for Agent Service
Contains all API route handlers
"""

from . import health
from . import recommendations
from . import auto_heal

__all__ = [
    "health",
    "recommendations",
    "auto_heal",
]

