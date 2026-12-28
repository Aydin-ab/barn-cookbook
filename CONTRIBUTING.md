# Contributing

New recipes and fixes are welcome. Barn's guides cover [writing a recipe](https://aydin-ab.github.io/barn/recipes/) and [sharing it in a cookbook](https://aydin-ab.github.io/barn/cookbooks/#write-a-cookbook). This page adds what's specific to the community cookbook.

## Add a recipe

Give the recipe a folder in `recipes/`, named in lowercase letters, digits and hyphens:

```text
recipes/
  my-recipe/
    README.md      # its page in the catalog
    recipe.toml    # its description, inputs, steps and events
    check.sh       # any scripts it runs
```

- Follow Barn's rules for [reusable recipes](https://aydin-ab.github.io/barn/cookbooks/#write-reusable-recipes).
- Say what the recipe does in one short line, as the `description` in `recipe.toml`, such as `Opens each session in a new tmux window, named after its task`. That line is its card in the catalog, which shows two lines at most.
- Set each required input in the scratch config in `scripts/check.sh`, so `make check` can run the recipe.

## Write its README

Follow Barn's layout for [a recipe's README](https://aydin-ab.github.io/barn/cookbooks/#write-the-readmes): a `# <recipe>` title, what the recipe does, then `## Requirements` and `## Usage`. The README becomes the recipe's page in [the catalog](https://aydin-ab.github.io/barn-cookbook/), which adds an inputs table and the recipe's `recipe.toml`, so leave both out.

[`worktree`](recipes/worktree/README.md) is a good model. Link a file in the recipe's folder by its name, such as `[fork.sh](fork.sh)`, and another recipe as `../<recipe>/`. Both kinds of link work on GitHub and in the catalog.

## Check your recipe

```sh
make check
```

It runs [Barn's checks](https://aydin-ab.github.io/barn/recipes/#validate-a-recipe) on every recipe in a scratch folder, and checks the layout of every README. It never touches your own Barn setup or runs a harness. Requires Python 3.11 or later, and Barn on your `PATH` or set as `BARN=/path/to/barn`.

`make serve` previews the catalog at `http://127.0.0.1:8001/barn-cookbook/`. Requires [uv](https://docs.astral.sh/uv/).

## Open a pull request

A maintainer reviews every pull request, scripts included, since recipes run commands on people's machines. A change to a recipe also goes to its author for review.
