# Duplicate removal — stories

## Use cases

**UC-1 — The user removes duplicates.** Actor: User. Goal: keep one copy of each file. Main flow: 1. the user lists folders in a YAML file; 2. the user runs the tool; 3. the tool deletes each duplicate and prints it. Variations: the settings file is wrong, and the tool refuses it; a path cannot be read, and the tool reports it and goes on. Serves: REQ-F-1, REQ-F-2, REQ-F-3, REQ-F-5, REQ-F-6, REQ-U-1, REQ-U-2, REQ-U-3.

**UC-2 — The user previews a run.** Actor: User. Goal: see what would be deleted. Main flow: 1. the user runs the tool with `--dry-run`; 2. the tool prints each file it would delete. Serves: REQ-F-4.

## User stories

- **UC-S-1** (serves REQ-F-1, REQ-F-2, REQ-U-1; from UC-1) — As a user, I want duplicate files deleted and listed, so that I keep one copy of each.
- **UC-S-2** (serves REQ-F-3, REQ-F-5, REQ-F-6, REQ-U-3; from UC-1) — As a user, I want the tool to keep a file when it is not sure, so that I do not lose the only copy.
- **UC-S-3** (serves REQ-F-4; from UC-2) — As a user, I want a dry run, so that I can check the list before anything is deleted.
