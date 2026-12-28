# write-task

`barn new` hands your notes to an agent, which writes the task's `TASK.md` in the background: a header with today's date, what to do and a checklist of what makes it done. The agent follows the instructions in [`prompt.md`](prompt.md). Each task it writes is a new session, which uses some of that account's quota.

`barn new` returns while the agent is still writing, so `--start` can't start the task yet. Check the task once its `TASK.md` is written, then start it:

```sh
barn new fix-login "fix the login redirect loop"
barn doctor fix-login
barn start fix-login
```

## Requirements

- The account the agent runs on, under `[accounts]` in your config, with its harness installed and signed in. A Claude Code account must also [trust your tasks folder](https://aydin-ab.github.io/barn/install/#trust-your-tasks-folder-in-claude-code).
- Permission for the agent to read this cookbook's folder and write in the task's folder without asking, since nobody is there to answer. Allow both in the harness's settings for that account.

## Usage

Set the account the agent runs on:

```toml
recipes = ["barn-cookbook/write-task"]

[recipe."barn-cookbook/write-task"]
account = "claude-code:work"
```
