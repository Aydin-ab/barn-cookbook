#!/bin/sh
# The launch step: refuses the launch when tmux is missing.
if ! command -v tmux >/dev/null 2>&1; then
	echo "community/tmux-window: tmux isn't installed; install it, or start with --no-recipe community/tmux-window" >&2
	exit 1
fi
