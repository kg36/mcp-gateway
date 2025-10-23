# GitHub MCP Gateway (Local Deployment)

This directory packages GitHub's official MCP server behind the Docker MCP Gateway so you can run GitHub's tools locally over HTTP/SSE. Everything you need—compose file, gateway config, helper scripts, and binary—is included here with no dependency on other projects.

## Prerequisites

- Docker Desktop (or compatible Docker Engine) with the daemon running
- Bash-compatible shell
- GitHub personal access token (fine-grained or classic) with the scopes you need (`repo`, `issues`, `pull_requests`, etc.)

## Quick Start

```bash
cd /Users/kumar.gaurav/Documents/mcp-gateway/github
./scripts/start.sh [port] <github_pat>
```

- `port` defaults to `9090` if omitted.
- `github_pat` is required; pass the token directly or pre-set `GITHUB_PAT` in your environment.
- The script ensures the GitHub MCP binary is present, then launches `docker compose up -d`, so the gateway continues running in the background.
- Optionally export `GITHUB_TOOLSETS` (for example `repos,issues,pull_requests`) before running the script to control which tool groups the GitHub MCP server exposes.
- `.env` (if present) provides default values for `HOST_PORT`, `GITHUB_PAT`, and `GITHUB_TOOLSETS`; command-line arguments override the port and PAT.

Once it is up, point your MCP client at:

- URL: `http://localhost:<port>/github`
- Transport: `http`
- Auth Type: `Authorization Token`
- Authorization Token: your PAT (without a `Bearer` prefix)

Stop the gateway when finished:

```bash
./scripts/stop.sh [port]
```

If you launched the stack on a non-default port, pass the same port when stopping; otherwise the default `9090` is assumed.

## Repository Layout

```
.
├── docker-compose.yml        # start/stop definition used by start.sh and stop.sh
├── gateway-config.json       # routes HTTP/SSE to the stdio GitHub MCP server
├── bin/github-mcp-server     # official GitHub MCP server binary
├── scripts/
│   ├── start.sh              # orchestrates first-run setup and background start
│   ├── stop.sh               # stops the running gateway container
│   └── fetch-github-mcp-binary.sh  # pulls/updates the binary from GitHub's image
├── PRD.md                    # product requirements reference (optional)
└── README.md                 # this guide
```

## Script Reference

- `./scripts/start.sh [port] <github_pat>`  
  Ensures the binary exists (downloading it on first run) and starts the MCP gateway detached via Docker Compose. You can also pre-export `GITHUB_PAT`, in which case the second argument is optional.

- `./scripts/stop.sh [port]`  
  Stops the gateway container using Docker Compose. Pass the same port used at startup if you overrode the default; otherwise the script falls back to the value in `.env` or `9090`.

- `./scripts/fetch-github-mcp-binary.sh`  
  Manually refreshes the GitHub MCP server binary. `start.sh` runs it automatically when needed, but you can call it directly to pick up a new release before restarting the stack.

## Health Check

```bash
curl -i -X POST http://localhost:9090/github/ \
  -H "Authorization: Bearer ghp_your_token" \
  -H "Content-Type: application/json" \
  -H "Accept: application/json, text/event-stream" \
  -d '{"jsonrpc":"2.0","id":1,"method":"ping"}'
```

Replace `9090` with your chosen port and `ghp_your_token` with a valid PAT. A healthy gateway returns `HTTP/1.1 200 OK` and `{"result":{}}`.

## Token & Security Tips

- Use fine-grained PATs scoped to just the repos and operations you need.
- Rotate tokens regularly and keep them out of source control.
- If your org enforces SSO/EMU, generate PATs that honor those policies.

## Troubleshooting

- **401 Unauthorized**: PAT missing/expired or lacks required scopes.
- **403 Forbidden**: PAT lacks access to the target repository/organization.
- **404 /mcp/github**: Ensure you hit `http://localhost:<port>/github/` (note the trailing slash) and the gateway is running.
- **Connection refused**: Docker not running or container unhealthy (`docker compose ps`).

## Attribution

The GitHub MCP server binary is provided by GitHub under its respective license. Ensure you comply with GitHub's terms of use when operating this gateway.
