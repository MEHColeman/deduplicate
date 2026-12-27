# Duplicate removal — acceptance

Each entry names the tests in `spec/` that check it.

## AC-10 — A possible second view of one file is kept (REQ-N-2)

- Checked by `spec/duplicate_file_cleaner_spec.rb`, "copies on two devices".

## AC-9 — Printed names are escaped (REQ-U-3)

- Checked by `spec/printable_spec.rb` and `spec/duplicate_file_cleaner_spec.rb`.

## AC-8 — Verbose output shows each file (REQ-U-2)

- Checked by running the tool with `--verbose` on two files in the check image. It printed a numbered line for each file.
- `spec/duplicate_file_cleaner_spec.rb`, "escapes control characters in every printed name", fails when the verbose lines disappear. The wording and the number in "Processing file N" are not tested.

## AC-7 — The run says what it did (REQ-U-1)

- Checked by `spec/deduplicate_spec.rb`: the dry run output and the usage refusals.

## AC-6 — Unreadable paths are reported and skipped (REQ-F-6)

- Checked by `spec/duplicate_file_cleaner_spec.rb`.

## AC-5 — Links and second names are safe (REQ-F-5)

- Checked by `spec/duplicate_file_cleaner_spec.rb` and `spec/deduplicate_spec.rb`.

## AC-4 — A dry run deletes nothing (REQ-F-4)

- Checked by `spec/deduplicate_spec.rb` and `spec/duplicate_file_cleaner_spec.rb`.

## AC-3 — A file is compared before it is deleted (REQ-F-3)

- Checked by `spec/duplicate_file_cleaner_spec.rb`, "rules that protect files".

## AC-2 — One copy of each content is kept (REQ-F-2)

- Checked by `spec/duplicate_file_cleaner_spec.rb`.

## AC-1 — A wrong settings file is refused (REQ-F-1)

- Checked by `spec/config_loader_spec.rb` and `spec/deduplicate_spec.rb`.
