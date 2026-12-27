# Hash cache — acceptance

Each entry names the tests in `spec/` that check it.

## AC-15 — A bad cache file is replaced (REQ-N-4)

- Checked by `spec/cache_manager_spec.rb` and `spec/deduplicate_spec.rb`.

## AC-14 — The cache is private (REQ-N-3)

- Checked by `spec/deduplicate_spec.rb`, "the cache folder", and `spec/cache_manager_spec.rb`.

## AC-13 — An unsafe cache folder is refused (REQ-F-9)

- Checked by `spec/deduplicate_spec.rb`, "the cache folder". The case of another user's folder runs only as root. The check service does not run as root, so it skips the case. `just test` on a person's computer runs as root in the container, so the case runs there.

## AC-12 — A second run is refused (REQ-F-8)

- Checked by `spec/deduplicate_spec.rb`, "the lock".

## AC-11 — A cached hash is used only for an unchanged file (REQ-F-7)

- Checked by `spec/duplicate_file_cleaner_spec.rb`, "the cache".
