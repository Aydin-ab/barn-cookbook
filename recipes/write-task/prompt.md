# Write a new task

You were given a new task's name, its folder and what the user typed. Write the task to `TASK.md` in that folder, so that an agent can start on it later without asking questions.

1. Work out what the user wants done and why, from the text and the name. If the text is empty, work from the name. Keep any link the text gives in the task, but don't open it or read other files: write the task from what you were given.
2. Write `TASK.md`: a YAML header between two `---` lines, then the task in Markdown.

   ```markdown
   ---
   created: 2027-01-15
   ---

   # Fix the login redirect loop

   A few sentences: what to do, why, and what's out of scope.

   ## Done when

   - [ ] each check that shows the task is finished
   ```

   - `created`: today's date, as `YYYY-MM-DD`.
   - `repo`: only when the text names a git repo on this machine, as its path, such as `~/src/api`. Recipes such as `worktree` use it.
3. If something the task needs is unclear, list it under `## Open questions` instead of guessing.

Write only `TASK.md`. Change nothing else, and don't start the task. Nobody is watching this session, so don't ask questions.
