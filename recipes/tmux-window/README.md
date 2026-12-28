# tmux-window

Each session opens in a new tmux window named after the task, instead of in your current terminal. The window opens in your tmux session when you're inside tmux, and in the one you used last when you're not. The recipe starts a tmux session named `barn` in the background when tmux isn't running, and `tmux attach` shows it.

## Requirements

- `tmux`

## Usage

```toml
recipes = ["barn-cookbook/tmux-window"]
```
