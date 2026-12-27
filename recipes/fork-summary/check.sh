#!/bin/sh
# The launch step: refuses a Claude Code task's launch when a command fork.sh needs is missing.
case $BARN_ACCOUNT in
claude-code:*) ;;
*) exit 0 ;;
esac
for command in barn claude jq; do
	if ! command -v "$command" >/dev/null 2>&1; then
		echo "barn-cookbook/fork-summary: $command isn't installed; install it, or start with --no-recipe barn-cookbook/fork-summary" >&2
		exit 1
	fi
done
