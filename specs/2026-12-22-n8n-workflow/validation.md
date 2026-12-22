# Phase 2: validation

```bash
python3 -m json.tool n8n/collect-news.json > /dev/null && echo valid
grep -o '\$env\.[A-Z_]*' n8n/collect-news.json | sort -u
grep -nE 'sk-ant-' n8n/collect-news.json
```

- [ ] The first command prints `valid`
- [ ] The second lists `BACKEND_URL`, `INGEST_API_KEY` and the other settings from `.env.example`
- [ ] The last command prints nothing (no API key in the file)
