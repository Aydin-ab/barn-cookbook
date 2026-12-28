# worktree

Each task with a repo starts in its own git worktree, so tasks on the same repo don't get in each other's way. A task names its repo in its `TASK.md`, as the path of a repo on your machine:

```yaml
---
repo: ~/src/my-app
---
```

The worktree is `<dir>/<task>`, on a branch named after the task. Git creates the branch from the repo's checked-out commit, or uses the branch if it exists. Starting the task again reuses its worktree, and `barn start --work-dir` skips it for that start.

`barn remove` deletes the task's worktree too. Git won't delete one with uncommitted changes, and the branch stays, so no work is lost.

## Requirements

- `git`
- Claude Code's trust in the worktrees folder, once per account. Run `claude` there with that account's config folder and accept its prompt:

  ```sh
  mkdir -p ~/worktrees && cd ~/worktrees
  CLAUDE_CONFIG_DIR=~/.claude claude
  ```

- Permission for the agent to read and write the task's folder, which is outside the worktree. Allow the folder in its settings if yours asks for permission.

## Usage

```toml
recipes = ["barn-cookbook/worktree"]

# Only to change the default:
[recipe."barn-cookbook/worktree"]
dir = "~/src/worktrees"
```
