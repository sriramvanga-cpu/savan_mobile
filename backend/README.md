# Savaan Production Backend Engine

A production-grade, highly available, secure AI control center backend built with Python, FastAPI, and Postgres. Uses Clean Architecture principles to power the Savaan mobile application.

---

## Architecture Blueprint

```mermaid
graph TD
    subgraph Client
        App[Savaan Mobile App]
    end

    subgraph API & Routing Layer
        Gateway[FastAPI Gateway / REST & WebSockets]
        Limiter[Slowapi Rate Limiter]
        Auth[OAuth2 / JWT Encrypted Tokens]
    end

    subgraph Clean Application Layers
        DTO[Pydantic Validation Schemas]
        UseCases[Application Use Cases]
        Domain[Domain Entities & Rules]
    end

    subgraph Infrastructure & State Drivers
        DB[(PostgreSQL Database)]
        Cache[(Redis Cache & Session Lock)]
        VectorDB[(Qdrant Vector Database)]
        Broker[RabbitMQ Task Queue]
        Worker[Celery Async Workers]
    end

    App -->|HTTPS / WS| Limiter
    Limiter --> Gateway
    Gateway --> Auth
    Gateway --> DTO
    DTO --> UseCases
    UseCases --> Domain
    
    UseCases -->|SQLAlchemy ORM| DB
    UseCases -->|Cache Registry| Cache
    UseCases -->|Memory Embeddings| VectorDB
    UseCases -->|Enqueue Event Tasks| Broker
    Broker --> Worker
    Worker -->|Async Writing| DB
```

---

## Directory Structure

```
backend/
├── app/
│   ├── agents/          # Multi-Agent Orchestrator & 14 domain agents
│   ├── api/             # API Router endpoints (REST, WebSockets, streaming)
│   ├── application/     # Application DTO validations & schemas
│   ├── future/          # Future interfaces, tenant isolation, and SDK hooks
│   ├── infrastructure/  # DB connections, security, external services, workers
│   │   ├── database/    # Centralized SQLAlchemy ORM schemas (models.py) & session
│   │   ├── security/    # JWT token encryption & RBAC validation rules
│   │   ├── services/    # Vector DB (Qdrant) client integrations
│   │   └── workers/     # RabbitMQ + Celery asynchronous tasks
│   ├── intelligence/    # Companion & ambient intelligence orchestrator
│   ├── memory/          # Memory graph engine & RAG indexing helpers
│   ├── plugins/         # Sandboxed 3rd-party developer integrations
│   ├── security/        # Enterprise compliance (GDPR, key rotation)
│   ├── static/          # Static legal policies (privacy.html, terms.html)
│   └── sync/            # E2EE multi-device sync engine
├── alembic/             # Database migration configuration scripts
├── k8s/                 # Kubernetes deployment manifests
├── tests/               # Pytest integration tests
├── Dockerfile           # Multi-stage production container manifest
├── docker-compose.yml   # Multi-service local environment compose file
├── requirements.txt     # Locked project library requirements
├── .env.example         # System configurations template file
└── README.md            # Architecture specs documentation
```

---

## Security Protocols

1. **Encrypted Tokens**: Access and Refresh tokens are symmetrically encrypted via `cryptography`'s Fernet engine, preventing JWT parameter snooping.
2. **RBAC Validation**: Implements Role-Based Access Control hooks directly on FastAPI routers.
3. **Session Blocklists**: Tracks active sessions inside PostgreSQL; blocked tokens are checked on every request.
4. **Rate Limiting**: Utilizes IP-based rate limiting via `slowapi` to prevent DDoS/Brute-force cycles.

---

## Quickstart Guide

### 1. Launching via Docker Compose

Run the entire multi-service suite (FastAPI, Postgres, Redis, RabbitMQ, Celery, and Qdrant) with a single command:

```bash
docker-compose up --build -d
```

Verify that all services are running and healthy:

```bash
docker-compose ps
```

### 2. API Documentation

Once running, interactive API docs are available locally:
*   **Swagger UI**: `http://localhost:8000/api/v1/docs`
*   **ReDoc**: `http://localhost:8000/api/v1/redoc`

---

## Running Test Suite

Initialize virtual environment and run Pytest checks locally:

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
pytest -v
```

---

## 6. AI Agent Platform Orchestration

Savaan incorporates a highly decoupled event-driven multi-agent platform where the core backend routes intelligence operations through an Orchestrator rather than calling model boundaries directly.

### Agent Messaging and Routing Flow

```mermaid
sequenceDiagram
    participant App as Mobile App Client
    participant GW as Gateway API Router
    participant Orchestrator as Agent Orchestrator
    participant Router as Agent Router
    participant Cache as Result Cache
    participant Executor as Execution Engine
    participant Agents as 14 Specialized Agents

    App->>GW: POST /api/v1/agents/dispatch (prompt)
    GW->>Orchestrator: dispatch_event(AgentEvent)
    Orchestrator->>Cache: get(event)
    alt Cache Hit
        Cache-->>Orchestrator: return cached AgentResult
    else Cache Miss
        Orchestrator->>Router: route(event)
        Router-->>Orchestrator: return Target Agent (e.g., CodingAgent)
        Orchestrator->>Executor: execute_with_retry(agent, event)
        Executor->>Agents: execute(event)
        Note right of Agents: Run simulated domain actions & compile logs
        Agents-->>Executor: return AgentResult
        Executor-->>Orchestrator: return AgentResult
        Orchestrator->>Cache: set(event, result)
    end
    Orchestrator-->>GW: return AgentResult
    GW-->>App: return DispatchResponse (Reasoning logs & Output)
```

---

## 7. Device Ecosystem & E2EE Sync Engine

Savaan manages synchronization state profiles across a comprehensive set of device form factors:
*   **Mobile & Wearables**: Android, iPhone, iPad, Watch, Future Smart Glasses
*   **Desktops**: Mac, Windows, Linux

### Synchronized Ecosystem Contexts
All telemetry flows are end-to-end encrypted with client-side derived base64 keys, propagating updates across:
1.  **ClipboardSync**: Real-time cross-device copy-paste.
2.  **FileSync**: Incremental modifications tracking.
3.  **ConversationSync**: Conversational log histories.
4.  **MemorySync**: Context cards vector alignment.
5.  **NotificationSync**: Alerts queue routing.
6.  **ProjectSync**: Task progress syncing.
7.  **SessionSync**: Token updates propagation.

### Conflict Resolution & Offline Sync Flow

```mermaid
graph TD
    Client[Client Device Push] -->|1. Encrypted Push| API[Sync Gateway]
    API -->|2. Check Device Registry| DM[Device Manager]
    API -->|3. Decrypt & Hash Verification| E2EE[E2EE Decryption Helper]
    E2EE -->|4. Timestamp Check| SE[Sync Engine]
    
    SE -->|Client Timestamp > Server| Apply[Accept Client Version]
    SE -->|Client Timestamp < Server| Reject[Trigger Conflict Event]
    
    Apply -->|Broadcast update| Backlog[Offline Sync Queues]
    Backlog -->|Push on heartbeat| OtherDevs[Other Registered Devices]
    
    Reject -->|Encrypt Server State| ClientReturn[Return server data to Client]
```

---

## 8. Enterprise Security & GDPR Compliance

Savaan deploys industry-standard cryptographic algorithms, compliance dashboards, and active network inspection to shield user intelligence logs.

### GDPR Lifecycle Controls
- **Article 20 (Data Portability)**: Users can request a complete data portability package via `GET /api/v1/security/gdpr/export`, returning a JSON bundle containing all profile, project, task, memory, messaging, and automation settings.
- **Article 17 (Right to Be Forgotten)**: Permanent account closures via `DELETE /api/v1/security/gdpr/delete` trigger deep cascading deletes across all dependent tables.

### Threat Detection Scans
- **Brute Force Detection**: Scans login telemetry logs to flag multiple repeated failed password inputs.
- **Session Hijack Defense**: Inspects user agent logs to identify concurrent active tokens mapped to disparate IP locations.

### Key Rotation Pipeline

```mermaid
sequenceDiagram
    participant Admin as Admin Client (RBAC Checked)
    participant API as Security Router
    participant Rotator as Key Rotator
    participant DB as Postgres Database

    Admin->>API: POST /api/v1/security/rotate-keys (old_key, new_key)
    API->>Rotator: rotate_session_tokens(db, old_key, new_key)
    loop For each Active Session
        Rotator->>DB: Fetch session record
        Note right of Rotator: Decrypt tokens with old key
        Note right of Rotator: Re-encrypt tokens with new key
        Rotator->>DB: Write updated encrypted token values
    end
    Rotator-->>API: Return rotated count
    API-->>Admin: Return 200 OK (Key Rotation Complete)
```

---

## 9. Memory Cloud & RAG Engine

Savaan incorporates a highly customizable production Memory Engine combining lexical searches, similarity vector checks, and network graph walks to establish context blocks for RAG prompts.

### Hybrid Search & Re-Ranking Pipeline

```mermaid
graph TD
    Query[User Query: Solitude] -->|Lexical Match| SQL[PostgreSQL Full-Text]
    Query -->|Vector Generation| Vector[384-dim Embedding Generator]
    
    Vector -->|Cosine Similarity| Qdrant[Qdrant Search Index]
    
    SQL -->|Reciprocal Rank Fusion| Score[Scoring & Re-ranking Engine]
    Qdrant -->|Reciprocal Rank Fusion| Score
    
    Score -->|Evaluate Time Decay| Decay[Exponential Recency Decay]
    Decay -->|Evaluate Boosts| Boost[Favorite & Pinned Boosts]
    
    Boost -->|Format Context Output| RAG[RAG Prompt Context Block]
```

### Memory Graph Context Nodes
Memory cards are mapped into a network of relational nodes (using `MemoryGraphEngine`):
- **Types**: Project, People, Location, Task, Conversation
- **Edges**: Links source and target nodes with specific relationship descriptors (`member_of`, `located_at`, `participant_in`) to enable contextual graph traversal walking.
- **RAG compilation**: Gathers matching context rows and builds formatted markdown blocks for downstream LLM prompts.

---

## 10. Plugin Platform & Integration SDK

Savaan exposes a sandboxed Plugin Platform allowing users to install, configure, and execute actions across 10 third-party developer integrations.

### Supported Integration Plugins
1.  **Slack Connect**: Posts updates to messaging channels (`send_message`).
2.  **GitHub Integrator**: Automatically creates issues and triggers actions (`create_issue`).
3.  **Jira Connector**: Tracks tickets and story boards (`create_ticket`).
4.  **Notion Workspace**: Appends pages and documents logs (`append_page`).
5.  **Google Drive Sync**: Manages documents upload and sharing (`upload_file`).
6.  **Google Calendar Sync**: Adds events and appointments (`add_event`).
7.  **Outlook Mail**: Sends messages and lists inboxes (`send_email`).
8.  **Microsoft Teams Connect**: Posts workspace announcements (`post_message`).
9.  **Spotify Player**: Controls playbacks and playlists (`play_track`).
10. **Home Assistant Core**: Controls IoT switches, lights, and thermostats (`toggle_switch`).

### Sandboxed Permissions Lifecycle

```mermaid
sequenceDiagram
    participant User as Client App
    participant Mgr as Plugin Manager
    participant SDK as Sandboxed Plugin Node

    User->>Mgr: POST /api/v1/plugins/install (plugin_id, permissions)
    Note right of Mgr: Load Plugin Class Manifest
    Mgr->>SDK: initialize() lifecycle hook
    Note right of SDK: Set status to ACTIVE
    Mgr-->>User: Return status: Installed

    User->>Mgr: POST /api/v1/plugins/execute (action_name, params)
    Note right of Mgr: Check user permissions grants
    alt Permissions Authorized
        Mgr->>SDK: execute_action(action, params)
        SDK-->>Mgr: Return Action Execution Result
        Mgr-->>User: Return 200 OK (Payload output)
    else Permissions Missing/Unauthorized
        Mgr-->>User: Return 403 Forbidden (Blocked Sandbox Action)
    end
```

---

## 11. Savaan Ambient Companion Orchestrator

Savaan synthesizes user databases, memory graph traversals, and multi-agent execution blocks to act as a proactive, context-aware companion.

### Companion Orchestration Pipeline

```mermaid
graph TD
    User[User Input or Heartbeat Timer] -->|1. Permissions Verification| Guard[Permissions Manager]
    Guard -->|calendar & notifications access| Brief[Good Morning Briefing Generator]
    Guard -->|chat authorization| Chat[Contextual Chat Router]
    
    Brief -->|Compile pending lists| Agg[Tasks & Notification Aggregator]
    
    Chat -->|2. RAG Context Extraction| RAG[Hybrid Search Memory Cloud]
    RAG -->|3. Event Dispatch| Agents[Multi-Agent Orchestration Routing]
    Agents -->|4. Post-execution checks| Auto[Auto-Save memory triggers]
    
    Agg -->|Proactive brief payload| Return[Ambient Client HUD Output]
    Auto -->|Proactive suggestions payload| Return
```

### Proactive Guardrails & Features
- **Good Morning Briefing**: Summarizes pending items and calendar schedules via `GET /api/v1/conversation/brief`.
- **Auto-Save Memory Trigger**: Identifies conversational keywords ("remember", "note") to archive context cards automatically inside Qdrant and relational stores.
- **Agent Integration**: Fuses outputs from all 14 domain-specific agents, enabling follow-up questions and cross-device continuity.

---

## 12. Future Ecosystem & Extension Strategy

Savaan prepares for scale by exposing standardized interfaces for spatial computing, automotive dashboard templates, and enterprise multi-tenancy.

### Platform Connection Architecture

```mermaid
graph TD
    Glasses[Smart Glasses AR HUD] -->|1. Spatial Telemetry| Hub[Future Platforms Gateway]
    CarPlay[Apple CarPlay / Android Auto] -->|2. Grid Actions| Hub
    IoT[IoT Home Assistant Switches] -->|3. Status Streams| Hub
    
    Hub -->|4. Normalize View Specs| IFC[Future Platform Connector Interface]
    IFC -->|5. Apply Tenant Constraints| Tenant[Tenant Isolation Context Manager]
    Tenant -->|6. Trigger Developers Hooks| SDK[Developer SDK & Webhooks Portal]
```

### Modular Interfaces
- **FuturePlatformConnector ([interfaces.py](app/future/interfaces.py))**: Standardizes telemetry streaming and spatial overlays rendering logic for AR glasses, CarPlay, and smart home IoT devices.
- **TenantContext ([multitenancy.py](app/future/multitenancy.py))**: Implements ContextVar-based user routing, isolating database transactions and search tables across tenant organizations (Article 32 security controls).
- **DeveloperSDK ([sdk.py](app/future/sdk.py))**: Allows third-party developer integrations to subscribe to event types (`task.created`) and execute custom callbacks.




