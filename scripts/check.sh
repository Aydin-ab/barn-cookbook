#!/bin/sh
# Checks every recipe here with `barn doctor` and `barn recipe show`, in a scratch home with a scratch config.
#
#   [BARN=/path/to/barn] scripts/check.sh
#
# It never reads or writes your own Barn config, tasks or state, and no harness can run: Barn gets an empty
# environment, and a PATH with only Barn itself and /usr/bin:/bin. So the accounts' own checks fail, and only the
# rest of barn doctor counts.
set -eu

fail() {
	echo "check: $1" >&2
	exit 1
}

repo=$(cd "$(dirname "$0")/.." && pwd -P)
barn=$(command -v "${BARN:-barn}") || fail "no ${BARN:-barn}: install Barn, or set BARN to its path"
barn=$(cd "$(dirname "$barn")" && pwd -P)/$(basename "$barn")

scratch=$(mktemp -d "${TMPDIR:-/tmp}/barn-cookbook.XXXXXX")
trap 'rm -rf "$scratch"' EXIT
trap 'exit 1' HUP INT TERM

# Barn goes in a folder of its own, since the one it's installed in may hold a harness too.
home=$scratch/home
config=$home/.config/barn
mkdir -p "$scratch/bin" "$config/cookbooks" "$home/state" "$home/one" "$home/two" "$home/Tasks"
chmod 700 "$home/state"
ln -s "$barn" "$scratch/bin/barn"
ln -s "$repo" "$config/cookbooks/barn-cookbook"

recipes=""
for file in "$repo"/recipes/*/recipe.toml; do
	[ -e "$file" ] || fail "no recipes in $repo/recipes"
	recipes="$recipes $(basename "$(dirname "$file")")"
done

# Every recipe is listed, so doctor checks its inputs too.
{
	printf 'recipes = ['
	for recipe in $recipes; do printf '"barn-cookbook/%s", ' "$recipe"; done
	printf ']\n'
	cat <<'EOF'
tasks_dir = "~/Tasks"
state_dir = "~/state"
default_account = "claude-code:one"

[accounts.claude-code]
one = "~/one"
two = "~/two"

# Every required input of every recipe.
[recipe."barn-cookbook/auto-switch"]
to = "claude-code:two"

[recipe."barn-cookbook/finish-summary"]
account = "claude-code:one"

[recipe."barn-cookbook/write-task"]
account = "claude-code:one"
EOF
} >"$config/config.toml"
chmod 600 "$config/config.toml"

cd "$home"
run_barn() {
	env -i HOME="$home" PATH="$scratch/bin:/usr/bin:/bin" barn "$@"
}

failed=0

# The scratch config is clean and no harness is installed, so any other failure or warning is about a recipe.
run_barn doctor >"$scratch/out" 2>&1 || :
if grep -v -e '^ok ' -e '^fail account ' "$scratch/out" | grep -q .; then
	echo "FAIL  barn doctor" >&2
	grep -v -e '^ok ' -e '^fail account ' "$scratch/out" >&2
	failed=1
else
	echo "ok    barn doctor"
fi

for recipe in $recipes; do
	if run_barn recipe show "barn-cookbook/$recipe" >"$scratch/out" 2>&1; then
		echo "ok    barn recipe show barn-cookbook/$recipe"
	else
		echo "FAIL  barn recipe show barn-cookbook/$recipe" >&2
		cat "$scratch/out" >&2
		failed=1
	fi
done

exit "$failed"
