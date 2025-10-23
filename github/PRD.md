# Product Requirements Document (PRD)

## Title

Local GitHub MCP Server (official) exposed over HTTP/SSE via Docker MCP Gateway

## Owner

* **Directly Responsible Individual (DRI):** <your name>
* **Stakeholders:** Platform Eng, Security, DevX, AI Agent team, SRE

## Summary

We will run the **official GitHub MCP Server** locally (containerized) and expose it as a **remote HTTP/SSE MCP endpoint** through the **Docker MCP Gateway**. This enables any HTTP/SSE‑capable agent runtime (e.g., OpenAI Responses API, Claude, VS Code/Cursor custom hosts) to call GitHub tools over MCP using standard web transports, with org‑grade auth, routing, and observability.

---

## Goals & Non‑Goals

### Goals

1. Provide a **reliable local** MCP integration with GitHub using **official** artifacts.
2. Expose **Streamable HTTP / HTTP+SSE** endpoints so modern agent runtimes (OpenAI Responses API, etc.) can call the server.
3. Support **least‑privilege** GitHub access via **fine‑grained PATs** and repo allowlists.
4. Centralize MCP server lifecycle (start/stop, upgrades), routing, and telemetry via **Docker MCP Gateway**.
5. Deliver a **copy‑paste deploy** (Compose) and **reference config** for common clients.

### Non‑Goals

* Replace GitHub’s hosted remote MCP (`api.githubcopilot.com/mcp/`).
* Build custom GitHub tools—use the official server’s toolsets.
* Provide general GitHub REST/GraphQL proxies (only MCP).

---

## User Stories

* **Agent Dev:** “As an agent developer, I can call a single HTTP/SSE MCP endpoint to list PRs, manage issues, and read repo content across allowlisted repos.”
* **Platform Eng:** “As a platform engineer, I can centrally manage multiple MCP servers and expose them securely with TLS and auth.”
* **Security:** “As a security engineer, I can enforce least‑privilege PATs, repo scopes, IP allowlists, TLS, and auditing for MCP calls.”

---

## Requirements

### Functional

1. The system **MUST** expose a **remote HTTP/SSE** MCP endpoint reachable from local network or localhost.
2. The system **MUST** route requests to the **official GitHub MCP Server** running in a sibling container.
3. The system **MUST** support **fine‑grained PAT** auth (bearer header to the GitHub MCP Server).
4. The system **MUST** allow **toolset scoping** (e.g., repos/issues/pull_requests).
5. The system **SHOULD** support **multiple environments** (dev/stage/prod) via config.
6. The system **SHOULD** provide **observability**: request logs, metrics, basic traces.

### Non‑Functional

* **Reliability:** 99.5% local availability (container restart policy, healthchecks).
* **Security:** PAT stored via secrets manager or `.env` with restricted perms; TLS termination option; SSO policy compatibility.
* **Performance:** P50 < 300ms for local calls (excluding GitHub network latency).
* **Maintainability:** Single Compose file; version‑pinned images; minimal config surface.

---

## Architecture

### High‑Level Diagram (text)

```
[ Client (OpenAI Responses / Agent / IDE) ]
          |  HTTP/SSE (Streamable HTTP)
          v
[ Docker MCP Gateway ]  <— config/routing, TLS, logs
          |  stdio bridge over container boundary
          v
[ GitHub MCP Server (official) ]  ———> GitHub APIs (over Internet)
```

### Components

* **GitHub MCP Server (official):** Implements MCP tools for GitHub (issues, PRs, repos, etc.). Runs as a container, speaks **stdio**.
* **Docker MCP Gateway:** Bridges stdio servers to **HTTP/SSE**, provides multi‑server routing, optional auth/TLS, and observability.

### Data/Control Flow

1. Client sends MCP request to Gateway (`/mcp` endpoint, HTTP/SSE).
2. Gateway forwards to the configured stdio backend (GitHub MCP Server).
3. GitHub MCP Server executes tool, calls GitHub API with PAT, returns MCP result.
4. Gateway streams MCP responses back to client.

---

## Security & Compliance

* **Secrets:** Use `.env`/Docker secrets/K8s secrets; never bake PATs into images.
* **Least Privilege:** Fine‑grained PAT: repo allowlist + minimal permissions (Contents: Read/Write only if required; Issues/PRs as needed).
* **Network:** Optionally bind Gateway to `127.0.0.1` for local‑only; or front with reverse proxy + TLS for LAN.
* **Auditing:** Enable container logs; optionally ship to ELK/Datadog. Log request IDs, not content.
* **SSO/EMU:** If org enforces SSO/Enterprise Managed Users, ensure PATs are org‑authorized; prefer OAuth where available in hosted mode.

---

## Configuration & Deployment

### Files

* `docker-compose.yml`
* `.env` (secrets)
* `gateway-config.json` (Docker MCP Gateway routing)
* `README.md` (ops guide)

### Example: `.env`

```
GITHUB_PAT=ghp_xxxxxx
GITHUB_TOOLSETS=repos,issues,pull_r
```
