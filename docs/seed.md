# deduplicate — seed

A Ruby command-line tool that finds and deletes duplicate files across the
folders listed in a YAML settings file. It deletes files.

**Stack:** Ruby, standard library only, no Gemfile.

## Directory map

| Path | Holds |
|---|---|
| `deduplicate` | The program: reads the arguments, takes the lock, runs the cleaner |
| `lib/` | The classes the program uses |
| `directories.yaml` | A committed settings file. `./deduplicate directories.yaml` deletes duplicates in the folders it lists |
| `spec/` | The RSpec tests |
| `features/` | The acceptance features that `just features` runs |
| `containers/check/` | The image that `just check` runs in |
| `docs/system/` | How the project is now: features, architecture, context |
| `docs/backlog/goals.md` | What the project is for |
| `docs/record/journal/` | What happened, one file for each entry |

## Entry points

| Area | Start at |
|---|---|
| Arguments and start-up | `deduplicate` |
| Settings file | `lib/config_loader.rb` |
| Finding and deleting duplicates | `lib/duplicate_file_cleaner.rb` |
| Safe file reading | `lib/regular_file.rb` |
| Hash cache and its folder | `lib/cache_manager.rb`, `lib/cache_folder.rb` |
| Printing names | `lib/printable.rb` |

## Commands

| Command | Does |
|---|---|
| `just check` | The tests and the features, as run on each pushed commit |
| `just test` | The RSpec tests, in a container |
| `just features` | The acceptance features |
| `./deduplicate --dry-run settings.yaml` | Show what would be deleted |

## Where each document is

- `docs/system/features/` — requirements, stories, design and acceptance.
- `docs/system/architecture.md`, `docs/system/context.md`,
  `docs/system/actors.md`, `docs/system/qualities.md`.
- `docs/system/business/` — the charter, drivers, stakeholders, scope and strategy.
- `docs/system/runbook.md`, `docs/record/test-results.md`, `CHANGELOG.md`.
- Tasks are the GitHub issues of this project.

## Conventions

- `AGENTS.md` holds the rules for changing the code.
- The repository is public. Put nothing private in it.
- `.project-type`, `.task-backend` and `.check-service` name the project's
  type, its task store, and that each pushed commit is checked.

## Identifiers

| Prefix | Defined in | Covers |
|---|---|---|
| `GOAL` | `docs/backlog/goals.md` | goals |
| `REQ-F`, `REQ-U`, `REQ-N` | the `requirements.md` of a feature, and `docs/system/qualities.md` | functional, UI and non-functional requirements |
| `UC`, `UC-S` | the `stories.md` of a feature | use cases and user stories |
| `AC` | the `acceptance.md` of a feature | acceptance entries |
| `DES` | the `design.md` of a feature | design decisions |
| `DRV`, `STK`, `SCOPE`, `STRAT` | `docs/system/business/` | drivers, stakeholders, scope and strategy |
