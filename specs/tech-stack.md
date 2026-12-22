# Tech stack

Don't add, swap or remove tools without changing this file first, with the user's agreement.

| Layer | Choice |
|---|---|
| Backend | Python 3.13, FastAPI, SQLAlchemy 2, Pydantic 2, `pydantic-settings`, psycopg 3 |
| Database | PostgreSQL 17, schema owned by Alembic |
| Frontend | React 19 with Vite, JavaScript, Tailwind CSS 4 |
| Tests | pytest with `TestClient`; Vitest and React Testing Library |
| Automation | n8n 2.49.9: in Docker on the Mac, and on Render from Phase 23 |
| AI access | MCP Python SDK (`mcp`), a local stdio server, from Phase 27 |
| Deployment | Render free plan, managed by Terraform |
| CI | GitHub Actions |

## Structure

```
backend/app/{main,config,database}.py
backend/app/{models,schemas,routers,services}/
backend/alembic/   backend/tests/   backend/requirements.txt
frontend/src/{components,pages}/   frontend/src/services/api.js
n8n/   infra/   specs/   .github/workflows/
```

- Routers stay thin and rules live in `services/`.
- `backend/app/mcp_server.py` (Phase 27) is as thin as a router: it calls `services/` and only reads. It runs on the Mac with `python -m app.mcp_server`, uses `DATABASE_URL`, and isn't deployed.
- `services/api.js` is the only frontend file that calls `fetch`. It reads `VITE_API_URL` (default `http://localhost:8000`, without `/api`).
- The backend reads `../.env` if it exists, ignores variables it doesn't know, and lets real environment variables win.
- `DATABASE_URL` may start with `postgres://` or `postgresql://` (Render does this). Config rewrites both to `postgresql+psycopg://`.
- Backend tests use a separate database, `news_test`, on the same Postgres server. They never touch `news`.
- Tests never call n8n, an AI service or a real website.

## Data model

| Table | Columns |
|---|---|
| `sources` | `id`, `name`, `rss_url` (unique), `category` (a tag), `created_at` |
| `articles` | `id`, `source_id` → sources (cascade delete), `title`, `url` (**unique**), `summary` (nullable), `summary_by` (`feed` or `ai`), `tag`, `published_at`, `is_bookmarked` (default false), `created_at` |

Tags are a fixed list: `LLMs`, `Open Source`, `Tools`, `Research`, `Industry`. A new article gets its source's category as its tag. The AI step may change it.

The first migration also inserts these sources:

| Name | RSS URL | Category |
|---|---|---|
| TechCrunch AI | https://techcrunch.com/category/artificial-intelligence/feed/ | Industry |
| Hugging Face | https://huggingface.co/blog/feed.xml | Open Source |
| OpenAI | https://openai.com/news/rss.xml | LLMs |
| Google AI | https://blog.google/innovation-and-ai/technology/ai/rss/ | Tools |
| Google Research | https://research.google/blog/rss/ | Research |

## API

JSON only, under `/api`. Errors look like `{"detail": ...}`. Timestamps are UTC.

| Request | Access | Answer |
|---|---|---|
| `GET /api/health` | open | `200 {"status":"ok"}`, or `503` when the database is down |
| `GET /api/articles?tag=&q=&bookmarked=&limit=&offset=` | open | `200 {"items":[...],"total":n}`, newest first; `limit` 1–50, default 20 |
| `GET /api/digest` | open | `200` list of at most 5 articles |
| `POST /api/articles` | ingest key | `201` when saved, `200` when the URL already exists; the body is the article plus `"created": true` or `false` |
| `PATCH /api/articles/{id}/summary` | ingest key | body `{summary, tag}`; sets `summary_by` to `ai`; `200` |
| `PUT /api/articles/{id}/bookmark` | password | body `{"is_bookmarked": true}`; `200` |
| `GET /api/sources` | open | `200` list |
| `POST /api/sources`, `PUT /api/sources/{id}`, `DELETE /api/sources/{id}` | password | `201`, `200`, `204`; a duplicate `rss_url` gives `409` |

An article in an answer has `id, source_id, source_name, title, url, summary, summary_by, tag, published_at, is_bookmarked`.

`POST /api/articles` takes `{source_id, title, url, summary, published_at}`. `summary` and `published_at` may be null; a missing date becomes now. Saving uses `INSERT ... ON CONFLICT (url) DO NOTHING`, so two runs at once can't create a duplicate.

Rules for both URL fields: `http` or `https` only.

## Access

- Ingest key: header `X-API-Key`, compared with `INGEST_API_KEY`.
- App password: header `X-App-Password`, compared with `APP_PASSWORD`.
- A missing or wrong value gives `401`. Both are compared in constant time.
- The frontend asks for the password at the first change, keeps it in `sessionStorage` and forgets it on `401`. The password is never in the frontend code or build.

This protects a hobby app with public news. It isn't real user authentication.

## Deployment

- Terraform creates Postgres, the API and the static site on Render. It runs by hand on the Mac, with local state.
- A push to `main` deploys only after the GitHub Actions checks pass (`auto_deploy_trigger = "checksPass"`).
- The API's start command runs `alembic upgrade head` first.
- The first `terraform apply` is on 24 December or later. A free database expires 30 days after creation, and it must survive the exam on 20–21 January.
- Other free plan limits: a service sleeps after 15 minutes without traffic, all services share 750 hours a month, and a workspace can have one free database.

## n8n

- `n8n/collect-news.json` has three triggers: every 3 hours, by hand, and the webhook `POST /webhook/collect-news`. The webhook does nothing unless the header `X-Webhook-Secret` equals `COLLECT_WEBHOOK_SECRET`.
- The workflow reads its addresses and keys from environment variables, so the exported file contains no secrets. Anyone who can edit workflows can read those variables, so n8n has one user.
- The digest workflow is exported to `n8n/daily-digest.json`. Its Telegram token is an n8n credential.

### On Render (Phase 23)

- It runs the same image version as a free web service and stores its data in the project's Postgres, in the schema `n8n`, because free services have no disk.
- Terraform sets a fixed `N8N_ENCRYPTION_KEY`. Without it, a restart loses the saved credentials.
- `NODE_OPTIONS=--max-old-space-size=320`. In a local test with 512 MB, n8n crashed at startup without it and used about 370 MB with it.
- A sleeping n8n doesn't run its schedule. A GitHub Actions schedule therefore calls the webhook every 3 hours, after waking n8n and the API. Right after a start, n8n answers `404` for a few seconds until the webhook is registered, so the call must retry on `404`.
- Create the owner account right after the first start. Until then, anyone who opens the address can claim it.
- If the free plan turns out to be too small, n8n runs on the Mac against the live API for the demo, and the README says so.
