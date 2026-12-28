# Test results

No test was run for this table. No check result is recorded for the tip of `master` when this was written, commit `2bc8366`. So no entry says pass.

16 entries: 0 pass, 0 fail, 16 not run, and 0 with no automatic check. The tests named are those each acceptance entry names. `just test` runs the specs and `just features` runs the feature file.

| Result | Entry | Checked by |
|---|---|---|
| not run | AC-1 | `spec/config_loader_spec.rb`, `spec/deduplicate_spec.rb` |
| not run | AC-2 | `spec/duplicate_file_cleaner_spec.rb` |
| not run | AC-3 | `spec/duplicate_file_cleaner_spec.rb`, "rules that protect files" |
| not run | AC-4 | `spec/deduplicate_spec.rb`, `spec/duplicate_file_cleaner_spec.rb` |
| not run | AC-5 | `spec/duplicate_file_cleaner_spec.rb`, `spec/deduplicate_spec.rb` |
| not run | AC-6 | `spec/duplicate_file_cleaner_spec.rb` |
| not run | AC-7 | `spec/deduplicate_spec.rb` |
| not run | AC-8 | `spec/duplicate_file_cleaner_spec.rb`, in part. The wording and the file number have no automatic check |
| not run | AC-9 | `spec/printable_spec.rb`, `spec/duplicate_file_cleaner_spec.rb` |
| not run | AC-10 | `spec/duplicate_file_cleaner_spec.rb`, "copies on two devices" |
| not run | AC-11 | `spec/duplicate_file_cleaner_spec.rb`, "the cache" |
| not run | AC-12 | `spec/deduplicate_spec.rb`, "the lock" |
| not run | AC-13 | `spec/deduplicate_spec.rb`, "the cache folder". One case runs only as root |
| not run | AC-14 | `spec/deduplicate_spec.rb`, `spec/cache_manager_spec.rb` |
| not run | AC-15 | `spec/cache_manager_spec.rb`, `spec/deduplicate_spec.rb` |
| not run | AC-16 | `features/documents.feature` for the links. `just check` itself is the command |
