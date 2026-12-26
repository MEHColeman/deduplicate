# deduplicate

Ruby command-line tool that finds and deletes duplicate files across a set of
folders. The folders are listed in a YAML settings file. Of each set of
identical files, the first one found is kept. Supports `--dry-run` and
`--verbose`.

## Install

Requires Ruby 3.0 or later. It uses the standard library only, so there is no
Gemfile.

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
- Do not list one network share through two mounts. The system can show its
  files as different files, and the tool cannot tell.
- A file that cannot be read is reported and skipped.
- Control characters in file names are printed in escaped form.

## Cache

Hashes are kept in `${XDG_CACHE_HOME:-~/.cache}/deduplicate/hash_cache.json`,
so later runs are faster. A cached hash is used only while the size,
modification time, inode and device of the file are the same.

Older versions kept `hash_cache.json` in the current folder. That file is no
longer read or changed, so the first run with this version reads files again.

The cache folder is private to you. The tool stops with a message if the folder
is a link, belongs to another user, or can be written by others.

## Tests

The tests delete files, so run them in a container. This command copies the
project into the container and changes nothing outside it:

```sh
podman run --rm -v "$PWD:/src:ro" docker.io/library/ruby:3.4-slim sh -c \
  'cp -r /src /tmp/work && cd /tmp/work && gem install rspec && rspec'
```
