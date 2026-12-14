---
name: devbox-upgrade
description: Update version pins, refresh tool releases, or reset .env and rebuild all 42-devbox Docker images on request.
---

# Upgrade 42-devbox tools

1. Check the current pin and any override in `.env` or the shell. Read only the relevant version keys.
2. Verify the requested release upstream. For latest Codex, run `npm view @openai/codex@latest version` and pin the exact result. For Claude Code, keep `stable` unless the user requests another channel or version.
3. For shared upgrades, sync the pin across `Dockerfile`, `docker-compose.yml`, `.env.example`, and `README.md` wherever it appears. Edit `.env` only for requested local changes.
4. Follow `AGENTS.md` for checks. Rebuild affected services and verify the installed version. Use a temporary shell override if local settings shadow the pin under test. To refresh Claude Code on the same channel, run `docker compose build --no-cache 42-claude`. Report any checks Docker availability prevented.

## Full refresh

When the user explicitly requests a full refresh, replace step 4 with the following:

1. From the repository root, run `cp .env.example .env` after any requested pin updates. This replaces all local `.env` overrides.
2. Run `docker compose --profile codex --profile claude build` to rebuild `42-dev`, `42-codex`, and `42-claude`. If an exported version variable shadows a pin in `.env`, unset it in a subshell for the build and smoke tests. If the user also requested a fresh Claude Code release on the same channel, run `docker compose build --no-cache 42-claude`.
3. Run `git diff --check` and confirm that only `42-dev` is enabled by default with `COMPOSE_PROFILES= docker compose config --services`. Smoke-test all three images and verify the installed Codex and Claude Code versions. Report any checks Docker availability prevented.
