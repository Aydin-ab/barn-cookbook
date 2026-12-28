# finish-summary

An agent summarizes each task when it finishes. It reads the task's folder and writes at most 15 lines to `SUMMARY.md` there, following the instructions in [`prompt.md`](prompt.md). Each summary is a new session, which uses some of that account's quota.

## Requirements

- The account the agent runs on, under `[accounts]` in your config, with its harness installed and signed in. A Claude Code account must also [trust your tasks folder](https://aydin-ab.github.io/barn/install/#trust-your-tasks-folder-in-claude-code).
- Permission for the agent to read this cookbook's folder and write in the task's folder without asking, since nobody is there to answer. Allow both in the harness's settings for that account.

## Usage

Set the account the agent runs on:

```toml
recipes = ["barn-cookbook/finish-summary"]

[recipe."barn-cookbook/finish-summary"]
account = "claude-code:personal"
```
