# Runbook

How deduplicate is installed, run, updated and taken back. `README.md` holds the
rules it follows.

## Install

1. Install Ruby 3.0 or later.
2. Clone the repository. There is nothing to build.

## Run

1. Write a settings file that lists the folders, as `README.md` shows.
2. Check that no two folders are two mounts of the same files.
3. Run `./deduplicate --dry-run settings.yaml` and read the list.
4. Make sure a backup exists of anything that must not be lost.
5. Run `./deduplicate settings.yaml`.

`directories.yaml` in this repository is a real settings file. Do not use it as
an example to run: it deletes duplicates in the folders it names.

## Update

Run `git pull`. The next run uses the new version. There is no release and no
version number.

## Roll back

Run `git checkout <commit>` with the commit to go back to. Do not go back past
commit `9f73679`. Before it, the tool deleted a file on its hash alone, trusted
an old hash after a file had changed, and followed links to files.

## Back up and restore

The tool makes no backup.

| What | Restore |
|---|---|
| A deleted file | From the user's own backup, or by copying the kept file. The output names both |
| The hash cache | Not needed. The next run reads the files again and writes a new one |
| The code | Clone it again |

## When something is wrong

- "Another run is in progress": wait for that run to end. The lock goes when its program ends.
- "Cannot use the cache folder": the message gives the reason. Correct the owner or the mode of the folder, or remove the link.
- "Skipped": the file or folder could not be read, and the run went on. The exit status is still 0, so read the output.
- A hash is in doubt: delete `hash_cache.json` in the cache folder. A wrong hash cannot delete a file, because the bytes are compared first.
