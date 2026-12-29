#!/bin/sh
# The task.removed event: removes the task's worktree, <worktrees_dir>/<task>, once barn remove has deleted the task.
# Git refuses a worktree with changes, so nothing uncommitted is lost, and the task's branch stays.
set -eu

worktree=${BARN_INPUT_WORKTREES_DIR%/}/$BARN_TASK
# Only the top of a worktree: git also refuses a repo's main one.
prefix=$(git -C "$worktree" rev-parse --show-prefix 2>/dev/null) && [ -z "$prefix" ] || exit 0
git -C "$worktree" worktree remove "$worktree"
