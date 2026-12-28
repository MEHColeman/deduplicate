# Changelog

What changed for the person who runs the tool. There are no versions: a change
is in use after the next `git pull`. The newest month is first.

## 2026-12

- Each file is compared byte by byte with the kept copy before it is deleted.
- A stored hash is used only while the file is unchanged. Hashes are now SHA-512.
- The hash cache moved to a private folder in the user's cache directory. The first run after the update reads files again.
- Links inside the folders are skipped, and two names for one file are never treated as duplicates.
- A plain pair of copies is now found.
- One run works at a time. A second one stops with a message.
- A file that may be one file seen through two mounts is kept, with a message.
- A file or folder that cannot be read is reported and skipped, and the run goes on.
- File names are printed with control characters escaped.
- An option after the settings file is never ignored. Before, a `--dry-run` there was missed when `POSIXLY_CORRECT` was set.

## 2025-01

- First version: it deletes duplicate files in the folders of a YAML file, with `--dry-run`, `--verbose` and a hash cache.
