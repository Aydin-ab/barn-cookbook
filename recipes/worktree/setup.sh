#!/bin/sh
# The setup step: prints the task's worktree, <worktrees_dir>/<task>, and makes it first when it isn't there yet.
# Only the folder goes to stdout: Barn starts the session in it.
set -eu

fail() {
	echo "barn-cookbook/worktree: $1" >&2
	exit 1
}

common_dir() {
	(cd "$1" && cd "$(git rev-parse --git-common-dir)" && pwd -P)
}

repo=$("$BARN_RECIPE/repo.sh")
worktree=${BARN_INPUT_WORKTREES_DIR%/}/$BARN_TASK

if [ -e "$worktree" ]; then
	# Reuse it only when it's the top of a worktree of this same repo.
	if prefix=$(git -C "$worktree" rev-parse --show-prefix 2>/dev/null) && [ -z "$prefix" ] &&
		[ "$(common_dir "$worktree")" = "$(common_dir "$repo")" ]; then
		printf '%s\n' "$worktree"
		exit 0
	fi
	fail "$worktree exists and isn't a worktree of $repo: move it away, or set another worktrees_dir"
fi

# A worktree whose folder was deleted by hand is still registered in the repo, and git would refuse the path.
# Its branch stays, and the new worktree uses it.
git -C "$repo" worktree remove "$worktree" >/dev/null 2>&1 || :

# The branch is named after the task: git makes it from the repo's HEAD, or uses it when it exists.
if ! out=$(git -C "$repo" worktree add "$worktree" 2>&1); then
	printf '%s\n' "$out" >&2
	fail "git couldn't add the worktree $worktree: $(printf '%s' "$out" | tr '\n' ' ')"
fi
printf '%s\n' "$worktree"
