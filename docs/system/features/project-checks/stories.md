# Project checks — stories

## Use cases

**UC-4 — The maintainer checks a change.** Actor: Maintainer. Goal: know that a change broke nothing. Main flow: 1. the maintainer pushes a commit, or runs `just check` in the check image; 2. the tests and features run; 3. the command says whether all of them passed. Serves: REQ-F-10.

## User stories

- **UC-S-6** (serves REQ-F-10; from UC-4) — As the maintainer, I want one command that checks the project, so that I know a change is safe.
