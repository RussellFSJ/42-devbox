---
name: devbox-upgrade
description: Update version pins or refresh tool releases in 42-devbox Docker images.
---

# Upgrade 42-devbox tools

1. Check the current pin and any override in `.env` or the shell. Read only the relevant version keys.
2. Verify the requested release upstream. For latest Codex, run `npm view @openai/codex@latest version` and pin the exact result. For Claude Code, keep `stable` unless the user requests another channel or version.
3. For shared upgrades, sync the pin across `Dockerfile`, `docker-compose.yml`, `.env.example`, and `README.md` wherever it appears. Edit `.env` only for requested local changes.
4. Follow `AGENTS.md` for checks. Rebuild affected services and verify the installed version. Use a temporary shell override if local settings shadow the pin under test. To refresh Claude Code on the same channel, run `docker compose build --no-cache 42-claude`. Report any checks Docker availability prevented.
