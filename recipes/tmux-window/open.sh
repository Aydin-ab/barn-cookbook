#!/bin/sh
# The open step: attaches to the session in a new tmux window named after the task. With no tmux running, the
# window opens in a new background tmux session named barn.
set -eu

if tmux has-session 2>/dev/null; then
	tmux new-window -n "$BARN_TASK" "$BARN_ATTACH"
else
	tmux new-session -d -s barn -n "$BARN_TASK" "$BARN_ATTACH"
fi
