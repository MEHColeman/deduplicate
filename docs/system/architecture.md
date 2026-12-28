# deduplicate — architecture

One Ruby program, run from a command line. It has no server and no database.

## Context

```mermaid
C4Context
    title deduplicate — who uses it
    Person(user, "User", "Runs the tool")
    System(tool, "deduplicate", "Deletes duplicate files")
    System_Ext(files, "File system", "The listed folders")
    Rel(user, tool, "Runs, with a settings file")
    Rel(tool, files, "Reads files and deletes duplicates")
```

## Containers

```mermaid
C4Container
    title deduplicate — its parts
    Person(user, "User")
    System_Boundary(tool, "deduplicate") {
        Container(program, "Program", "Ruby", "One run at a time")
        ContainerDb(cache, "Hash cache", "JSON file", "Hashes of files already read")
    }
    System_Ext(files, "File system", "The listed folders")
    Rel(user, program, "Runs")
    Rel(program, cache, "Reads and writes")
    Rel(program, files, "Reads files and deletes duplicates")
```

## Components

| File | Job | Uses |
|---|---|---|
| `deduplicate` | Parses the arguments and starts a run | `ConfigLoader`, `CacheFolder`, `CacheManager`, `DuplicateFileCleaner` |
| `lib/config_loader.rb` | Reads the settings file and refuses a wrong shape | `Printable` |
| `lib/cache_folder.rb` | Finds the private cache folder and holds the lock | `Printable` |
| `lib/cache_manager.rb` | Reads and writes the hash cache | `Printable` |
| `lib/duplicate_file_cleaner.rb` | Walks the folders, compares and deletes | `CacheManager`, `RegularFile`, `Printable` |
| `lib/regular_file.rb` | Opens regular files without following links | |
| `lib/printable.rb` | Escapes names and messages before printing | |

## Deployment view

Everything runs on the user's computer. Nothing listens on a port, and nothing
runs between two runs.

| Part | Where it runs | What starts it |
|---|---|---|
| The program | The user's computer, from a clone of the repository, with Ruby 3.0 or later | The user, from a command line |
| The hash cache and the lock | `${XDG_CACHE_HOME:-~/.cache}/deduplicate/` on the same computer | The program makes them |
| The folders it scans | Any mounted disk or network share | The settings file names them |
| The checks | A container built from `containers/check/Containerfile` | `just test`, or a pushed commit |

## Data flow

1. The settings file gives the list of folders.
2. The program takes the lock in the cache folder.
3. Each regular file is looked at in turn. Only a file whose size another file
   has is hashed. The hash comes from the cache or from the file.
4. A file whose hash matches a kept file is compared with it byte by byte, then
   deleted.
5. The cache is saved.
