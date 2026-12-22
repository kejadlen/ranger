# Ranger — Agent Instructions

## Project

Personal task tracker. Single Rust crate with a library and binary target. SQLite via sqlx, async with tokio, CLI with clap.

## Commands

```bash
just fmt                          # Format all code
just check                        # Type-check
just clippy                       # Lint (deny warnings)
just coverage                     # Run tests with coverage (fail under 100%)
just all                          # fmt + clippy + coverage
ranger --help                     # CLI usage (installed binary)
```

## Project Management

Use the `ranger` skill for task management workflow. The backlog for this project is `ranger`. Set `RANGER_DEFAULT_FILTER=project:ranger` to work in it on every command.

> **Note:** Always use the installed `ranger` binary for PM tasks, not `cargo run`. The repo may be in a non-compiling state during development. Install with `cargo install --path . --locked`.

**Use a jj workspace** (see `jj-workspaces` skill) for all feature work unless the change is exceedingly simple (e.g., a one-line config tweak or AGENTS.md update). Name workspaces `<key-prefix>-<short-descriptor>` (e.g., `voxv-position-args`).

## Architecture

```
src/
├── lib.rs               # Library root
├── db.rs                # SQLite connection, migrations
├── error.rs             # Error types
├── filter.rs            # Filter term language (`bug`, `project:x`, `state:ready`, `-term`)
├── key.rs               # jj-style key generation
├── models.rs            # Data types (Task, Comment, Tag, State)
├── position.rs          # Lexicographic fractional indexing
├── timestamp.rs         # UTC timestamp wrapper for sqlx and serde
├── ops/                 # CRUD operations per model
└── bin/ranger/          # CLI binary
    ├── main.rs          # Entrypoint, clap setup, DB path resolution
    ├── app.rs           # `Ranger`: pool and resolved settings passed to every command
    ├── completions.rs   # Dynamic shell completion of task keys
    ├── output.rs        # Human/JSON output helpers
    ├── skill.md         # Agent skill guide, printed by `ranger __internal skill`
    └── commands/        # One module per subcommand group
docs/                    # User docs (tutorial, how-to, reference, explanation); plans/ holds design notes
migrations/              # SQL schema
tests/
└── cli.rs               # End-to-end integration test
```

## Key Design Decisions

- **Keys**: jj-style random strings (16 chars, `k-z` alphabet). Reference by shortest unique prefix.
- **Positioning**: Lexicographic string-based ordering, one global order across all tasks. Insert between two positions without renumbering.
- **Single crate**: Library (`src/lib.rs`) and binary (`src/bin/ranger/`) in one crate. No workspace.
- **Backlogs are tags**: A task is in a backlog when it carries that backlog's `project:<name>` tag. `position` lives directly on the `tasks` table.
- **Flat task list**: No subtasks and no blocker or dependency edges. Both existed and were removed (migrations 005, 008, 011); record a dependency as a comment.
- **Tags**: Free-form labels on tasks via a many-to-many join table (`task_tags`). Used for cross-cutting concerns like `web`, `cli`, `infra`. Filter tasks by tag with `--tag`.
- **No compile-time checked queries**: Using `sqlx::query_as` with runtime binding, not `query_as!` macros. No need for `DATABASE_URL` at build time.
- **Web UI browser targets**: Latest Firefox and Safari. Modern APIs (Popover, CSS anchor positioning) are fair game.

## Testing

Tests use `tempfile` for isolated SQLite databases. Each test creates its own DB — no shared state.

The integration test (`tests/cli.rs`) exercises the full workflow via the compiled binary using `assert_cmd`.

## Environment

Tools come from the `flake.nix` dev shell, plus the DotSlash files in `bin/` (`grcov`, `just`, `zizmor`). Add a missing tool or Rust component there so it persists across sessions.

## Gotchas

- `sqlx::raw_sql` is used for migrations (multiple statements in one file). `sqlx::query` only runs one statement.
- SQLite foreign keys must be enabled per-connection (`foreign_keys(true)` on connect options).
- The `xdg` crate resolves `$XDG_DATA_HOME/ranger/ranger.db`. Override with `RANGER_DB` env var or `--db` flag.
- There are no backlog records. `RANGER_DEFAULT_FILTER` (`--default-filter`) sets the filter every command works within; `--filter` narrows it.
- **Bump `version` in `.claude-plugin/plugin.json` whenever anything under `skills/` changes.** Claude Code caches installed plugins by version, so an unbumped change (like `allowed-tools` in `SKILL.md`) never reaches users who already have the plugin.
- Migration uses `CREATE TABLE IF NOT EXISTS` so it's idempotent (safe to run on every connect).
- **Never modify existing migrations.** They have already been run against real databases. Schema changes go in new migration files only.
- **Migrations must not lose data.** When recreating a table, always `INSERT INTO ... SELECT` all rows from the original, including data in join tables (e.g. `task_tags`). Test migrations against a database with real data, not just empty schemas.
- SQLite doesn't support `ALTER TABLE DROP COLUMN` with foreign keys cleanly, so schema changes recreate the table. **`PRAGMA foreign_keys = OFF` does not protect child tables in a migration:** sqlx runs each migration in a transaction, where the pragma is a no-op, so `DROP TABLE` on a parent cascades and empties tables like `task_tags` and `comments`. Migration 013 (and probably 008 and 010) lost every tag link and comment this way. Copy child rows into a temporary table before the drop and restore them after, as migrations 003 and 015 do, and test the migration with rows in the child tables.

## CI and Releases

- **quire** (`origin`) is the source of truth. It mirrors to Gitea and GitHub (`.quire/config.fnl`).
- **Gitea** (`gitea` remote) is a plain mirror.
- **GitHub** (`github` remote) is a mirror. Runs CI and builds release artifacts.

Release flow:

1. quire mirrors `main` to GitHub.
2. GitHub CI workflow (`.github/workflows/ci.yml`) triggers on the push, runs CI, and once it passes creates a `vYYYY-MM-DD+<short-sha>` tag and GitHub release, builds macOS and Linux binaries, and publishes Dotslash configuration. It skips a SHA that already has a release that day.

## VCS

This project uses **jj** (Jujutsu), not git directly. Use `jj` commands for commits, diffs, and history.

**Prefer jj workspaces** (in `work/`) for feature work. See the `jj-workspaces` skill. Repo-wide changes like AGENTS.md updates should be made in the main workspace, not in feature workspaces.

### Finishing Workspace Work

When work in a workspace is complete and verified:

```bash
# 1. Return to main workspace
cd /Users/alpha/src/ranger

# 2. Sync to see workspace changes
jj workspace update-stale

# 3. Rebase workspace commits after the last described commit on main's line
jj rebase -s <first-workspace-commit> -A 'latest(trunk()..default@ ~ description(exact:""))'

# 4. Clean up — forget drops the workspace, then abandon its leftover empty WC
jj workspace forget <name>
jj abandon 'empty() & description(exact:"") & @-'
rm -rf work/<name>
```

The revset `latest(trunk()..default@ ~ description(exact:""))` finds the most recent commit after trunk that has a non-empty description — i.e., the last explicitly committed change on the main line.
