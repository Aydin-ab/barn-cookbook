# Write a new task

You were given a new task's name, its folder, what the user typed, and maybe a link to where it came from and its type, priority or due date. Write the task to `TASK.md` in that folder, so that an agent can start on it later without asking questions.

1. Work out what the user wants done and why, from the text and the name. If the text is empty, work from the name. Don't open the link or read other files: write the task from what you were given.
2. Write `TASK.md`: a YAML header between two `---` lines, then the task in Markdown.

   ```markdown
   ---
   type: coding
   created: 2027-01-15
   priority: medium
   source: https://jira.example.com/browse/WEB-42
   ---

   # Fix the login redirect loop

   A few sentences: what to do, why, and what's out of scope.

   ## Done when

   - [ ] each check that shows the task is finished
   ```

   - `type`: the type you were given, else one word, such as `coding`, `research` or `writing`.
   - `created`: today's date, as `YYYY-MM-DD`.
   - `priority`: the priority you were given, else `low`, `medium` or `high`. Use `medium` unless the text says otherwise.
   - `source`: the link, or `typed by user` when there's none.
   - `due`: the due date you were given, else one the text gives, as `YYYY-MM-DD`. Leave it out when there's none.
   - `repo`: only when the text names a git repo on this machine, as its path, such as `~/src/api`. Recipes such as `worktree` use it.
3. If something the task needs is unclear, list it under `## Open questions` instead of guessing.

Write only `TASK.md`. Change nothing else, and don't start the task. Nobody is watching this session, so don't ask questions.
