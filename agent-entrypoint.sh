#!/bin/sh
set -e

agent="$1"
shift

tutor_checkout="/workspace/${TUTOR_DIR:-42-tutor}"
tutor_skills="$tutor_checkout/tutor-skills"

case "$agent" in
    codex)
        skills="$HOME/.agents/skills"
        ;;
    claude)
        skills="${CLAUDE_CONFIG_DIR:-$HOME/.claude}/skills"
        ;;
    *)
        printf '[42-devbox] Unknown agent: %s\n' "$agent" >&2
        exit 2
        ;;
esac

printf '[42-devbox] Agent: %s\n' "$agent"

sync_codex_daemon() {
    # The daemon control socket may be unavailable at container startup.
    daemon_bin="${CODEX_HOME:-$HOME/.codex}/packages/app-server-daemon/current/bin/codex"
    cli_version=$(codex --version) || return 1
    if [ -x "$daemon_bin" ] && daemon_version=$("$daemon_bin" --version) &&
        [ "$daemon_version" = "$cli_version" ]; then
        return 0
    fi

    printf '[42-devbox] Syncing Codex daemon with %s\n' "$cli_version"
    codex app-server daemon update --from-cli --yes
}

link_skills() {
    found=0
    linked=0
    conflicts=0

    if [ ! -d "$tutor_checkout" ]; then
        printf '[42-devbox] Tutor checkout not found: %s\n' \
            "$tutor_checkout"
        printf '[42-devbox] Continuing without Tutor skills.\n'
        return
    fi

    if [ ! -d "$tutor_skills" ]; then
        printf '[42-devbox] Tutor skills directory not found: %s\n' \
            "$tutor_skills"
        return
    fi

    mkdir -p "$skills"

    for skill in "$tutor_skills"/42-*; do
        [ -d "$skill" ] || continue
        [ -f "$skill/SKILL.md" ] || continue

        found=$((found + 1))

        name=${skill##*/}
        target="$skills/$name"

        if [ -L "$target" ]; then
            existing=$(readlink -f "$target" 2>/dev/null || true)
            source=$(readlink -f "$skill")

            if [ "$existing" = "$source" ]; then
                printf '[42-devbox] Already linked: %s\n' "$name"
            else
                printf '[42-devbox] Conflict: %s (existing symlink preserved)\n' \
                    "$name"
                conflicts=$((conflicts + 1))
            fi
        elif [ -e "$target" ]; then
            printf '[42-devbox] Conflict: %s (existing entry preserved)\n' \
                "$name"
            conflicts=$((conflicts + 1))
        else
            ln -s "$skill" "$target"
            printf '[42-devbox] Linked: %s\n' "$name"
            linked=$((linked + 1))
        fi
    done

    if [ "$found" -eq 0 ]; then
        printf '[42-devbox] No valid 42-* skills found.\n'
        return
    fi

    printf '[42-devbox] Tutor skills found: %s\n' "$found"
    printf '[42-devbox] Skills linked: %s\n' "$linked"
    printf '[42-devbox] Conflicts: %s\n' "$conflicts"
    printf '[42-devbox] Skills directory: %s\n' "$skills"
}

if [ "$agent" = codex ] && ! sync_codex_daemon; then
    printf '[42-devbox] Daemon sync failed. Try codex --no-daemon.\n' >&2
fi

link_skills

exec "$@"
