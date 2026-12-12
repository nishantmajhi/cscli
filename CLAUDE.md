# cscli

A Haskell CLI and HTTP server (`cscli serve`, `languages`, `programs`,
`view`) that serves the example programs under `programs/`. The CLI follows
https://clig.dev/. README.md documents the design; keep it and CHANGELOG.md
up to date.

Work in progress: filling `programs/` with programs for the BSc CSIT
syllabus. **Before doing anything on that, read `docs/handoff/HANDOFF.md`**:
it says what is done, what remains, how the owner wants it run (one
sub-agent at a time, smallest group first, a zip after each group) and how to
integrate a group.

Rules that matter:

- `programs/<language>/<file>`: flat folders, no hidden files, text only,
  under 1 MiB. Never edit the owner's original programs.
- Every file extension under `programs/` must be listed in
  `extra-source-files` in `cscli.cabal`.
- `cabal build all && cabal test` must pass before every commit.
