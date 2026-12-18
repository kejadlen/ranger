# Ranger — Task Management

Use the `ranger` CLI to manage project tasks. Run `ranger --help` for commands and syntax.

All work must correspond to a task in the backlog. If the user asks for something that isn't tracked, create a task first, then pick it up. When the user says "let's keep working" without specifying a task, pick up the next queued task (top of the queue).

## Quick Reference

Commands use `ranger <verb>` structure. Task verbs are top-level: `create` (alias `new`), `list` (`ls`), `show` (`s`), `edit` (`e`), `move` (`mv`), `delete` (`del`), `archive`, `unarchive`, `rebalance`. The nouns still work too — `ranger task <verb>`, `ranger comment <verb>`, `ranger tag <verb>` — with aliases `t`, `c`, `g`.

```bash
# Projects are `project:<name>` tags; there's no separate backlog command
ranger tag list --all                # Every tag, including each project:<name>

# Tasks
ranger create --filter project:<name> "Title"   # Create a task
ranger create --filter project:<name> --state ready --description "..." "Title"
ranger create --filter project:<name> -B <other> "Title"   # Create already in position
ranger list --filter project:<name>     # List tasks
ranger list --state ready --tag bug      # Filter by state and/or tag
ranger list --filter "project:ranger -bug state:ready"   # Terms: tag, key:value, state:, leading - negates
ranger create --filter "project:ranger state:ready" "Title"   # Gets the filter's positive tags and first state
ranger list --archived                   # Include archived tasks
ranger show <key>                        # Show task details
ranger edit <key> --state <state>        # Change task state
ranger edit <key>                        # No flags: opens $EDITOR (title on line 1, description below)
ranger move <key> -B <other>             # Reorder: place before another task
ranger move <key> -A <other>             # Reorder: place after another task
ranger archive <key>                     # Archive a task (hide without deleting)
ranger unarchive <key>                   # Restore an archived task
ranger rebalance                        # Respace every position, keeping the order
ranger delete <key>                      # Delete a task entirely (rare — see Conventions)
```

```bash
# Comments
ranger comment add <task-key> "Comment text"  # Add a comment to a task
ranger comment list <task-key>                # List comments on a task
```

Tags are created automatically — there's no `tag create` command. The first `ranger tag add <task-key> <name>` makes the tag exist.

```bash
ranger tag add <task-key> <tag-name>         # Add a tag (creates it if new)
ranger tag remove <task-key> <tag-name>      # Remove a tag from a task (alias: rm)
ranger tag list                              # List tags used by tasks the filter matches
ranger tag prune                             # Remove tags no longer attached to any task
```

Task states for `--state`: `icebox`, `ready`, `in_progress`, `done`. On `create` and `list`, `--state` replaces any `state:` terms in the filter, so `--state icebox` works under a default filter of `-state:done`.

`ranger task <verb>` and `ranger <verb>` are the same command — the noun spelling exists for muscle memory. Add `--json` to any command for machine-readable output.

Ranger has no blocker or dependency model — there is no `ranger blocker`. Record a blocker as a comment on the task.

Flags are spelled out in full: `--description`, not `--desc`; `--filter` has no short form and works on every command.

`-B`/`-A` work on `create` and `edit` too, so creating or editing in position needs no separate `move`.

`tag add` takes one tag per invocation — `ranger tag add <key> mirror config` fails on the second word.

### Default filter

The `RANGER_DEFAULT_FILTER` env var (or `--default-filter`) sets the filter every command works within, such as `project:ranger`. `--filter` narrows it rather than replacing it, so `--filter bug` under `project:ranger` means `project:ranger bug`. To step outside it, override the default: `RANGER_DEFAULT_FILTER= ranger list` matches every task. The filter limits `list` and `tag list`, gives new tasks its positive tags, and task keys resolve among matching tasks first, so displayed prefixes stay short. When nothing there matches, the key is looked up across every task, so a key from another project still works. `-B`/`-A` can anchor to any task.

Task keys are short prefixes (e.g. `tl`) of longer IDs — use just enough to be unique. There is no `--top` or `--bottom` flag; to move to the top, use `-B` with the first task's key.

## Conventions

- **Icebox**: ideas, not committed to
- **Ready**: committed, ordered by priority (top = most important)
- **In Progress**: actively being worked on
- **Done**: the change is committed (no commit, not done)

Top of the queue = most important. Bias toward quick wins — small easy tasks should be prioritized higher by default.

### Done vs. archive vs. delete

- **Done means committed.** The transition to done happens *after* `jj commit` (or equivalent) succeeds — never before, never "I'll commit in a sec." If the change isn't in version control, the task isn't done.
- **Archive** when a task won't be done — ideas decided against, or seed tasks that have been superseded by more concrete tasks broken out of them. Archive preserves history; the task can still be referenced and unarchived later.
- **Delete** is a last resort, reserved for tasks created in error (typo duplicates, wrong project, accidental). Prefer archive so the trail stays intact.

## Workflow

- Move a task to **in_progress** when starting work on it (`ranger edit <key> --state in_progress`), and back to **ready** if you stop before it's done. State should reflect what's actually happening — the board is only useful if it's accurate.
- Done = committed. Always commit first, then transition. If a task can't be tied to one or more commits, it isn't done — re-scope, split, or leave it in_progress until something lands.
- When creating or editing a task, review its tags. Add tags that apply (e.g. `bug`, area tags) and remove ones that no longer fit so `ranger list` filters stay useful.
- Leave a comment on the task when something comes up that future-you (or the next picker-upper) would want to know but that doesn't belong in a commit message: a decision made along the way, a blocker hit, a follow-up deferred, what you tried and ruled out, where you left off when stopping mid-task, or research and feasibility findings worked out before implementation starts. Commits explain the change that landed; comments explain the trail around it — including the trail leading *up to* it. Comment bodies can be multi-line (pass a heredoc); structure and newlines are preserved.
- When archiving a task, add a comment explaining why (`ranger comment add <key> "..."`) — superseded by which tasks, decided against for what reason. The reason is the point of preserving history.
- When you encounter a bug in ranger during other work, file it in the ranger project (`--default-filter project:ranger`) and tag it `bug`. Include what you observed, the expected behavior, and how to reproduce it in the description. Don't fix it inline — continue with the original task unless the bug blocks it.


If this guide came up short (a missing command, flag, gotcha, or workflow), file a task in the ranger project (`--default-filter project:ranger`) tagged `docs` that says what was missing. The guide lives in ranger's source at `src/bin/ranger/skill.md` and ships with the binary.
