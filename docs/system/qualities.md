# deduplicate — qualities

## Quality goals

The three qualities that matter most, in order. When two pull apart, the earlier
one wins.

1. **Safe.** The tool never deletes a file unless a copy with the same bytes stays. When it is not sure, it keeps the file.
2. **Clear.** It says what it deleted, kept and skipped, and a dry run shows this first.
3. **Quick to run again.** A later run uses the stored hash of a file that has not changed.

## Performance

None.

## Security

None.

## Reliability

None.

## Usability and accessibility

None.

## Operability

None.

## Portability

- **REQ-N-1** (should) — The tool runs on Ruby 3.0 or later with the standard library only. Serves: GOAL-1. Concern: STK-1. Verified by: unverified

## Accepted risks

What the project lives with, and why.

- **A deleted file is gone.** There is no undo. The dry run and the comparison before each delete lower the risk, and the user's backup covers the rest.
- **One file seen through two mounts can be deleted as a copy.** Some file systems round or make up the times the tool looks at. `README.md` says not to list two mounts of the same files.
- **Two users or two machines can run at once.** The lock covers one cache folder only.
- **Empty files count as copies of each other.** They all have the same content, so one is kept and the others are deleted. `README.md` does not say this. A dry run shows them.
- **A run that skipped something still ends with exit status 0.** A script that calls the tool must read the output.
- **`directories.yaml` in the repository is a working settings file.** A person who runs it deletes duplicates in the folders it names, when they exist.
- **The repository has no licence file.** It does not say whether others may copy or change the code.
