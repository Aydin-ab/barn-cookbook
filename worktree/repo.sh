#!/bin/sh
# Prints the repo: of the task's TASK.md, with ~/ expanded. Prints nothing when it has none.
set -eu

repo=$(awk '
	{ sub(/\r$/, "") }
	NR == 1 { if ($0 != "---") exit; next }
	$0 == "---" { exit }
	/^repo:/ {
		sub(/^repo:[ \t]*/, "")
		quote = substr($0, 1, 1)
		if (quote == "\"" || quote == "\047") {
			$0 = substr($0, 2)
			end = index($0, quote)
			if (end) $0 = substr($0, 1, end - 1)
		} else {
			sub(/^#.*/, "")
			sub(/[ \t]+#.*/, "")
			sub(/[ \t]+$/, "")
		}
		print
		exit
	}' "$BARN_TASK_PATH/TASK.md")

# shellcheck disable=SC2088 # these match a ~ written in TASK.md
case $repo in
"~") repo=$HOME ;;
"~/"*) repo=$HOME/${repo#"~/"} ;;
esac
printf '%s\n' "$repo"
