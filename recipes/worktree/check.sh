#!/bin/sh
# The launch step: refuses the launch when git, the task's repo or a usable worktrees folder is missing.
# Barn shows the last line of stderr, so each message is one line.
set -eu

refuse() {
	echo "barn-cookbook/worktree: $1" >&2
	exit 1
}

command -v git >/dev/null 2>&1 || refuse "git isn't installed"

case $BARN_INPUT_WORKTREES_DIR in
/*) ;;
*) refuse "worktrees_dir must be a full path or start with ~/, not \"$BARN_INPUT_WORKTREES_DIR\"" ;;
esac

repo=$("$BARN_RECIPE/repo.sh")
case $repo in
"") refuse "TASK.md has no repo: to make a worktree of" ;;
/*) ;;
*) refuse "repo: in TASK.md must be a local folder, as a full path or starting with ~/, not \"$repo\"" ;;
esac
[ -d "$repo" ] || refuse "repo: in TASK.md names a folder that doesn't exist: $repo"
git -C "$repo" rev-parse --git-dir >/dev/null 2>&1 || refuse "repo: in TASK.md isn't a git repo: $repo"
git -C "$repo" rev-parse --verify --quiet HEAD >/dev/null || refuse "the repo has no commit yet: $repo"
