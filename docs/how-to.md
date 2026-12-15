# How-to guides

Short guides for specific jobs. They assume you know the basics from the [tutorial](tutorial.md).

## Work inside one project

A project is a `project:<name>` tag. To make every command work inside one, set the default filter in your shell or in a per-directory environment file (for example, direnv's `.envrc`):

```sh
export RANGER_DEFAULT_FILTER=project:my-project
```

With that set, `task list` shows only the project's tasks, new tasks get the `project:my-project` tag, and short key prefixes resolve among the project's tasks first.

To narrow further for one command, add `--filter`. It adds to the default filter:

```sh
ranger task list --filter bug         # project:my-project bug
ranger task list --filter -bug        # project:my-project -bug
```

To step outside the default filter for one command, set it to empty:

```sh
RANGER_DEFAULT_FILTER= ranger task list
```

`--filter` can't widen the default filter, only narrow it.

## Find your projects

Every project is a tag, so list all tags:

```sh
ranger tag list --all
```

Without `--all`, `tag list` shows only the tags used by tasks that match the current filter.

## Create a task in position

`-B` (before) and `-A` (after) work on `task create` and `task edit`, not just `task move`:

```sh
ranger task create "Fix the login bug" --state ready -B <top-key>
```

The anchor task must be in the same state as the task you're placing. To put a task at the top of the ready queue, anchor it before the current top task; there's no `--top` flag.

## Edit a task's title and description together

Run `task edit` with no flags to open the task in `$EDITOR`:

```sh
ranger task edit <key>
```

The first line is the title, and everything after it is the description. Save and quit to apply the change.

## Write a multi-line comment

Pass the body as one argument. A heredoc keeps the newlines:

```sh
ranger comment add <key> "$(cat <<'EOF'
Tried the cache flag; no change.

Next: profile the query.
EOF
)"
```

## Choose between done, archive, and delete

- **Done** is for finished work. It records the finish time.
- **Archive** is for work you won't do: rejected ideas, or tasks replaced by smaller ones. The task, its comments, and its tags stay in the database, and `task unarchive` brings it back. Leave a comment saying why before you archive.
- **Delete** is for mistakes, such as a duplicate or a task in the wrong project. It removes the task with its comments and tag links, and it can't be undone.

```sh
ranger comment add <key> "Superseded by <other-key>"
ranger task archive <key>
```

`task delete` asks for confirmation. Pass `--yes` to skip it in scripts.

## Clean up unused tags

Removing the last task from a tag leaves the tag behind. See which tags are unused, then remove them:

```sh
ranger tag prune           # dry run: lists what would go
ranger tag prune --apply   # removes them
```

## Run the board on another port

```sh
ranger serve --port 8080
```

The board shows the tasks matching the default filter, narrowed by `--filter` if you pass one. The menu next to the title switches between projects. For any other filter, put it in the URL:

```
http://localhost:8080/?filter=project:my-project%20bug
```

The server listens on every network interface and has no login, so anyone who can reach the port can see and reorder your tasks.

## Script against ranger

Add `--json` to any command:

```sh
ranger --json task list --state ready | jq -r '.[].title'
```

See [JSON output](reference.md#json-output) for the shapes.

## Set up shell completions

Completions include task keys from your database. Add the line for your shell to its startup file:

```sh
source <(COMPLETE=bash ranger)        # ~/.bashrc
source <(COMPLETE=zsh ranger)         # ~/.zshrc
COMPLETE=fish ranger | source         # ~/.config/fish/config.fish
```

## Keep the database somewhere else

```sh
export RANGER_DB=~/Dropbox/ranger.db
```

Or pass `--db <path>` to a single command. By default the database is at `$XDG_DATA_HOME/ranger/ranger.db`.
