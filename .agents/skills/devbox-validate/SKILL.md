---
name: devbox-validate
description: Check 42-devbox defaults, Compose profiles and image behavior before a commit or release, or verify a specific service after a change.
---

From the repo root, run `git diff --check` and `scripts/validate.sh`. For image changes run `scripts/smoke-test.sh` to build and test all three services, or pass service names such as `42-codex 42-claude` for an entrypoint change. Shared dev changes affect every image.

Smoke tests use the effective Compose build settings and disposable containers. Compare the reported versions with the intended pins. If they differ, check only the relevant shell and .env keys. Use a temporary shell override to test a repository pin. Report any skipped checks, failing service and first actionable error.
