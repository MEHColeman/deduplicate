# Hash cache — design

## Decisions

- **DES-7 — The cache is `deduplicate/hash_cache.json` under `XDG_CACHE_HOME`, or under `~/.cache`.** A relative `XDG_CACHE_HOME` is ignored, as the XDG standard asks. The alternative, a file in the current folder, depends on where the tool is started. Serves: REQ-F-7.
- **DES-8 — The lock does not wait.** A second run is told that one is in progress. Serves: REQ-F-8.
- **DES-9 — A large cache is saved less often.** Each save writes the whole cache. Serves: REQ-F-7.
- **DES-10 — A save writes a temporary file and renames it.** The old cache stays whole if the run is stopped while writing. Serves: REQ-N-4.

## Superseded decisions

None.
