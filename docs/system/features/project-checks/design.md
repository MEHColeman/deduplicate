# Project checks — design

## Decisions

- **DES-11 — The tests run in the image of `containers/check/Containerfile`.** It holds Ruby, `just`, RSpec and Cucumber, so the check needs no network. The alternative, running the tests on the computer itself, is refused because they delete files. Serves: REQ-F-10.

## Superseded decisions

None.
