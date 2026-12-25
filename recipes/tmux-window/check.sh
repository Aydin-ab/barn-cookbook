#!/bin/sh
# The launch step: refuses the launch when tmux is missing.
if ! command -v tmux >/dev/null 2>&1; then
	echo "barn-cookbook/tmux-window: tmux isn't installed; install it, or start with --no-recipe barn-cookbook/tmux-window" >&2
	exit 1
fi
