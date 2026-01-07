# Service Architecture

## System Overview

The AEC Project Health & Self-Healing Platform is built as a microservices architecture with the following components:

```
┌─────────────────────────────────────────────────────────────────────┐
│                           External Clients                          │
│                    (Browser, CLI, External Systems)                 │
└───────────────────────────────┬─────────────────────────────────────┘
                                │
                                │ HTTPS
                                ↓
┌───────────────────────────────────────────────────────────────────────┐
│                        API Gateway (Port 7001)                        │
│                    Authentication, Routing, Aggregation               │
└───────┬───────────────────────┬───────────────────┬───────────────────┘
        │                       │                   │
        │                       │                   │
        ↓                       ↓                   ↓
┌───────────────┐      ┌─────────────────┐    ┌──────────────────┐
│ Health Service│      │ Diagnostics Svc │    │  Issues Service  │
│  (Port 7002)  │      │   (Port 7003)   │    │   (Port 7005)    │
│               │      │                 │    │                  │
│ - Polls APS   │      │ - Rule engine   │    │ - APS Issues API │
│ - Computes    │      │ - Anomaly det.  │    │ - Retry/cache    │
│   metrics     │      │ - Event-driven  │    │ - Pagination     │
└───────┬───────┘      └────────┬────────┘    └────────┬─────────┘
        │                       │                       │
        │                       │                       │
        └───────────────────────┼───────────────────────┘
                                │
                                ↓
                    ┌───────────────────────┐
                    │   Message Queue       │
                    │   (RabbitMQ)          │
                    └───────────┬───────────┘
                                │
                                ↓
                    ┌───────────────────────┐
                    │  Webhooks Service     │
                    │    (Port 7004)        │
                    │                       │
                    │ - APS webhooks        │
                    │ - Event publishing    │
                    └───────────────────────┘
                                │
                                ↓
                    ┌───────────────────────┐
                    │  Agent Service        │
                    │   (Python/FastAPI)    │
                    │                       │
                    │ - LLM orchestration   │
                    │ - Self-healing        │
                    │ - Tool execution      │
                    └───────────────────────┘
                                │
                ┌───────────────┴───────────────┐
                ↓                               ↓
        ┌───────────────┐            ┌──────────────────┐
        │   PostgreSQL  │            │   Redis Cache    │
        │               │            │                  │
        │ - Metrics     │            │ - Sessions       │
        │ - Events      │            │ - Tokens         │
        │ - History     │            │ - Hot data       │
        └───────────────┘            └──────────────────┘
```

## Service Responsibilities

### 1. API Gateway (Port 7001)

**Technology**: .NET 8 / ASP.NET Core

**Responsibilities**:
- Single entry point for all external clients
- APS OAuth token management
- Request routing to backend services
- Response aggregation
- Rate limiting and throttling
- CORS configuration

**Endpoints**:
- `GET /healthz` - Service health check
- `GET /api/projects` - List projects (future)
- `GET /api/projects/{id}/health` - Get project health (future)

**Dependencies**:
- Health Service
- Diagnostics Service
- Issues Service
- Redis (for token caching)

---

### 2. Health Service (Port 7002)

**Technology**: .NET 8 / ASP.NET Core

**Responsibilities**:
- Poll APS APIs for project data
- Compute health metrics
- Generate health snapshots
- Publish health events to message queue

**Endpoints**:
- `GET /healthz` - Service health check
- `GET /api/health/projects/{id}` - Get project health (future)
- `POST /api/health/compute` - Trigger health computation (future)

**APS APIs Used**:
- Data Management API
- Model Derivative API
- BIM360/ACC API

**Dependencies**:
- PostgreSQL (store metrics)
- Redis (cache project data)
- RabbitMQ (publish events)

---

### 3. Diagnostics Service (Port 7003)

**Technology**: .NET 8 / ASP.NET Core

**Responsibilities**:
- Consume health events from queue
- Apply diagnostic rules
- Detect anomalies and patterns
- Generate diagnostic reports
- Publish diagnostic events

**Endpoints**:
- `GET /healthz` - Service health check
- `GET /api/diagnostics/rules` - List rules (future)
- `POST /api/diagnostics/evaluate` - Evaluate rules (future)

**Rule Types** (future):
- Stale documentation detection
- Clash overload detection
- Issue backlog analysis
- Model quality checks

**Dependencies**:
- RabbitMQ (consume/publish events)
- PostgreSQL (store diagnostics)
- Redis (cache rules)

---

### 4. Webhooks Service (Port 7004)

**Technology**: .NET 8 / ASP.NET Core

**Responsibilities**:
- Receive APS webhook callbacks
- Validate webhook signatures
- Normalize event formats
- Publish to message queue
- Manage webhook subscriptions

**Endpoints**:
- `GET /healthz` - Service health check
- `POST /api/webhooks/aps` - APS webhook receiver (future)
- `GET /api/webhooks/subscriptions` - List subscriptions (future)

**Webhook Types**:
- Model translation completed
- File uploaded/modified
- Issue created/updated
- Clash test completed

**Dependencies**:
- RabbitMQ (publish events)
- PostgreSQL (event log)

---

### 5. Issues Service (Port 7005)

**Technology**: .NET 8 / ASP.NET Core

**Responsibilities**:
- Encapsulate APS Issues API
- Handle authentication/authorization
- Implement retry logic
- Manage pagination
- Cache responses

**Endpoints**:
- `GET /healthz` - Service health check
- `GET /api/issues` - List issues (future)
- `GET /api/issues/{id}` - Get issue details (future)
- `POST /api/issues` - Create issue (future)
- `PATCH /api/issues/{id}` - Update issue (future)

**Features**:
- Automatic token refresh
- Exponential backoff retry
- Response caching
- Pagination handling

**Dependencies**:
- APS Issues API
- Redis (cache)
- PostgreSQL (audit log)

---

### 6. Agent Service (TBD)

**Technology**: Python 3.11+ / FastAPI

**Responsibilities**:
- Orchestrate LLM-based agents
- Generate remediation recommendations
- Execute self-healing actions
- Tool calling and execution
- Context management

**Endpoints**:
- `GET /healthz` - Service health check
- `POST /api/agents/analyze` - Analyze diagnostics (future)
- `POST /api/agents/remediate` - Execute remediation (future)

**LLM Integration**:
- Local models (Ollama)
- Langchain/LlamaIndex orchestration
- Tool-based execution
- Memory/context management

**Dependencies**:
- RabbitMQ (consume diagnostic events)
- PostgreSQL (conversation history)
- Redis (context cache)
- Ollama (LLM inference)

---

### 7. UI Service (TBD)

**Technology**: React / Next.js / TypeScript

**Responsibilities**:
- Web-based dashboard
- Project health visualization
- Diagnostics viewer
- Agent interaction interface
- Real-time updates (SignalR/WebSockets)

**Features**:
- Project health dashboard
- Diagnostic timeline
- Issue management
- Agent chat interface
- Real-time notifications

**Dependencies**:
- API Gateway (all backend access)
- SignalR/WebSockets (real-time updates)

---

## Communication Patterns

### Synchronous (HTTP/REST)

- **Client → Gateway**: External API calls
- **Gateway → Services**: Service-to-service calls
- **Services → APS**: APS API calls

### Asynchronous (Message Queue)

- **Health Service → Queue**: Health computed events
- **Queue → Diagnostics Service**: Health events for analysis
- **Diagnostics Service → Queue**: Diagnostic events
- **Queue → Agent Service**: Diagnostic events for remediation
- **Webhooks Service → Queue**: APS webhook events

### Event Types

```csharp
// Health computed event
{
  "eventType": "health.computed",
  "projectId": "...",
  "timestamp": "...",
  "metrics": { ... }
}

// Diagnostic event
{
  "eventType": "diagnostic.anomaly",
  "projectId": "...",
  "ruleId": "...",
  "severity": "high",
  "details": { ... }
}

// Webhook event
{
  "eventType": "webhook.model.translated",
  "projectId": "...",
  "modelUrn": "...",
  "status": "success"
}
```

---

## Data Flow Example

### Scenario: Model Upload Triggers Health Check

1. **User uploads model** → APS
2. **APS webhook** → Webhooks Service (7004)
3. Webhooks Service → **Publishes event** → RabbitMQ
4. Health Service **consumes event** from RabbitMQ
5. Health Service → **Polls APS APIs** → Gets latest data
6. Health Service → **Computes metrics** → Stores in PostgreSQL
7. Health Service → **Publishes health event** → RabbitMQ
8. Diagnostics Service **consumes health event**
9. Diagnostics Service → **Evaluates rules** → Detects anomaly
10. Diagnostics Service → **Publishes diagnostic event** → RabbitMQ
11. Agent Service **consumes diagnostic event**
12. Agent Service → **LLM analysis** → Generates recommendation
13. Agent Service → **Optional: Execute remediation** → Via tools
14. Agent Service → **Stores results** → PostgreSQL
15. UI → **Polls Gateway** → Displays results to user

---

## Technology Stack Summary

### Backend Services
- **Language**: C# (.NET 8)
- **Framework**: ASP.NET Core Minimal APIs
- **OpenAPI**: Swashbuckle (Swagger)
- **Testing**: xUnit, Moq (future)

### Agent Service
- **Language**: Python 3.11+
- **Framework**: FastAPI
- **LLM**: Ollama (local inference)
- **Orchestration**: Langchain/LlamaIndex

### Infrastructure
- **Database**: PostgreSQL 15+
- **Cache**: Redis 7+
- **Message Queue**: RabbitMQ 3.12+
- **Orchestration**: Docker Compose
- **Observability**: Seq, OpenTelemetry (optional)

### Frontend
- **Framework**: React + Next.js
- **Language**: TypeScript
- **UI Library**: TBD (Material-UI, Ant Design, or Tailwind)
- **State Management**: TBD (Redux, Zustand)

---

## Deployment

### Local Development (Current)

```bash
# Start infrastructure
docker-compose up -d postgres redis rabbitmq

# Start services
cd src/gateway/Gateway && dotnet run &
cd src/health-service/HealthService && dotnet run &
cd src/diagnostics-service/DiagnosticsService && dotnet run &
cd src/webhooks-service/WebhooksService && dotnet run &
cd src/issues-service/IssuesService && dotnet run &

# Start agent service (when ready)
cd src/agent-service && uvicorn main:app --reload &

# Start UI (when ready)
cd src/ui && npm run dev
```

### Future: Containerized

```bash
docker-compose up
```

### Future: Cloud (Azure Example)

- **API Gateway** → Azure API Management
- **Services** → Azure Container Apps
- **Message Queue** → Azure Service Bus
- **Database** → Azure Database for PostgreSQL
- **Cache** → Azure Cache for Redis
- **LLM** → Azure OpenAI (optional)

---

## Security Considerations

### Authentication & Authorization

- **APS OAuth 2.0**: 3-legged for user context
- **Service-to-Service**: API keys or mutual TLS
- **Token Storage**: Redis (encrypted)
- **Secrets Management**: Environment variables (local), Azure Key Vault (cloud)

### Network Security

- **HTTPS**: Required for all external traffic
- **Service Mesh**: Optional (future)
- **Rate Limiting**: At gateway level
- **CORS**: Configured per environment

### Data Security

- **Encryption at Rest**: PostgreSQL encryption
- **Encryption in Transit**: TLS 1.3
- **Sensitive Data**: Never logged (see security rules)
- **Input Validation**: All endpoints validate input

---

## Observability

### Health Checks

All services expose `/healthz` endpoint:
- **200 OK**: Service healthy
- **503 Service Unavailable**: Service unhealthy

### Logging

- **Structured Logging**: JSON format
- **Log Levels**: Debug, Info, Warning, Error, Critical
- **Log Sink**: Console, Seq (optional)

### Metrics (Future)

- Request count/latency
- Error rates
- Queue depth
- LLM token usage

### Tracing (Future)

- OpenTelemetry
- Distributed tracing across services
- Correlation IDs

---

## Next Steps

1. ✅ Service skeletons created
2. 🔄 Docker Compose setup
3. 🔄 Message queue integration
4. 🔄 PostgreSQL schema
5. 🔄 APS integration
6. 🔄 Agent service implementation
7. 🔄 UI development

