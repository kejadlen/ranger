# Tutorial: track your first project

In this tutorial we will plan a small home project, painting a hallway, from first idea to finished. Along the way you will create tasks, order them, tag them, comment on them, and mark them done.

You need `ranger` installed. See [Getting Started](../README.md#getting-started) in the README.

## Use a scratch database

So this tutorial doesn't touch your real tasks, point ranger at a throwaway database:

```sh
export RANGER_DB=/tmp/ranger-tutorial.db
```

Ranger creates the file the first time you run a command.

## Capture an idea

Create the first task:

```sh
ranger task create "Pick a paint color" --filter project:house
```

You should see a line like this:

```
zwxksuon [icebox] Pick a paint color
```

The first word is the task's key. Your keys will differ from the ones here, because ranger picks them at random. In a color terminal, the first letter or two of the key is bold. That bold part is all you need to type to refer to the task.

Notice the task landed in `icebox`: new tasks start there, as ideas you haven't committed to yet. The `--filter project:house` part tagged it `project:house`, which puts it in the `house` project.

## Commit to some work

Add two tasks you know you'll do. `--state ready` puts them straight into the ready queue:

```sh
ranger task create "Buy paint" --filter project:house --state ready
ranger task create "Patch the drywall" --filter project:house --state ready
```

A filter can carry a state too. This does the same thing as `--state ready`:

```sh
ranger task create "Paint the hallway" --filter "project:house state:ready"
```

Now list the project:

```sh
ranger task list --filter project:house
```

```
[ready]
  rvvtywlw Buy paint
  lvmzrnlu Patch the drywall
  olmkwmrm Paint the hallway

[icebox]
  zwxksuon Pick a paint color
```

Tasks are grouped by state, and within a group the top task is the most important.

## Stop repeating yourself

Typing `--filter project:house` on every command gets old. Set it once:

```sh
export RANGER_DEFAULT_FILTER=project:house
ranger task list
```

```
[filter]
  project:house

[ready]
  rvvtywlw Buy paint
  lvmzrnlu Patch the drywall
  olmkwmrm Paint the hallway

[icebox]
  zwxksuon Pick a paint color
```

The `[filter]` header reminds you which filter is in effect. Every command from here on works inside the `house` project.

## Reorder the queue

The drywall needs patching before you buy paint, so it should be first. Move it before "Buy paint", typing your own key prefixes in place of `l` and `r`:

```sh
ranger task move l -B r
```

```
Moved lvmzrnlu Patch the drywall
```

`-B` means "before". There's also `-A`, "after".

## Promote and tag an idea

You've decided to pick the color after all. Move it to ready:

```sh
ranger task edit z --state ready
```

It's a quick task, so tag it:

```sh
ranger tag add z quick
```

## Start work and leave a note

Start on the drywall:

```sh
ranger task edit l --state in_progress
ranger comment add l "Needs a second coat of spackle"
ranger task list
```

```
[filter]
  project:house

[in_progress]
  lvmzrnlu Patch the drywall

[ready]
  rvvtywlw Buy paint
  olmkwmrm Paint the hallway
  zwxksuon Pick a paint color #quick
```

Notice three things:

- The drywall task has its own `in_progress` group at the top.
- "Pick a paint color" joined the bottom of the ready queue.
- It shows its `#quick` tag. The `project:house` tag is hidden, since every task listed has it.

## Finish a task

Mark the drywall done and look at it:

```sh
ranger task edit l --state done
ranger task show l
```

```
Key:     lvmzrnlu
Title:   Patch the drywall
State:   done
Created: 2026-12-15T04:13:21Z
Updated: 2026-12-15T04:13:28Z
Done:    2026-12-15T04:13:28Z
Tags:    project:house

--- 2026-12-15T04:13:28Z ---
Needs a second coat of spackle
```

Ranger recorded when the task was finished, and your comment is there below the details.

## Set an idea aside

You've decided someone else is picking the color. Archive the task instead of deleting it, so it stays on record:

```sh
ranger task archive z
ranger task list
```

```
[filter]
  project:house

[ready]
  rvvtywlw Buy paint
  olmkwmrm Paint the hallway

[done]
  lvmzrnlu Patch the drywall
```

The archived task is gone from the list. `ranger task list --archived` shows it again.

## See the board

Start the web server:

```sh
ranger serve
```

Open <http://localhost:3000>. You'll see the same tasks as a board, with columns for the backlog, the icebox, and done. Drag "Paint the hallway" above "Buy paint" and then run `ranger task list` in another terminal: the order changed there too. Press Ctrl-C to stop the server.

## What you've done

You captured an idea, committed to work, ordered it, tagged it, left a note, finished a task, and archived another. That's the whole loop.

To clean up, delete the scratch database and unset the variables:

```sh
rm /tmp/ranger-tutorial.db
unset RANGER_DB RANGER_DEFAULT_FILTER
```

Next:

- [How-to guides](how-to.md) for specific jobs, such as setting up a project or shell completions.
- [Reference](reference.md) for filter syntax, ordering rules, and JSON output.
- [About ranger's model](explanation.md) for why it works this way.
