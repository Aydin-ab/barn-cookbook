# quick

A fast track for a fix too small for your usual setup. The recipe puts three steps back to Barn's defaults for the task you pick it for:

- `write_task`: Barn writes `TASK.md` from what you typed, so `--start` starts the task at once, even with [`write-task`](../write-task/) listed.
- `start_message`: the session gets Barn's default first message.
- `open_session`: the session opens in your current terminal, even with [`tmux-window`](../tmux-window/) listed.

Every other step still runs, such as [`worktree`](../worktree/)'s `setup_folder` and each recipe's `check_launch`.

## Requirements

None.

## Usage

Pick it for one task, such as a typo fix:

```sh
barn new "fix the typo in README" --recipe barn-cookbook/quick --start
```

Keep it out of `recipes`, where it would apply to every task.
