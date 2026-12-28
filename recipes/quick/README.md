# quick

A fast track for a fix too small for your usual setup. It puts three steps back to Barn's own default for the task you pick it for:

- `write_task`: Barn writes `TASK.md` from what you typed, so `--start` can start the task at once, even with [`write-task`](../write-task/) listed.
- `start_message`: the session gets Barn's default message.
- `open_session`: the session opens in your terminal, even with [`tmux-window`](../tmux-window/) listed.

Every other step still runs, such as [`worktree`](../worktree/)'s `setup_folder` and each recipe's `check_launch`.

## Requirements

None.

## Usage

Pick it for one task:

```sh
barn new "fix the typo in README" --recipe barn-cookbook/quick --start
```

Leave it out of `recipes`, where it would apply to every task.
