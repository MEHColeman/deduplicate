# Hash cache — requirements

## Functional

- **REQ-F-7** (must) — The hash of a file is kept between runs. It is used only while the algorithm, size, modification time, inode and device are the same. Serves: GOAL-1. Verified by: AC-11
- **REQ-F-8** (must) — Only one run at a time works with a cache folder. A second run stops with a message, also when it is a dry run. Serves: GOAL-1. Verified by: AC-12
- **REQ-F-9** (must) — The tool stops with a message when the cache folder is a link, is not a folder, belongs to another user, or can be written by others. Serves: GOAL-1. Verified by: AC-13

## UI

None.

## Non-functional

- **REQ-N-3** (must) — The cache folder has mode 0700 and the cache file mode 0600. Serves: GOAL-1. Concern: quality goal 1. Verified by: AC-14
- **REQ-N-4** (should) — A cache file that cannot be read as a JSON object counts as empty. A save replaces the file in one step, and a failed save is reported. Serves: GOAL-1. Concern: quality goal 3. Verified by: AC-15
