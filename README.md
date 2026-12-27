# deduplicate

Ruby command-line tool that finds and deletes duplicate files across a set of
folders. The folders are listed in a YAML settings file. Of each set of
identical files, the first one found is kept. Supports `--dry-run` and
`--verbose`.

## Install

Requires Ruby 3.0 or later. It uses the standard library only, so there is no
Gemfile.

**Stack:** Ruby — the technology registry's option 1.

## Run

Write a YAML file that lists the folders to scan:

```yaml
directories:
  - /srv/example/photos
  - /srv/example/videos
```

Every entry must be a string. Put quotes around a name that is only digits.
Then run:

```sh
./deduplicate [--dry-run] [--verbose] settings.yaml
```

Start with `--dry-run`. It prints what would be deleted and deletes nothing.

## How it decides

- Files are compared only with files of the same size, by SHA-512 hash.
- Before each delete, the file is compared byte by byte with the copy that is
  kept. It stays if the two differ. A dry run makes the same comparison.
- Symbolic links inside the folders are skipped. A listed folder can itself be
  a link to a folder.
- Two names for one file are not duplicates of each other. This covers hard
  links and a folder that is listed twice.
- A file or folder that cannot be read is reported and skipped. The run goes on
  with the rest.
- Control characters and invisible characters in file names are printed in
  escaped form.

## Two mounts of the same files

Do not list two mounts of the same files. Examples are a network share mounted
twice, or a merged view (overlayfs, mergerfs, bindfs) and a folder that is part
of it. The system can show one file there as two files on two devices.

The tool keeps both when the devices differ and the change time and modification
time are exactly the same. It then prints that they may be the same file through
two mounts. A real copy has its own change time, so it is still deleted.

The tool cannot detect every case. Some network and FUSE file systems round the
times or make them up. The two times can then differ, and the only copy can be
deleted.

## One run at a time

A run holds a lock in the cache folder. A second run stops with a message, also
when it is a dry run. Two runs at once could each delete the copy that the other
one keeps.

The lock does not cover runs by two users, runs on two machines, or runs with
different values of `XDG_CACHE_HOME`. Do not start those on the same files at
the same time.

## Cache

Hashes are kept in `${XDG_CACHE_HOME:-~/.cache}/deduplicate/hash_cache.json`,
so later runs are faster. A cached hash is used only while the size,
modification time, inode and device of the file are the same.

Older versions kept `hash_cache.json` in the current folder. That file is no
longer read or changed, so the first run with this version reads files again.

The cache folder is private to you. The tool stops with a message if the folder
is a link, belongs to another user, or can be written by others.

## Tests

The tests delete files, so they run in a container. This builds the image from
`containers/check/Containerfile` and runs the tests in a copy of the project:

```sh
just test
```

`just check` also runs the acceptance features. It needs `cucumber` on the path
or a development image, so it is mainly for the check of each pushed commit.
