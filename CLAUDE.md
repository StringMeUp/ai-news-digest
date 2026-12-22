# CLAUDE.md

Before any work, read `specs/mission.md`, `specs/tech-stack.md` and `specs/roadmap.md`. They are the source of truth. If something there is wrong or impossible, say so and stop. Don't work around it silently.

## Workflow for a phase
1. Take the next phase in `specs/roadmap.md` without a ✅ and branch from an up-to-date `main`: `feature/phase-<N>-<short-name>`.
2. **Ask the user** about anything the constitution leaves open. Then write `specs/YYYY-MM-DD-<short-name>/` with `requirements.md` (context, scope in and out, decisions), `plan.md` (numbered task groups, each ending in a commit) and `validation.md` (checks to pass before merging). Keep them short.
3. **Stop for review.** Write code only after the user approves.
4. Build it group by group from `plan.md`, with a small commit after each group.
5. Run every check in `validation.md` and report failures as they are.
6. Add ✅ to the phase heading in the roadmap, commit, and hand over: what was built, how to try it, and the two or three parts most worth reading.

## Rules
- Never push, open pull requests, or run `terraform apply` or `terraform destroy`. The user does that.
- Commit in the user's name (the git config author) and never add a `Co-Authored-By` line or any other AI attribution. Each commit has a short subject line and a one- or two-sentence description.
- Never read, print or commit `.env`, `*.tfvars` or Terraform state. `.env.example` shows the variable names.
- Only the current phase. No extra features or abstractions.
- `n8n/collect-news.json` is tested against the API contract. Change the backend to fit the contract, not the other way round.
- Prefer the simplest thing that meets the spec.
- Add or update tests for changed behavior. A test must be able to fail for a real bug.
- Update `README.md` when how-to-run changes.

## About the user
Strong in Kotlin and Android, new to Python, React and Terraform. Reviews the code but doesn't write it. The user must be able to explain every part to the professor. Explain with a short Kotlin or Compose comparison where it helps.

## Local environment
- `docker compose up -d --wait`: Postgres on `localhost:5432` (`app` / `app`, database `news`) and n8n on `localhost:5678`
- Backend: in `backend/` with `.venv` active, `alembic upgrade head`, then `uvicorn app.main:app --reload`, port 8000
- Frontend: in `frontend/`, `npm run dev`, port 5173
