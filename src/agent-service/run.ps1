# Run Agent Service (PowerShell)
# This script sets up and runs the FastAPI agent service

param(
    [switch]$Setup,
    [switch]$Test,
    [switch]$Dev
)

$ErrorActionPreference = "Stop"

Write-Host "=== AEC Agent Service ===" -ForegroundColor Cyan
Write-Host ""

# Check Python version
$pythonVersion = python --version 2>&1
if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Python is not installed or not in PATH" -ForegroundColor Red
    Write-Host "Please install Python 3.11 or higher from https://www.python.org/" -ForegroundColor Yellow
    exit 1
}

Write-Host "Python version: $pythonVersion" -ForegroundColor Green
Write-Host ""

# Setup: Create virtual environment and install dependencies
if ($Setup) {
    Write-Host "Setting up virtual environment..." -ForegroundColor Yellow
    
    # Create virtual environment
    if (Test-Path "venv") {
        Write-Host "Virtual environment already exists" -ForegroundColor Yellow
    } else {
        python -m venv venv
        Write-Host "✅ Virtual environment created" -ForegroundColor Green
    }
    
    # Activate virtual environment
    Write-Host "Activating virtual environment..." -ForegroundColor Yellow
    & .\venv\Scripts\Activate.ps1
    
    # Upgrade pip
    Write-Host "Upgrading pip..." -ForegroundColor Yellow
    python -m pip install --upgrade pip
    
    # Install dependencies
    Write-Host "Installing dependencies..." -ForegroundColor Yellow
    pip install -r requirements.txt
    
    Write-Host ""
    Write-Host "✅ Setup complete!" -ForegroundColor Green
    Write-Host ""
    Write-Host "To run the service:" -ForegroundColor Cyan
    Write-Host "  .\run.ps1 -Dev" -ForegroundColor Gray
    Write-Host ""
    exit 0
}

# Test: Run tests
if ($Test) {
    Write-Host "Running tests..." -ForegroundColor Yellow
    
    # Activate virtual environment
    & .\venv\Scripts\Activate.ps1
    
    # Run pytest
    pytest -v
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host ""
        Write-Host "✅ All tests passed!" -ForegroundColor Green
    } else {
        Write-Host ""
        Write-Host "❌ Some tests failed" -ForegroundColor Red
        exit 1
    }
    
    exit 0
}

# Dev: Run in development mode
if ($Dev -or $true) {
    Write-Host "Starting Agent Service in development mode..." -ForegroundColor Yellow
    Write-Host ""
    
    # Check if venv exists
    if (-not (Test-Path "venv")) {
        Write-Host "❌ Virtual environment not found" -ForegroundColor Red
        Write-Host "Run setup first: .\run.ps1 -Setup" -ForegroundColor Yellow
        exit 1
    }
    
    # Activate virtual environment
    & .\venv\Scripts\Activate.ps1
    
    Write-Host "Service will be available at:" -ForegroundColor Cyan
    Write-Host "  • Swagger UI: http://localhost:8000/swagger" -ForegroundColor Gray
    Write-Host "  • Health Check: http://localhost:8000/healthz" -ForegroundColor Gray
    Write-Host "  • ReDoc: http://localhost:8000/redoc" -ForegroundColor Gray
    Write-Host ""
    Write-Host "Press Ctrl+C to stop the service" -ForegroundColor Yellow
    Write-Host ""
    
    # Run uvicorn with reload
    python main.py
}

