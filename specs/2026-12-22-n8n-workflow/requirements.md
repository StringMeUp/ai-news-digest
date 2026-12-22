# Phase 2: Prepared n8n workflow: requirements

- **Branch:** `feature/phase-2-n8n-workflow`

## Context
`CLAUDE.md` treats `n8n/collect-news.json` as the API contract: the backend changes to fit it, not the other way round. The backend phases are built against it, so it comes before them.

## In scope
- `n8n/collect-news.json`, as prepared

## Out of scope
Importing and running it (Phase 16), turning on the AI step (Phase 17)

## Decisions
| Decision | Reason |
|---|---|
| Addresses and keys come from `$env` | The file can be committed without secrets |
| Added now, used later | The backend phases need the contract before they start |
