# Goals and strategy

There is one goal, GOAL-1, in `docs/backlog/goals.md`: duplicate files are removed and one copy of each is kept. This page says how the project means to reach it. [fact: docs/backlog/goals.md]

## How

- **STRAT-1** — When it is not certain that a file is a duplicate, keep it and say why. Serves: GOAL-1. [fact: docs/system/features/duplicate-removal/stories.md UC-S-2]
- **STRAT-2** — Use the size and the hash to find likely duplicates quickly, and the bytes to decide. Serves: GOAL-1. [fact: docs/system/features/duplicate-removal/design.md DES-1 and DES-2]
- **STRAT-3** — Keep hashes between runs, and use one only while the file is unchanged. Serves: GOAL-1. [fact: docs/system/features/hash-cache/requirements.md REQ-F-7]
- **STRAT-4** — Use Ruby's standard library only, so that there is nothing else to install or update. Serves: GOAL-1. [judgement]

## What is given up

- Speed. The comparison reads both files again before each delete. [fact: README.md, "How it decides"]
- Some disk space. A pair of files that may be one file stays. [fact: docs/system/features/duplicate-removal/requirements.md REQ-N-2]
