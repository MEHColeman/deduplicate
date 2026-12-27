# Scope

What the tool does and does not do. [fact: README.md]

## In

- **SCOPE-1** (in) — Finding files with the same content in the folders a settings file lists. Serves: GOAL-1. [fact: docs/system/features/duplicate-removal/requirements.md REQ-F-1]
- **SCOPE-2** (in) — Deleting each duplicate after a comparison with the copy that is kept. Serves: GOAL-1. [fact: docs/system/features/duplicate-removal/requirements.md REQ-F-3]
- **SCOPE-3** (in) — A dry run that shows what would be deleted and deletes nothing. Serves: GOAL-1. [fact: docs/system/features/duplicate-removal/requirements.md REQ-F-4]
- **SCOPE-4** (in) — A private store of hashes, so that a later run reads fewer files. Serves: GOAL-1. [fact: docs/system/features/hash-cache/requirements.md REQ-F-7]

## Out

- **SCOPE-5** (out) — Similar files, such as two sizes of one photo. Only files with the same bytes match. [fact: README.md, "How it decides"]
- **SCOPE-6** (out) — A choice of which copy to keep. The first one found is kept. [fact: README.md]
- **SCOPE-7** (out) — Getting a deleted file back. The user's own backup does that. [judgement]
- **SCOPE-8** (out) — Two runs on the same files by two users or on two machines. The lock does not cover them. [fact: README.md, "One run at a time"]
- **SCOPE-9** (out) — A window, a web page or a service that runs all the time. [judgement]
- **SCOPE-10** (out) — Sale, or support for users. [judgement]
