# Services Overview

## C# Microservices (.NET 8)

All services are ASP.NET Core Web API projects with the following standard configuration:

### Services and Ports

| Service | HTTPS Port | HTTP Port | Description |
|---------|-----------|-----------|-------------|
| **Gateway** | 7001 | 5001 | API Gateway service |
| **HealthService** | 7002 | 5002 | Health monitoring service |
| **DiagnosticsService** | 7003 | 5003 | Diagnostics service |
| **WebhooksService** | 7004 | 5004 | Webhooks handling service |
| **IssuesService** | 7005 | 5005 | Issues management service |

### Standard Features

All services include:

#### 1. Health Check Endpoint
- **Endpoint**: `GET /healthz`
- **Response**: `200 OK` with JSON payload
  ```json
  {
    "status": "healthy",
    "service": "<ServiceName>"
  }
  ```

#### 2. Swagger/OpenAPI
- Enabled in Development environment
- Accessible at: `https://localhost:<port>/swagger`
- UI for testing API endpoints

#### 3. Configuration Files
- `appsettings.json` - Base configuration
- `appsettings.Development.json` - Development-specific settings
- `launchSettings.json` - Launch profiles with configured ports

#### 4. Dependencies
- **Microsoft.AspNetCore.OpenApi** (v8.0.22)
- **Swashbuckle.AspNetCore** (v6.6.2)

### Project Structure

Each service follows this structure:
```
src/<service-name>/<ServiceName>/
├── Program.cs                    # Main entry point with /healthz endpoint
├── <ServiceName>.csproj          # Project file with dependencies
├── appsettings.json              # Base configuration
├── appsettings.Development.json  # Development configuration
├── <ServiceName>.http            # HTTP test file
└── Properties/
    └── launchSettings.json       # Launch profiles with ports
```

### Running Services

#### Individual Service
```bash
cd src/<service-name>/<ServiceName>
dotnet run
```

#### With specific profile
```bash
dotnet run --launch-profile https
```

### Testing Health Endpoints

```bash
# Gateway
curl https://localhost:7001/healthz

# Health Service
curl https://localhost:7002/healthz

# Diagnostics Service
curl https://localhost:7003/healthz

# Webhooks Service
curl https://localhost:7004/healthz

# Issues Service
curl https://localhost:7005/healthz
```

## Python Services

### Agent Service (Python/FastAPI)

**Port**: 8000  
**Technology**: Python 3.11+, FastAPI, Uvicorn  
**Purpose**: LLM-driven agent workflows and self-healing automation  
**Architecture**: Modular (models, routers, services layers)

#### Key Features

- **AI-Powered Recommendations**: Analyzes diagnostics and generates actionable recommendations
- **Auto-Healing**: Executes automated remediation workflows with safety controls
- **LLM Integration**: Uses Ollama for local LLM inference
- **Tool-Based Execution**: Controlled action execution via APS APIs
- **Interactive API Docs**: Swagger UI and ReDoc
- **Production-Ready Structure**: Clean separation of concerns with 11 focused modules

#### Endpoints

| Endpoint | Method | Description |
|----------|--------|-------------|
| `/healthz` | GET | Service health check |
| `/agent/projects/{id}/recommendations` | POST | Generate AI recommendations |
| `/agent/projects/{id}/auto-heal` | POST | Execute self-healing actions |

#### Project Structure

```
src/agent-service/
├── main.py (79 lines)         # App initialization & router registration
├── models/                    # Pydantic data models
│   ├── health.py
│   ├── recommendations.py
│   └── auto_heal.py
├── routers/                   # API route handlers
│   ├── health.py
│   ├── recommendations.py
│   └── auto_heal.py
└── services/                  # Business logic
    ├── recommendations_service.py
    └── auto_heal_service.py
```

#### Running the Service

```bash
# Setup (first time only)
cd src/agent-service
.\run.ps1 -Setup

# Run in development mode
.\run.ps1 -Dev

# Run tests
.\run.ps1 -Test
```

#### Access Points

- **Swagger UI**: http://localhost:8000/swagger
- **Health Check**: http://localhost:8000/healthz
- **ReDoc**: http://localhost:8000/redoc

---

## Additional Services

### UI Service
- Located at: `src/ui/`
- To be implemented

## Notes

- All services use .NET 8.0
- Nullable reference types enabled
- Implicit usings enabled
- HTTPS redirection configured
- Development environment uses Swagger UI

