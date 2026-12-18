---
name: ranger
description: Use when managing tasks with the ranger CLI — creating backlogs, tracking work, picking up tasks, prioritizing, or following the ranger PM workflow in any project
allowed-tools:
  - Bash(ranger)
  - Bash(ranger __internal skill *)
  - Bash(ranger list *)
  - Bash(ranger ls *)
  - Bash(ranger show *)
  - Bash(ranger s *)
  - Bash(ranger task list *)
  - Bash(ranger task ls *)
  - Bash(ranger t list *)
  - Bash(ranger t ls *)
  - Bash(ranger task show *)
  - Bash(ranger task s *)
  - Bash(ranger t show *)
  - Bash(ranger t s *)
  - Bash(ranger comment list *)
  - Bash(ranger comment ls *)
  - Bash(ranger c list *)
  - Bash(ranger c ls *)
  - Bash(ranger tag list *)
  - Bash(ranger tag ls *)
  - Bash(ranger g list *)
  - Bash(ranger g ls *)
---

Run `ranger __internal skill` and follow the guide it prints. The guide comes
from the installed ranger binary, so it describes the commands available in
that version.

If the command fails, the installed ranger predates the guide. Use `ranger
--help` and `ranger COMMAND --help`, and treat every change as tracked work:
create a task before starting, and mark it done only after the change is
committed.
