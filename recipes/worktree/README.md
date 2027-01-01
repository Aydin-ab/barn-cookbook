# worktree

Each task with a repo gets its own git worktree, so tasks on the same repo don't collide. Give a task a repo by adding the repo's path to its `TASK.md`:

```yaml
---
repo: ~/src/my-app
---
```

The worktree goes in `~/worktrees/<task>`, on a branch named after the task. Git creates the branch from the repo's checked-out commit, or uses the branch if it already exists. Starting the task again reuses its worktree.

`barn remove` deletes the task's worktree too. Git refuses to delete one with uncommitted changes, and the branch stays, so no work is lost.

## Requirements

- `git`
- Barn 0.2.1 or later, which trusts each worktree's repository in Claude Code before a session starts there
- Permission for the agent to read and write the task's folder, which sits outside the worktree. Allow that folder in the harness's settings if it asks.

## Usage

Turn it on for every task with a repo:

```toml
recipes = ["barn-cookbook/worktree"]

# Only to change the default:
[recipe."barn-cookbook/worktree"]
worktrees_dir = "~/src/worktrees"
```
