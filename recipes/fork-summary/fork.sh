#!/bin/sh
# The task.finished handler: forks the task's last Claude Code session in the background and gives the copy the
# prompt in $1. The copy knows everything the session did, and the session itself stays as it is.
set -eu

show=$(barn show "$BARN_TASK" --json)
field() { printf '%s' "$show" | jq -r "$1 // empty"; }

[ "$(field '.sessions[-1].harness')" = claude-code ] || exit 0
id=$(field '.sessions[-1].extra.session_id')
dir=$(field '.sessions[-1].extra.config_dir')
work=$(field '.task.work_dir')
if [ -z "$id" ]; then
	echo "barn-cookbook/fork-summary: $BARN_TASK's session has no conversation id to fork" >&2
	exit 1
fi

# As Barn does, leave CLAUDE_CONFIG_DIR unset for the default folder: setting it changes where Claude Code looks
# for the sign-in.
case $dir in
"~/"*) dir=$HOME/${dir#"~/"} ;;
esac
case $dir in
"" | "$HOME/.claude" | "$HOME/.claude/") unset CLAUDE_CONFIG_DIR ;;
*) export CLAUDE_CONFIG_DIR="$dir" ;;
esac

# A fork starts in Claude Code's default permission mode, so it gets the flags the session started with.
prompt=$1
set --
while IFS= read -r flag; do
	[ -n "$flag" ] && set -- "$@" "$flag"
done <<EOF
$(field '.sessions[-1].extra.mode[]?')
EOF

cd "${work:-$BARN_TASK_PATH}"
{
	cat "$prompt"
	printf '\nThe task is %s, and its folder is %s.\n' "$BARN_TASK" "$BARN_TASK_PATH"
} | claude --bg --resume "$id" --fork-session -n "$BARN_TASK-summary" "$@" >/dev/null
