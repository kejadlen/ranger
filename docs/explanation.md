# About ranger's model

Ranger has few concepts: tasks, states, tags, and one order. This page explains why each looks the way it does. The README's [Design](../README.md#design) section covers what ranger leaves out compared with Pivotal Tracker.

## Projects are tags

Ranger once had backlog records: a task belonged to exactly one backlog, and a separate table listed them. That model forced a choice whenever a task touched two areas, and it needed its own commands to create, list, and delete backlogs.

Now a project is just the tag `project:<name>`. A task can sit in two projects, a project exists as soon as one task carries its tag, and every tool that works on tags (filtering, listing, pruning) works on projects for free. The cost is that nothing stops you mistyping a project name; `tag list --all` is how you'd spot `project:rangr`.

The `key:value` form isn't specific to projects. Any key works, such as `area:web` or `size:small`, and filters match the whole `key:value` pair.

## Filters narrow, never widen

The default filter, usually set with `RANGER_DEFAULT_FILTER`, is a standing scope: "I'm working in this project now." `--filter` adds terms to it instead of replacing it, so `--filter bug` means "bugs in this project", which is almost always what you meant.

The same filter drives creation. Creating a task under `project:ranger bug` tags it with both, so the new task shows up in the list you were looking at. Negated terms can't be turned into tags, so they don't affect creation.

Leaving the scope takes a deliberate step: setting the default filter to empty. That friction is on purpose; a command that silently reached outside your project would be easy to run by mistake.

## Keys resolve within the filter

Random keys never collide and never need renumbering, but 16 letters are too many to type. Ranger accepts any unique prefix, and computes uniqueness among the tasks matching the filter first. With a project of 30 tasks in a database of 3,000, one or two letters is usually enough.

Falling back to every task when nothing in scope matches means a key copied from somewhere else, such as a commit message, a comment, or another project, still works. The bold prefix in the output shows how much to type.

## One order for everything

Every task has a single position in one global order, whatever its state or tags. Views like a project list or a board column are slices of that order.

A global order means a project view and a tag view of the same tasks always agree on which comes first. It also means positions never need reconciling when a task gains or loses a tag.

Positions are strings compared alphabetically, so a task can always be placed between two others by picking a string between theirs, without renumbering anything. The strings grow as you insert into the same gap repeatedly; `task rebalance` respaces them.

## Why state changes move tasks

When a task changes state, ranger moves it to an edge of its new state group:

- Moving toward `done` (icebox → ready → in progress → done) puts it at the end. Promoting an idea to ready shouldn't jump it ahead of work you already prioritized, and finished tasks pile up in the order you finished them.
- Moving back toward `icebox` puts it at the start. A task you stopped working on goes back to the top of ready, where you'll see it next, instead of sinking below everything else.

## Why there are no subtasks or blockers

Ranger has had both, more than once: subtasks through a parent link, and blocker edges between tasks. Each was built and then removed as complexity that went unused. Without them, a big task is split into separate tasks and a dependency is recorded as a comment, so the list stays flat and the order alone says what's next.

The [tag cloud plan](plans/2026-09-10-tag-cloud.md) proposes bringing both back as an acyclic graph that orders the list. It isn't scheduled.

## Archive is not delete

Archiving keeps the task, its comments, and its tags, and hides it from everyday views. That matters because the reason a task was dropped is often worth more than the task itself: a comment like "superseded by `lwnx`" or "tried this, didn't help" saves someone from proposing it again. Deleting is for tasks that should never have existed.
