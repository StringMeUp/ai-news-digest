# Roadmap

One branch and one pull request per phase. Phases are small on purpose: each one does one thing and can be reviewed in one sitting. Finish a phase, with its tests, before the next one. Dates are targets for 2026. The days until 15 January 2027 are the reserve.

## Foundation

### Phase 0: Constitution (Tue 22 Dec) ✅
- `specs/` (mission, tech stack, roadmap) and `CLAUDE.md`

### Phase 1: Local services (Tue 22 Dec) ✅
- Postgres and n8n in Docker Compose, `.env.example` and the README quick start

### Phase 2: Prepared n8n workflow (Tue 22 Dec) ✅
- `n8n/collect-news.json`, the API contract the backend is built against; imported and run in Phase 16

### Phase 3: Prepared Terraform config (Tue 22 Dec) ✅
- `infra/main.tf` for Render, checked with `terraform fmt` and `validate`; applied in Phase 10

### Phase 4: Backend skeleton (Wed 23 Dec)
- FastAPI app with the agreed structure, settings and CORS

### Phase 5: Health check and Alembic (Wed 23 Dec)
- Alembic set up, with no tables yet
- `GET /api/health`, with tests for a working and an unreachable database

### Phase 6: Frontend skeleton (Wed 23 Dec)
- Vite, React and Tailwind; first Vitest test

### Phase 7: API status on the page (Wed 23 Dec)
- `services/api.js`; the page shows whether the API answers, with a test for both cases

### Phase 8: Pull request workflow (Thu 24 Dec)
- `.github/workflows/create-pr.yml`: the first push of a `feature/**` branch opens a pull request into `main`

### Phase 9: CI checks (Thu 24 Dec)
- `.github/workflows/ci.yml` for pull requests and `main`: backend tests against Postgres 17, frontend tests and build, `terraform fmt -check` and `validate`

### Phase 10: First deployment (Thu 24 Dec)
- `terraform apply` with `infra/`; the live page reaches the live API
- A merge to `main` deploys by itself once the checks pass

## Backend features

### Phase 11: Sources list (Fri 25 Dec)
- `sources` table with the five starting feeds; `GET /api/sources`

### Phase 12: Sources changes (Fri 25 Dec)
- Add, edit and delete feeds; `409` for a duplicate feed
- The app password check, with tests for a missing and a wrong password

### Phase 13: Save articles (Sat 26 Dec)
- `articles` table; `POST /api/articles` with the ingest key, no duplicates
- Tests for a new article, a duplicate and a missing date

### Phase 14: Article list (Sat 26 Dec)
- `GET /api/articles` with tag, search, bookmarked and paging; a test for each filter and for paging

### Phase 15: Bookmark, summary and digest (Sun 27 Dec)
- `PUT /api/articles/{id}/bookmark`, `PATCH /api/articles/{id}/summary`, `GET /api/digest`
- Tests for the digest rules

### Phase 16: Collect real news (Sun 27 Dec)
- Import and run `n8n/collect-news.json` locally, then against the live API

### Phase 17: AI summaries (Sun 27 Dec, optional)
- Turn on the AI step in the workflow; the feed's own text stays when it fails

## Frontend features

### Phase 18: Card grid (Mon 28 Dec)
- Article cards, newest first, and loading, empty and error states

### Phase 19: Filters and paging (Mon 28 Dec)
- Tag filter, search and "Load more"

### Phase 20: Bookmarks (Tue 29 Dec)
- Bookmark button, password prompt and "Saved" filter

### Phase 21: Today's top 5 (Tue 29 Dec)
- The digest above the grid

### Phase 22: Sources page (Tue 29 Dec)
- List, add, edit and delete feeds; a clear message for a duplicate feed

## Automation online and finish

### Phase 23: n8n on Render (Wed 30 Dec)
- n8n added to `infra/`, with its data in the `n8n` schema

### Phase 24: Scheduled collection (Wed 30 Dec)
- A GitHub Actions schedule wakes n8n and the API and calls the webhook every 3 hours, retrying on `404`

### Phase 25: Daily Telegram message (Thu 31 Dec)
- `n8n/daily-digest.json`: get the digest, send one message; nothing is sent when the digest is empty
- A second webhook and schedule start it online

### Phase 26: Polish and demo (Thu 31 Dec)
- Phone and desktop check, README quick start with a diagram, demo script, a recorded backup of the demo

## AI access (January 2027)

### Phase 27: MCP server
- A local, read-only MCP server (`backend/app/mcp_server.py`, stdio) with the tools `search_articles` and `get_digest`
- The tools reuse `services/`, with no duplicated logic
- Tests through an in-memory MCP client, and README steps for connecting Claude Code

## If time runs short

Cut in this order: Phase 27, Phase 25, Phase 17, Phase 22 (keep the five starting feeds). Phases 0–16, 18–21, 23 and 24 cover every requirement of the course brief. If Phase 23 fails on the free plan, use the fallback in `tech-stack.md`.
