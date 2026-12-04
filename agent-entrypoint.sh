#!/bin/sh
set -e

tutor_skills="/workspace/${TUTOR_DIR:-42-tutor}/.agents/skills"

case "$1" in
	codex) skills="$HOME/.agents/skills" ;;
	claude) skills="${CLAUDE_CONFIG_DIR:-$HOME/.claude}/skills" ;;
	*) printf 'Unknown agent: %s\n' "$1" >&2; exit 2 ;;
esac
agent="$1"
shift

link_skill() {
	if [ ! -e "$2" ] && [ ! -L "$2" ]; then
		ln -sT "$1" "$2" || [ -e "$2" ] || [ -L "$2" ]
	fi
}

if [ -d "$tutor_skills" ]; then
	mkdir -p "$skills"
	case "$agent" in
		codex)
			link_skill "$tutor_skills" "$skills/42-tutor"
			;;
		claude)
			for skill in "$tutor_skills"/*; do
				[ -f "$skill/SKILL.md" ] || continue
				link_skill "$skill" "$skills/${skill##*/}"
			done
			;;
	esac
fi

exec "$@"
