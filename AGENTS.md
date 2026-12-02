# 42-devbox

- Run Docker Compose from the repo root. `WORKSPACE_DIR` defaults to the parent directory and mounts at `/workspace`.
- Keep `42-dev` as the default service. The opt-in `42-codex` and `42-claude` images extend the shared `dev` stage.
- Keep `.env` and `.devbox-data/` out of Git and the Docker build context. Preserve local overrides and agent state.
- Use [devbox-upgrade](.agents/skills/devbox-upgrade/SKILL.md) for version updates. Keep defaults aligned across the Dockerfile, Compose, `.env.example`, and README.
- Run `git diff --check`, confirm only `42-dev` is enabled by default, and smoke-test affected services. Report checks skipped when Docker is unavailable.
