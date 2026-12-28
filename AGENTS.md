# deduplicate — agent instructions

Read `docs/seed.md` first.

Ruby CLI that deletes duplicate files (by content) across directories listed in
a YAML config. Entry point is the `deduplicate` executable. The logic is in
`lib/`:

- `config_loader` reads the YAML file and refuses one of the wrong shape.
- `cache_folder` finds the private cache folder, refuses an unsafe one, and
  holds the lock that lets only one run work at a time.
- `cache_manager` reads and writes the hash cache.
- `regular_file` opens regular files without following links.
- `duplicate_file_cleaner` finds duplicates and deletes them.
- `printable` escapes file names and error messages before they are printed.

The hash cache is `${XDG_CACHE_HOME:-~/.cache}/deduplicate/hash_cache.json`. It
can be large, so do not read it whole. A `hash_cache.json` in the project folder
is from an older version and is not used.

Conventions:

- Plain Ruby, standard library only, no Gemfile. It must run on Ruby 3.0 or
  later.
- Print a file name only through `Printable`.
- Compare a file byte by byte with the kept copy before each delete. Skip
  symbolic links.

This tool deletes files. Run it and its tests only in a container. `just test`
builds the image and runs them. The tests are RSpec, in `spec/`. They must never write
to the real cache, so set `XDG_CACHE_HOME` to a temporary folder.

Standard docs: `README.md` (what, install, run), `docs/seed.md` (orientation),
`docs/system/` (features, architecture, context) and `docs/record/journal/`
(one file per entry). Tasks are the GitHub issues of this project.
