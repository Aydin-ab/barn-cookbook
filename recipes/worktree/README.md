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
- Claude Code's trust in the worktrees folder, once per account. Run `claude` there with that account's config folder and accept its prompt:

  ```sh
  mkdir -p ~/worktrees && cd ~/worktrees
  CLAUDE_CONFIG_DIR=~/.claude claude
  ```

- Permission for the agent to read and write the task's folder, which sits outside the worktree. Allow that folder in the harness's settings if it asks.

## Usage

Turn it on for every task with a repo:

```toml
recipes = ["barn-cookbook/worktree"]

# Only to change the default:
[recipe."barn-cookbook/worktree"]
worktrees_dir = "~/src/worktrees"
```
