#!/usr/bin/env bash
set -euo pipefail
cd "${1:-$(dirname "$0")/..}"

sh -n agent-entrypoint.sh
shopt -s nullglob
scripts=(install-norminette.sh scripts/*.sh)
if [[ -f .githooks/pre-commit ]]; then
    scripts+=(.githooks/pre-commit)
fi
for file in "${scripts[@]}"; do
    bash -n "$file"
done
if command -v shellcheck >/dev/null; then
    shellcheck agent-entrypoint.sh "${scripts[@]}"
elif [[ ${CI:-} == true ]]; then
    echo "ShellCheck is required in CI" >&2
    exit 1
else
    echo "ShellCheck unavailable, only checked shell syntax" >&2
fi

export COMPOSE_PROFILES=
compose=(docker compose --env-file /dev/null -f docker-compose.yml)
if [[ $("${compose[@]}" config --services) != 42-dev ]]; then
    echo "Only 42-dev should be enabled by default" >&2
    exit 1
fi
for profile in codex claude; do
    if [[ $("${compose[@]}" --profile "$profile" config --services | sort) != "42-$profile
42-dev" ]]; then
        echo "Expected 42-dev and 42-$profile for profile $profile" >&2
        exit 1
    fi
done

for key in UBUNTU_VERSION GCC_VERSION CLANG_VERSION NORMINETTE_VERSION NODE_MAJOR CODEX_VERSION CLAUDE_VERSION; do
    pin=$(grep "^$key=" .env.example) || { echo "Missing $key in .env.example" >&2; exit 1; }
    if ! grep -Fxq "ARG $pin" Dockerfile ||
        ! grep -Fxq "$pin" README.md ||
        ! grep -Fq "$key: \${${key}:-${pin#*=}}" docker-compose.yml; then
        echo "Check $pin across Dockerfile, README.md and docker-compose.yml" >&2
        exit 1
    fi
done
