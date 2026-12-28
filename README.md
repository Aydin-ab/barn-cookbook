# barn-cookbook

Starter recipes for [Barn](https://github.com/Aydin-ab/barn), a task manager for coding agents. A [recipe](https://aydin-ab.github.io/barn/recipes/) changes one part of how Barn runs your tasks, such as the folder a session starts in. Use the ones you like, together or alone.

| Recipe                              | What it does                                                                             |
| ----------------------------------- | ---------------------------------------------------------------------------------------- |
| [`write-task`](#write-task)         | Has an agent write each new task's `TASK.md` from what you type                          |
| [`worktree`](#worktree)             | Starts each task with a repo in its own git worktree                                     |
| [`tmux-window`](#tmux-window)       | Opens each session in a new tmux window                                                  |
| [`auto-switch`](#auto-switch)       | Moves tasks to another account at a usage limit                                          |
| [`finish-summary`](#finish-summary) | Has an agent write a short summary when a task finishes                                  |
| [`fork-summary`](#fork-summary)     | Has a copy of a finished task's Claude Code session write its summary                    |
| [`quick`](#quick)                   | Uses Barn's own write_task, start_message and open_session for one task, for a small fix |

## Install

```sh
barn cookbook add https://github.com/Aydin-ab/barn-cookbook
```

Its recipes are named `barn-cookbook/<recipe>`. Update it with:

```sh
barn cookbook update barn-cookbook
```

## Use a recipe

Recipes run commands as you. See what one runs before you use it:

```sh
barn recipe show barn-cookbook/worktree
```

Try it on one task:

```sh
barn start fix-login --recipe barn-cookbook/worktree
```

List the recipes for every task in one `recipes` line near the top of `~/.config/barn/config.toml`, before any `[table]`:

```toml
recipes = ["barn-cookbook/worktree", "barn-cookbook/tmux-window"]
```

Then run `barn doctor`, which checks your config and says when an input is missing. `--no-recipe barn-cookbook/worktree` leaves a recipe out for one task.

Each recipe checks what it needs before Barn launches a session for a task. Barn refuses the launch when something is missing and says why before it changes anything.

## Recipes

### `write-task`

`barn new` starts an agent in the background that writes the task's `TASK.md` from what you typed: a header with the day it was made, then what to do and a checklist of what makes it done. The instructions are in [`recipes/write-task/prompt.md`](recipes/write-task/prompt.md). Each new task is a new session, so it uses some of that account's quota.

`barn new` returns before the agent is done, so `--start` can't start the task yet. Check `TASK.md` once it's written, then start the task:

```sh
barn new fix-login "fix the login redirect loop"
barn doctor fix-login
barn start fix-login
```

**Needs**

- The account it runs on: listed under `[accounts]` in your config, with its harness installed and signed in. A Claude Code account must also trust your tasks folder (see [Folder trust](https://aydin-ab.github.io/barn/install/#trust-your-tasks-folder-in-claude-code)).
- An agent that may read this cookbook's folder and write in the task's folder without asking, since nobody is there to answer. Allow both in the harness's settings for that account.

**Inputs**

| Input     | Default               | What it is                                          |
| --------- | --------------------- | --------------------------------------------------- |
| `account` | None: you must set it | The account the agent runs on, as `harness:account` |

```toml
recipes = ["barn-cookbook/write-task"]

[recipe."barn-cookbook/write-task"]
account = "claude-code:work"
```

### `worktree`

Starts each task in its own git worktree, so tasks on the same repo don't get in each other's way. It applies to tasks whose `TASK.md` has a `repo:`, the path of a repo on your machine:

```yaml
---
type: coding
repo: ~/src/my-app
---
```

The worktree is `<dir>/<task>`, on a branch named after the task. Git creates the branch from the commit the repo has checked out, or uses the branch if it exists. Starting the task again reuses its worktree. `barn start --folder` skips the worktree for that start.

Deleting the task with `barn rm` removes its worktree too. Git refuses one with uncommitted changes, and the branch stays, so no work is lost.

**Needs**

- `git`
- Claude Code's trust in the worktrees folder, once per account. Run `claude` there with that account's config folder and accept its prompt:

  ```sh
  mkdir -p ~/worktrees && cd ~/worktrees
  CLAUDE_CONFIG_DIR=~/.claude claude
  ```

- An agent that may read and write the task's folder, which is outside the worktree. Allow the folder in its settings if yours asks for permission.

**Inputs**

| Input | Default       | What it is                                                             |
| ----- | ------------- | ---------------------------------------------------------------------- |
| `dir` | `~/worktrees` | The folder the worktrees go in: a full path, or one starting with `~/` |

```toml
recipes = ["barn-cookbook/worktree"]

# Only to change the default:
[recipe."barn-cookbook/worktree"]
dir = "~/src/worktrees"
```

### `tmux-window`

Opens each session in a new tmux window named after the task, instead of in your current terminal. The window opens in your tmux session when you're inside tmux, and in the one you used last when you're not. It starts a tmux session named `barn` in the background when tmux isn't running. `tmux attach` shows it.

**Needs** `tmux`.

**Inputs** None.

```toml
recipes = ["barn-cookbook/tmux-window"]
```

### `auto-switch`

Moves every task in progress off an account at its usage limit and onto the account you name. Each task goes on in a new session in the same folder.

List it in `recipes`: a limit is on an account, not on one task, so picking it with `--recipe` or dropping it with `--no-recipe` has no effect on the switch.

**Needs**

- `barn watch` running, for example in a spare terminal. It's what notices the limit. The recipe can't check this for you.
- A Claude Code or Codex account to watch. Barn can't read Grok Build's usage.
- The account you move to: listed under `[accounts]` in your config, with its harness installed and signed in. A Claude Code account must also trust the folders your tasks run in (see [Folder trust](https://aydin-ab.github.io/barn/install/#trust-your-tasks-folder-in-claude-code)).

**Inputs**

| Input | Default               | What it is                                         |
| ----- | --------------------- | -------------------------------------------------- |
| `to`  | None: you must set it | The account to move tasks to, as `harness:account` |

```toml
recipes = ["barn-cookbook/auto-switch"]

[recipe."barn-cookbook/auto-switch"]
to = "claude-code:personal"
```

### `finish-summary`

Has an agent summarize each task when it finishes: it reads the task's folder and writes at most 15 lines to `SUMMARY.md` there. The instructions are in [`recipes/finish-summary/prompt.md`](recipes/finish-summary/prompt.md). Each summary is a new session, so it uses some of that account's quota.

**Needs**

- The account it runs on: listed under `[accounts]` in your config, with its harness installed and signed in. A Claude Code account must also trust your tasks folder (see [Folder trust](https://aydin-ab.github.io/barn/install/#trust-your-tasks-folder-in-claude-code)).
- An agent that may read this cookbook's folder and write in the task's folder without asking, since nobody is there to answer. Allow both in the harness's settings for that account.

**Inputs**

| Input     | Default               | What it is                                            |
| --------- | --------------------- | ----------------------------------------------------- |
| `account` | None: you must set it | The account the summary runs on, as `harness:account` |

```toml
recipes = ["barn-cookbook/finish-summary"]

[recipe."barn-cookbook/finish-summary"]
account = "claude-code:personal"
```

### `fork-summary`

Forks a Claude Code task's session in the background when the task finishes. The copy writes a summary of at most 15 lines to `SUMMARY.md` in the task's folder, and the session itself stays as it is. The copy knows everything the session did, which a [`finish-summary`](#finish-summary) agent doesn't. The instructions are in [`recipes/fork-summary/prompt.md`](recipes/fork-summary/prompt.md). It leaves tasks on other harnesses alone.

It's also an example of forking a session from a shell handler. [`fork.sh`](recipes/fork-summary/fork.sh) reads the session's conversation id and account folder from `barn show --json`, then runs `claude --bg --resume <id> --fork-session` in the session's folder.

**Needs**

- `barn`, `claude` and [`jq`](https://jqlang.org) on your `PATH`.
- A copy that may write in the task's folder without asking, since nobody is there to answer. It runs in the permission mode the session started in, so allow the write in the harness's settings for that account, or start tasks in a mode that allows it.

```toml
recipes = ["barn-cookbook/fork-summary"]
```

### `quick`

A fast track for a fix too small for your usual setup. It puts three steps back to Barn's own for the task you pick it for:

- `write_task`: Barn writes `TASK.md` from what you typed, so `--start` can start the task at once, even with `write-task` listed.
- `start_message`: the session gets Barn's default message.
- `open_session`: the session opens in your terminal, even with `tmux-window` listed.

Every other step still runs, such as `worktree`'s `setup_folder` and each recipe's `check_launch`.

Pick it for one task, and leave it out of `recipes`, where it would apply to every task:

```sh
barn new "fix the typo in README" --recipe barn-cookbook/quick --start
```

**Needs** Nothing.

**Inputs** None.

## Contributing

New recipes and fixes are welcome. Barn's guide to [writing a cookbook](https://aydin-ab.github.io/barn/cookbooks/#write-a-cookbook) covers the details.

- Give each recipe one folder in `recipes/`, with its `recipe.toml` and scripts.
- Add its entry to this README: what it does, what it needs, its inputs and the config lines to use it.
- Give an input a default only when it's right for everyone. Leave accounts and personal paths without one, and set each required input in the scratch config in `scripts/check.sh`.
- List every dependency in the README, and check it in the `check_launch` step, with a clear message on stderr when it's missing. Barn runs that step before every launch.
- Keep prompts in files, not in `recipe.toml`.
- Refer to your scripts as `"$BARN_RECIPE/setup.sh"`, never by a full path, and make them executable.
- Run `make check` before you open a pull request. It needs Barn on your `PATH`, or `BARN=/path/to/barn make check`. It checks every recipe in a scratch folder, and never touches your own Barn setup or runs a harness.
