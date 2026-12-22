# Phase 1: Local services: requirements

- **Branch:** `feature/phase-1-local-services`

## Context
Every later phase needs a local Postgres, and the collection phases need n8n.

## In scope
- `docker-compose.yml` with Postgres 17 and n8n
- `.env.example`, with `claude-opus-5-5` as the default AI model
- The README quick start

## Out of scope
The backend, importing or running the n8n workflow

## Decisions
| Decision | Reason |
|---|---|
| Postgres and n8n in Docker Compose | One command, and nothing to install besides Docker |
| Ports only on `127.0.0.1` | The local passwords are weak |
| A pinned n8n version | An update can't change the workflow in the middle of the project |
| n8n reads addresses and keys from environment variables | The exported workflow then holds no secrets; fine for an n8n with one user |
