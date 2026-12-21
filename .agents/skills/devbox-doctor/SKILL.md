---
name: devbox-doctor
description: Diagnose 42-devbox startup, platform, workspace mounts, agent state, CLI version or missing 42 Tutor skills.
---

Work from the repo root. Narrow the issue to the failing service and command.

- Check `docker info` and `docker compose config --services`. Compare with `COMPOSE_PROFILES= docker compose --env-file /dev/null config --services` for the baseline. Explicitly targeting a profiled service works without enabling its profile globally.
- Inspect the affected service's resolved image, platform and volumes via `docker compose --profile '*' config --format json`. Compare with `docker image inspect`. Check relevant exported overrides before .env. Avoid dumping full configuration or credentials.
- For mount issues, use `docker compose run --rm -T --no-deps --entrypoint /bin/sh SERVICE -c 'pwd; ls -ld /workspace "/workspace/${TUTOR_DIR:-42-tutor}/tutor-skills"'`. This bypasses daemon sync and link creation. Check for 42-*/SKILL.md in the source.
- For missing links, inspect agent-entrypoint.sh and startup logs. Codex links under ~/.agents/skills are container-local. Claude links under /claude-home/.claude/skills can persist. Existing conflicts are preserved. Student policy installation is separate.
- If the CLI fails independently of mounts, reproduce with `scripts/smoke-test.sh SERVICE` when a rebuild is appropriate. For daemon errors compare Codex with --no-daemon.

Explain the evidence and smallest fix. Preserve .env, credentials, existing links and agent state.
