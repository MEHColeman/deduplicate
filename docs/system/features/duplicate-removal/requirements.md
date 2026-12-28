# Duplicate removal — requirements

## Functional

- **REQ-F-1** (must) — The tool reads the folders to scan from the `directories` list of a YAML file. It refuses a file that is missing or cannot be parsed, a list that is missing or empty, and an entry that is not a string. Serves: GOAL-1. Verified by: AC-1
- **REQ-F-2** (must) — Of each set of files with the same content, the tool keeps the first one found and deletes the others. Serves: GOAL-1. Verified by: AC-2
- **REQ-F-3** (must) — Before each delete, the file is compared byte by byte with the kept copy. It stays when the two differ or either one changes during the comparison. Serves: GOAL-1. Verified by: AC-3
- **REQ-F-4** (must) — With `--dry-run` the tool reports what it would delete and deletes nothing. Serves: GOAL-1. Verified by: AC-4
- **REQ-F-5** (must) — Symbolic links inside the folders are skipped, and a listed folder that is a link to a folder is scanned. Two names for one file are not duplicates of each other. Serves: GOAL-1. Verified by: AC-5
- **REQ-F-6** (must) — A file or folder that cannot be read is reported and skipped, and the run goes on. Serves: GOAL-1. Verified by: AC-6

## UI

- **REQ-U-1** (must) — The tool prints each duplicate with its kept copy, each file it keeps after a comparison with the reason, and each path it skips. Wrong arguments give the usage line and exit status 1. Serves: GOAL-1. Verified by: AC-7
- **REQ-U-2** (could) — With `--verbose` the tool shows each file as it is processed. Serves: GOAL-1. Verified by: AC-8
- **REQ-U-3** (must) — File names and error messages are printed with control and invisible characters escaped. Serves: GOAL-1. Verified by: AC-9

## Non-functional

- **REQ-N-2** (should) — Two files on different devices with the same change time and modification time are kept, because they may be one file seen through two mounts. Some file systems round or make up these times, so not every case is detected. Serves: GOAL-1. Concern: quality goal 1. Verified by: AC-10
