# Phase 1: validation

```bash
docker compose up -d --wait
docker compose exec postgres psql -U app -d news -tAc "select current_database(), current_user"
curl -s http://localhost:5678/healthz
git check-ignore .env
git ls-files | grep -E '(^|/)\.env$'
```

- [ ] `psql` prints `news|app`
- [ ] n8n answers `{"status":"ok"}`
- [ ] `git check-ignore` prints `.env`, and the last command prints nothing
