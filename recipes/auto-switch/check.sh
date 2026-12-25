#!/bin/sh
# The launch step: refuses the launch when the harness of the account in $1 isn't installed.
case $1 in
claude-code:*) command=claude ;;
codex:*) command=codex ;;
grok:*) command=grok ;;
*) exit 0 ;;
esac

if ! command -v "$command" >/dev/null 2>&1; then
	echo "barn-cookbook/$(basename "$BARN_RECIPE"): $command isn't installed, and the account $1 needs it" >&2
	exit 1
fi
