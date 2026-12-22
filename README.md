# AI News

AI news from RSS feeds, collected by n8n and shown in a React app with a FastAPI backend. Course project for IT 502 AI-Driven Software Engineering, International Burch University, built with spec-driven development. See the [mission](specs/mission.md), [tech stack](specs/tech-stack.md) and [roadmap](specs/roadmap.md).

```bash
cp .env.example .env
docker compose up -d --wait
```

Postgres runs on `localhost:5432` and n8n on [localhost:5678](http://localhost:5678). `docker compose down` stops both.

## Workflow

One branch and one pull request per phase. Each phase starts with a spec in `specs/YYYY-MM-DD-<name>/`, and merges when every check in its `validation.md` passes.
