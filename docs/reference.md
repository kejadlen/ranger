# Reference

`ranger --help` and each command's `--help` list every flag. This page covers the rules behind them.

## Commands

Task verbs are top-level commands; `comment` and `tag` take a subcommand.

| Command | Aliases | Does |
|---|---|---|
| `create <title>` | `new` | Create a task |
| `list` | `ls` | List tasks, grouped by state |
| `show <key>` | `s` | Show a task with its tags and comments |
| `edit <key>` | `e` | Change title, description, state, or position; with no flags, open `$EDITOR` |
| `move <key>` | `mv` | Change position; needs `-B` or `-A` |
| `archive <key>` | | Hide a task from lists and the board |
| `unarchive <key>` | | Undo `archive` |
| `delete <key>` | `del` | Delete a task, its comments, and its tag links; asks first unless `--yes` |
| `rebalance` | | Respace every task's position, keeping the order |
| `comment add <key> <body>` | `a` | Add a comment |
| `comment list <key>` | `ls` | List a task's comments, oldest first |
| `tag add <key> <tag>` | | Tag a task, creating the tag if new; one tag per call |
| `tag remove <key> <tag>` | `rm` | Untag a task; the tag itself remains |
| `tag list` | `ls` | List tags used by tasks matching the filter; `--all` for every tag |
| `tag prune` | | List tags with no tasks; `--apply` deletes them |
| `serve` | | Start the web board; `--port` defaults to 3000 |

Each task verb also works under its noun: `ranger task list` is `ranger list`. The nouns have aliases: `t` for `task`, `c` for `comment`, `g` for `tag`. `ranger` with no command runs `list`.

## Global options

These work on every command.

| Option | Environment variable | Meaning |
|---|---|---|
| `--db <path>` | `RANGER_DB` | Database file. Default: `$XDG_DATA_HOME/ranger/ranger.db` |
| `--default-filter <terms>` | `RANGER_DEFAULT_FILTER` | Filter every command works within. Empty matches every task |
| `--filter <terms>` | | Terms added to the default filter |
| `--json` | | Print JSON instead of text |
| `--color <when>` | `NO_COLOR`, `TERM=dumb` | `auto` (default), `always`, or `never`. `auto` colors a terminal unless `NO_COLOR` is set or `TERM` is `dumb` |

`edit` with no field flags reads `EDITOR`. `RANGER_DEFAULT_BACKLOG` is deprecated: when `RANGER_DEFAULT_FILTER` is unset, its value `<name>` becomes the default filter `project:<name>`, with a warning.

## Filters

A filter is a space-separated list of terms. A task matches when it matches every term. An empty filter matches every task.

| Term | Matches tasks |
|---|---|
| `bug` | tagged `bug` |
| `project:ranger` | tagged `project:ranger` |
| `state:ready` | in state `ready` |
| `-bug`, `-state:done` | not matching the term after the `-` |

A lone `-` is an error. The effective filter is the default filter followed by `--filter`'s terms.

Each command uses the filter differently:

| Command | Effect |
|---|---|
| `list` | Shows matching tasks, minus archived ones unless `--archived`. `--state` replaces any `state:` terms; `--tag` adds a tag term |
| `create` | Adds every positive tag term to the new task. Takes the first positive `state:` term as its state unless `--state` is given |
| `tag list` | Shows tags used by matching tasks |
| `serve` | Sets the board's filter when the URL has no `?filter=` |
| Every command that takes a key | Resolves the key among matching tasks first (see [Keys](#keys)) |

## Tags

A tag name splits on its first colon into a key and a value: `project:ranger` has key `project` and value `ranger`. A bare tag such as `bug` has an empty key, so `bug` and `:bug` are the same tag.

A tag name is rejected when:

- it has nothing after the colon (`x:`, `:`, or empty);
- it contains whitespace;
- its key starts with `-` (`-a:b`);
- its key is `state` (`state:x`).

A bare tag may start with `-`. In a filter, write it as `:-x`, since `-x` means "not `x`".

The `project` key has one special use: the board's menu lists every `project:` tag.

## States

| State | Meaning |
|---|---|
| `icebox` | Captured, not committed to. The default for new tasks |
| `ready` | Committed, ordered by priority |
| `in_progress` | Being worked on |
| `done` | Finished |

Setting a task to `done` records the current time as its done time, shown as `Done:` in `show` and `done_at` in JSON. Setting any other state clears it.

## Keys

A key is 16 random letters from `k` to `z`. Commands accept any prefix that matches one task.

Ranger looks up a prefix among the tasks matching the filter first. If none match, it searches every task, so a key from outside the filter still works. A prefix matching more than one task is an error.

Text output shows the first 8 letters of a key. With color on, the shortest unique prefix among the filtered tasks is bold and the rest dim.

## Ordering

All tasks share one global order. `list` and the board show tasks in this order within each state. States appear in the order `in_progress`, `ready`, `icebox`, `done`.

When a filter has a positive `state:done` term, `list` orders by done time, oldest first, instead.

| Event | New position |
|---|---|
| Task created | End of the order |
| State changes toward `done` (for example `icebox` → `ready`) | After the last task in the new state |
| State changes toward `icebox` (for example `ready` → `icebox`) | Before the first task in the new state |
| `-B <key>` | Immediately before that task |
| `-A <key>` | Immediately after that task |
| `-B <key> -A <key>` | Between the two tasks |

A `-B` or `-A` anchor must be in the same state as the moved task; otherwise the command fails with `can't move <state> task relative to <state> task`. With `--state` and `-B`/`-A` together, the state changes first.

Positions are strings that sort in order. Inserting between two tasks never renumbers others, but positions grow longer over time; `rebalance` shortens them.

## Archived tasks

Archived tasks are hidden from `list` (unless `--archived`) and from the board. They keep their state, tags, and comments, and their keys still resolve.

## Web server

`ranger serve` listens on port 3000 (or `--port`) on all network interfaces. It has no authentication.

| Route | Purpose |
|---|---|
| `GET /` | The board for the server's filter |
| `GET /?filter=<terms>` | The board for `<terms>`, replacing the server's filter. `?filter=` with no value shows every task |
| `GET /b/<name>` | Redirects to `/?filter=project:<name>` |
| `POST /api/tasks/<key>/move` | Body `{"state": ..., "before": ..., "after": ...}`, each optional. Changes state, then position |

The board has three columns: **Backlog** (in progress, then ready), **Icebox**, and **Done**. Ready and icebox tasks can be dragged within and between those two lists. In-progress and done tasks can't be dragged.

## JSON output

With `--json`, commands print pretty-printed JSON. Timestamps are UTC in `YYYY-MM-DDTHH:MM:SSZ` form.

A task:

```json
{
  "id": 4,
  "key": "olmkwmrmvxpwqmzp",
  "title": "Paint the hallway",
  "description": null,
  "state": "ready",
  "position": "v",
  "archived": false,
  "created_at": "2026-12-15T04:13:21Z",
  "updated_at": "2026-12-15T04:13:21Z",
  "done_at": null
}
```

A tag is `{"id", "name", "key", "value"}`. A comment is `{"id", "task_id", "body", "created_at"}`.

| Command | Prints |
|---|---|
| `create`, `edit`, `move`, `archive`, `unarchive`, `delete` | The task |
| `list` | An array of tasks |
| `show` | `{"task": <task>, "comments": [...], "tags": [...]}` |
| `rebalance` | `{"rebalanced": <count>}` |
| `comment add` | The comment |
| `comment list` | An array of comments |
| `tag add` | The tag |
| `tag remove` | Nothing |
| `tag list`, `tag prune` | An array of tags |

## Database

The database is a single SQLite file. Ranger applies any pending migrations each time it opens it, so upgrading ranger upgrades the file in place. Before migrating an existing database, it writes a copy next to it named `<db>.YYYY-MM-DDTHHMMSS.bak` and prints the path.
