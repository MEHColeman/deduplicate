# Business environment

The drivers are why the goal exists. The goal in `docs/backlog/goals.md` names the ones it answers. [fact: docs/backlog/goals.md]

## Motivations

- **DRV-1** — Copies of the same file take up disk space in more than one folder. [judgement]
- **DRV-2** — A tool that deletes files can lose data when it makes a wrong match, so people need to see what it will do first. [fact: docs/system/context.md]

## Factors outside the project

- **DRV-3** — Some network, merged and FUSE file systems show one file as two, or round its times. The tool cannot detect every case. [fact: README.md, "Two mounts of the same files"]
- **DRV-4** — The tool needs Ruby on the computer it runs on. It needs no other package. [fact: README.md, "Install"]
- **DRV-5** — File names can hold characters that act on a terminal, so a name is not safe to print as it is. [fact: lib/printable.rb]

## Rules that bind it

- The tests delete files, so they run only in a container. [fact: README.md, "Tests"]
- Each pushed commit is checked with `just check`. [fact: docs/seed.md]
