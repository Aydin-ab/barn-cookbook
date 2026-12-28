# fork-summary

The recipe forks a Claude Code task's session when the task finishes, and the copy writes the summary. The copy runs in the background and writes at most 15 lines to `SUMMARY.md` in the task's folder, following the instructions in [`prompt.md`](prompt.md). The original session stays as it is.

The copy knows everything the session did, which a [`finish-summary`](../finish-summary/) agent doesn't. Tasks on other harnesses are left alone.

The recipe is also an example of forking a session from a shell handler. [`fork.sh`](fork.sh) reads the session's conversation id and account folder from `barn show --json`, then runs `claude --bg --resume <id> --fork-session` in the session's folder.

## Requirements

- `barn`, `claude` and [`jq`](https://jqlang.org) on your `PATH`.
- Permission for the copy to write in the task's folder without asking, since nobody is there to answer. The copy runs in the permission mode the session started in, so allow the write in the harness's settings for that account, or start tasks in a mode that allows it.

## Usage

Turn it on for every task:

```toml
recipes = ["barn-cookbook/fork-summary"]
```
