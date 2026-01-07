# AEC Project Health & Self-Healing Platform

## Problem Statement

AEC (Architecture, Engineering, and Construction) projects generate large volumes of design data, coordination artifacts, and operational signals throughout their lifecycle.  
However, teams often lack a unified, automated way to continuously assess **project health**, detect **systemic issues early**, and respond with **actionable remediation steps**.

Current challenges include:
- Fragmented visibility into project state across files, models, issues, and coordination data
- Reactive diagnostics instead of proactive detection
- Manual triage of recurring issues and coordination breakdowns
- Limited automation in translating diagnostics into corrective actions

This project addresses these challenges by providing a **platform-level solution** for project health monitoring, diagnostics, and self-healing workflows built on Autodesk Platform Services (APS).

---

## System Goals

The primary goals of this system are:

- **Continuous Project Health Monitoring**  
  Aggregate and evaluate health signals from APS APIs (data, models, coordination, issues).

- **Diagnostics & Anomaly Detection**  
  Apply rule-based diagnostics to identify unhealthy patterns such as stale documentation, excessive clashes, or issue backlogs.

- **Event-Driven Architecture**  
  Use message queues to decouple ingestion, diagnostics, and remediation workflows.

- **Agentic AI–Assisted Remediation**  
  Leverage local, open-source LLMs to generate recommendations and execute controlled self-healing actions via tool-based agents.

- **Local-First, Cloud-Ready Design**  
  Enable full local development at zero cloud cost while preserving clean migration paths to managed cloud services.

---

## High-Level Architecture

The system is implemented as a set of cooperating microservices:

### Core Services
- **API Gateway** (.NET)  
  Entry point for UI and external clients; handles APS OAuth, request routing, and aggregation.

- **Project Health Service** (.NET)  
  Polls APS APIs and computes project health metrics and snapshots.

- **Diagnostics & Rules Engine** (.NET)  
  Consumes events and evaluates diagnostic rules to detect anomalies.

- **Webhooks Service** (.NET)  
  Receives APS webhook events and publishes normalized messages to the queue.

- **Issues Wrapper Service** (.NET)  
  Encapsulates APS Issues API access with retry, pagination, and token handling.

- **Agentic Orchestrator Service** (Python / FastAPI)  
  Executes LLM-driven agent workflows for recommendations and self-healing actions.

### Supporting Infrastructure (Local)
- PostgreSQL (metrics and events storage)
- Redis (caching and session/token storage)
- RabbitMQ (event-driven messaging)
- Docker Compose (local orchestration)
- Optional local observability stack (Seq / OpenTelemetry)

---

## Local-First / Cloud-Ready Design

This project is intentionally designed to run **entirely locally** using open-source components:

- No paid cloud services are required
- All infrastructure runs via Docker Compose
- Local services map cleanly to managed cloud equivalents (e.g., Redis, Service Bus, SQL, App Services)

This approach enables:
- Zero-cost development and experimentation
- Production-grade architectural patterns
- Straightforward future deployment to Azure or other cloud platforms if desired

---

## Disclaimer

This is a **personal, educational side project**.

- The system uses **only public Autodesk Platform Services (APS) APIs**
- All data is **synthetic or publicly available**
- No Autodesk internal systems, proprietary data, or confidential knowledge are used
- This project is not affiliated with or endorsed by Autodesk

---

## Repository Structure

This is a **monorepo** containing all microservices and infrastructure:

```
/docs                      # Documentation
  /architecture            # System architecture docs
  /adr                     # Architecture Decision Records
/src                       # Source code
  /gateway                 # API Gateway (.NET 8) - Port 7001
  /health-service          # Health monitoring (.NET 8) - Port 7002
  /diagnostics-service     # Diagnostics engine (.NET 8) - Port 7003
  /webhooks-service        # Webhooks handler (.NET 8) - Port 7004
  /issues-service          # Issues API wrapper (.NET 8) - Port 7005
  /agent-service           # Agentic orchestrator (Python/FastAPI) - Port 8000
  /ui                      # Frontend application - TBD
/infra                     # Infrastructure
  /docker                  # Docker configurations
  /local-de                # Local development environment
```

---

## Getting Started

### Quick Start

See the [Quick Start Guide](docs/QUICK-START.md) for instructions on running the services locally.

### Documentation

- 📖 [Services Overview](docs/architecture/services-overview.md) - Detailed service documentation
- 🚀 [Quick Start Guide](docs/QUICK-START.md) - Run services locally
- 🔧 [Troubleshooting Guide](docs/TROUBLESHOOTING.md) - Common issues and solutions
- 📋 [Architecture Decision Records](docs/adr/) - Design decisions and rationale

### Prerequisites

- .NET 8.0 SDK (for C# services)
- Python 3.11+ (for agent service)
- Docker & Docker Compose (optional, for infrastructure)
- Your favorite IDE (VS Code, Visual Studio, Rider, PyCharm)

### Running Services

Each service can be run independently:

```powershell
# C# Services
cd src/gateway/Gateway
dotnet run

# Python Agent Service
cd src/agent-service
.\run.ps1 -Setup  # First time only
.\run.ps1 -Dev

# ... (see Quick Start Guide for more)
```

**C# Services** expose:
- **Swagger UI**: `https://localhost:700X/swagger` (where X = 1-5)
- **Health Check**: `https://localhost:700X/healthz`

**Python Agent Service** exposes:
- **Swagger UI**: `http://localhost:8000/swagger`
- **Health Check**: `http://localhost:8000/healthz`
- **ReDoc**: `http://localhost:8000/redoc`

---

## Status

🚧 **Work in progress**  
The project is being developed incrementally following a structured, multi-phase roadmap focused on backend engineering, system design, and agentic AI workflows.

### Current Phase: Infrastructure Setup

- ✅ Monorepo structure defined
- ✅ C# service skeletons initialized (.NET 8)
- ✅ Python agent service skeleton (FastAPI)
- ✅ Agent service refactored to production structure
- ✅ Standardized ports and health checks
- ✅ Swagger/OpenAPI documentation enabled
- 🔄 Docker Compose setup (in progress)
- 🔄 Local development environment (in progress)
