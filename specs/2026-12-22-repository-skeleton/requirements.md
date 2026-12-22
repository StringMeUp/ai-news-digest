# Phase 0: Constitution: requirements

- **Branch:** `feature/phase-0-repository-skeleton`

## Context
The repository holds only `.gitignore`, `.env.example` and a short README. Every later phase needs the constitution and the rules for the coding agent.

## In scope
- `specs/mission.md`, `specs/tech-stack.md`, `specs/roadmap.md`, `CLAUDE.md`

## Out of scope
Local services (Phase 1), the n8n workflow (Phase 2), the Terraform config (Phase 3), and all backend, frontend and CI code

## Decisions
| Decision | Reason |
|---|---|
| Small phases, each doing one thing | Each one fits in one review and is easy to explain |
| Deployment in Phase 10, before the features | It is the least familiar part, so its problems should appear early |
| Commits in the user's name, with no AI co-author line | The user's choice |
