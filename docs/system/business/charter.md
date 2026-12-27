# Charter

## Purpose

deduplicate finds files with the same content in a set of folders, keeps one of each and deletes the others. [fact: README.md]

## The problem

- Copies of the same file collect in several folders and take up disk space. [judgement]
- Finding them by hand is slow, because two copies can have different names. [judgement]
- A wrong match deletes a file that has no other copy. [fact: docs/system/context.md]

## Who it is for

- A person who runs it from a command line on their own files. [fact: docs/system/context.md]

## Motivation

- One copy of each file is enough on the disks that hold these folders. [judgement]
- A tool that deletes files must be safe before it is quick. [judgement]

## Constraints

- It uses Ruby 3.0 or later and the standard library only. [fact: README.md]
- It deletes a file at once. It keeps no copy and has no undo. [fact: lib/duplicate_file_cleaner.rb]
- It cannot always tell one file seen through two mounts from two copies. [fact: README.md, "Two mounts of the same files"]
- The repository is public, so nothing private goes in it. [fact: docs/seed.md]

## How success is measured

- Each requirement marked `must` has an acceptance entry, and `just check` passes on the default branch. [fact: docs/backlog/goals.md GOAL-1]
- No run deletes the only copy of a file, except in the cases the README warns about. [judgement]
