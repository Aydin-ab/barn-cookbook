# auto-switch

The recipe switches every task in progress off an account at its usage limit, onto the account you name. Each task goes on in a new session, in the same folder.

## Requirements

- `barn watch` running, such as in a spare terminal. It's what notices the limit, and the recipe can't check that it runs.
- A Claude Code or Codex account to watch. Barn can't read Grok Build's usage.
- The account to switch to, under `[accounts]` in your config, with its harness installed and signed in. A Claude Code account must also [trust the folders your tasks run in](https://aydin-ab.github.io/barn/install/#trust-your-tasks-folder-in-claude-code).

## Usage

A limit is on an account, not one task, so `--recipe` and `--no-recipe` don't affect the switch. List the recipe in `recipes` instead, with the account to switch to:

```toml
recipes = ["barn-cookbook/auto-switch"]

[recipe."barn-cookbook/auto-switch"]
account = "claude-code:personal"
```
