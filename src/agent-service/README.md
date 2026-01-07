# AEC Agent Service

FastAPI-based service for LLM-driven agent workflows, providing AI-powered recommendations and automated self-healing actions for AEC project health monitoring.

## Features

- **Health Check Endpoint**: `/healthz` for service monitoring
- **AI Recommendations**: Generate actionable recommendations from diagnostics
- **Auto-Healing**: Execute automated remediation workflows
- **OpenAPI Documentation**: Interactive API docs at `/swagger`
- **Async Support**: Built on FastAPI with async/await patterns

## Prerequisites

- Python 3.11 or higher
- pip or poetry for package management
- (Optional) Ollama for local LLM inference
- (Optional) PostgreSQL, Redis, RabbitMQ for full functionality

## Installation

### Using pip

```bash
# Create virtual environment
python -m venv venv

# Activate virtual environment
# On Windows:
venv\Scripts\activate
# On Linux/Mac:
source venv/bin/activate

# Install dependencies
pip install -r requirements.txt
```

### Using pip with pyproject.toml

```bash
# Create virtual environment
python -m venv venv
source venv/bin/activate  # or venv\Scripts\activate on Windows

# Install package in editable mode
pip install -e .

# Install with optional dependencies
pip install -e ".[llm,infrastructure,dev]"
```

## Configuration

1. Copy the example environment file:
   ```bash
   cp .env.example .env
   ```

2. Edit `.env` with your configuration:
   ```bash
   # Minimum required settings
   SERVICE_NAME=AgentService
   PORT=8000
   ENVIRONMENT=development
   ```

## Running the Service

### Development Mode (with hot reload)

```bash
# Using uvicorn directly
uvicorn main:app --reload --host 0.0.0.0 --port 8000

# Or using Python
python main.py
```

### Production Mode

```bash
uvicorn main:app --host 0.0.0.0 --port 8000 --workers 4
```

## API Endpoints

### Health Check

```bash
GET /healthz
```

Returns service health status.

**Response:**
```json
{
  "status": "healthy",
  "service": "AgentService",
  "timestamp": "2026-01-06T12:00:00Z"
}
```

### Generate Recommendations

```bash
POST /agent/projects/{projectId}/recommendations
```

Analyze diagnostics and generate AI-powered recommendations.

**Request Body:**
```json
{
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
    "project_name": "Building A",
    "phase": "coordination"
  }
}
```

**Response:**
```json
{
  "project_id": "proj123",
  "recommendations": [
    {
      "id": "rec-001",
      "title": "Resolve High-Priority Clashes",
      "description": "...",
      "priority": "high",
      "estimated_effort": "4 hours",
      "actions": ["..."]
    }
  ],
  "analysis_summary": "...",
  "generated_at": "2026-01-06T12:00:00Z"
}
```

### Execute Auto-Heal

```bash
POST /agent/projects/{projectId}/auto-heal
```

Execute automated self-healing actions.

**Request Body:**
```json
{
  "diagnostic_ids": ["diag-001", "diag-002"],
  "mode": "safe",
  "dry_run": true,
  "approval_required": true
}
```

**Response:**
```json
{
  "project_id": "proj123",
  "workflow_id": "wf-proj123-1704542400",
  "actions": [
    {
      "action_id": "action-001",
      "action_type": "api_call",
      "description": "...",
      "status": "simulated"
    }
  ],
  "status": "dry_run_completed",
  "summary": "...",
  "executed_at": "2026-01-06T12:00:00Z"
}
```

## Interactive API Documentation

Once the service is running, access:

- **Swagger UI**: http://localhost:8000/swagger
- **ReDoc**: http://localhost:8000/redoc

## Testing

```bash
# Install dev dependencies
pip install -e ".[dev]"

# Run tests
pytest

# Run tests with coverage
pytest --cov=. --cov-report=html
```

## Development

### Code Formatting

```bash
# Format code with black
black .

# Check code style
flake8 .

# Type checking
mypy .
```

### Project Structure

```
src/agent-service/
├── main.py              # FastAPI application and endpoints
├── requirements.txt     # Python dependencies
├── pyproject.toml       # Project configuration
├── .env.example         # Example environment variables
├── .gitignore          # Git ignore patterns
└── README.md           # This file
```

## Integration with Other Services

### Message Queue (RabbitMQ)

The agent service consumes diagnostic events from RabbitMQ:

```python
# TODO: Implement message queue consumer
# Consumes from: diagnostics.queue
# Processes diagnostic events and triggers auto-heal workflows
```

### Database (PostgreSQL)

Stores conversation history and workflow results:

```python
# TODO: Implement database models
# Tables: agent_workflows, agent_actions, agent_history
```

### LLM (Ollama)

Uses local LLM for analysis and decision-making:

```python
# TODO: Implement Ollama integration
# Model: llama2 or similar
# Used for: recommendation generation, action planning
```

## Security Notes

⚠️ **Important Security Considerations:**

1. **No hardcoded secrets**: Use environment variables
2. **Input validation**: All inputs are validated using Pydantic models
3. **Safe mode by default**: Auto-heal defaults to safe mode with approval
4. **Dry run support**: Test workflows without making changes
5. **Audit logging**: All actions are logged for review

See the main repository's security rules for more details.

## Port Configuration

- **Default Port**: 8000
- **Health Check**: http://localhost:8000/healthz
- **Swagger UI**: http://localhost:8000/swagger

This service can run alongside the C# services (ports 7001-7005).

## Roadmap

- [ ] Implement Ollama/LLM integration
- [ ] Add RabbitMQ message queue consumer
- [ ] Implement PostgreSQL storage
- [ ] Add Redis caching layer
- [ ] Implement actual recommendation logic
- [ ] Implement tool-based agent execution
- [ ] Add authentication/authorization
- [ ] Add comprehensive tests
- [ ] Add Docker support
- [ ] Add monitoring and metrics

## License

MIT License - See main repository LICENSE file.

## Contributing

This is part of the AEC Project Health Orchestrator monorepo. See the main repository README for contribution guidelines.

