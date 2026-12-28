# Contributing

New recipes and fixes are welcome. Barn's guide to [writing a cookbook](https://aydin-ab.github.io/barn/cookbooks/#write-a-cookbook) covers how recipes work.

## Add a recipe

Give the recipe a folder in `recipes/`, named in lowercase letters, digits and hyphens:

```text
recipes/
  my-recipe/
    recipe.toml    # its description, inputs, steps and events
    README.md      # its page in the catalog
    check.sh       # any scripts it runs
```

- Say what it does in one short line in `recipe.toml`, such as `Opens each session in a new tmux window, named after its task`. That line is its card in the catalog, which shows two lines at most.
- Give an input a default only when it's right for everyone. Leave accounts and personal paths without one, and set each required input in the scratch config in `scripts/check.sh`.
- Check every dependency in the `check_launch` step, with a clear message on stderr when one is missing.
- Keep prompts in files, not in `recipe.toml`.
- Refer to scripts as `"$BARN_RECIPE/setup.sh"`, never by a full path, and make them executable.

## Write its README

The README becomes the recipe's page in [the catalog](https://aydin-ab.github.io/barn-cookbook/), which adds an inputs table and the recipe's `recipe.toml`. Start it with `# <recipe>`, say what the recipe does in a few short paragraphs, then add two sections:

- `## Requirements`: every tool, account and permission it relies on, or "None."
- `## Usage`: the config lines that turn it on, with a value for each required input.

[`worktree`](recipes/worktree/README.md) is a good model. Link a file in the recipe's folder by its name, such as `[fork.sh](fork.sh)`, and another recipe as `../<recipe>/`. Both kinds of link work on GitHub and in the catalog.

## Check your recipe

```sh
make check
```

It runs every recipe through Barn in a scratch folder and checks every README. It never touches your own Barn setup or runs a harness. Requires Python 3.11 or later, and Barn on your `PATH` or set as `BARN=/path/to/barn`.

`make serve` previews the catalog at `http://127.0.0.1:8001/barn-cookbook/`. Requires [uv](https://docs.astral.sh/uv/).

## Open a pull request

A maintainer reviews every pull request, scripts included, since recipes run commands on people's machines. A change to a recipe also goes to its author for review.
