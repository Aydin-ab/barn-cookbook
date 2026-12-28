# barn-cookbook

Barn's community cookbook: recipes for [Barn](https://github.com/Aydin-ab/barn), a task manager for coding agents, shared by its users. A [recipe](https://aydin-ab.github.io/barn/recipes/) changes one part of how Barn runs your tasks, such as the folder a session starts in.

[The catalog](https://aydin-ab.github.io/barn-cookbook/) has a page for each recipe.

## Install

```sh
barn cookbook add https://github.com/Aydin-ab/barn-cookbook
```

Its recipes are then named `barn-cookbook/<recipe>`, and `barn cookbook update barn-cookbook` gets new ones. Recipes run commands as you, so read what one runs before you use it:

```sh
barn recipe show barn-cookbook/worktree
```

## Contributing

New recipes and fixes are welcome. The [contributing guide](CONTRIBUTING.md) covers both.
