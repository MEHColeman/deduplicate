# Hash cache — stories

## Use cases

**UC-3 — The user runs the tool again.** Actor: User. Goal: a faster run that is as safe as the first. Main flow: 1. the user starts a run; 2. the tool takes the lock; 3. it reuses the hashes of unchanged files. Variations: another run holds the lock, or the folder is unsafe, and the tool stops with a message. Serves: REQ-F-7, REQ-F-8, REQ-F-9, REQ-N-3.

## User stories

- **UC-S-4** (serves REQ-F-7; from UC-3) — As a user, I want unchanged files not to be read again, so that a later run is faster.
- **UC-S-5** (serves REQ-F-8, REQ-F-9, REQ-N-3; from UC-3) — As a user, I want one run at a time with a private cache, so that two runs cannot delete both copies.
