# Changelog

## Unreleased

- `programs/` has example programs for the BSc CSIT syllabus: about 2,170
  files in 26 language folders, among them the new folders assembly-8051,
  assembly-8085, assembly-8086, css, html, jsp, lex, lisp, matlab, perl, r, razor,
  shell, sql, vhdl, xml and yacc. Each file names its course and unit and
  says how to build and run it. The `sql` folder covers five database
  courses in SQLite, PostgreSQL and Oracle SQL; `prolog` and the new `lisp`
  folder cover AI, Applied Logic, Expert Systems and Cognitive Science. `matlab`
  covers Image Processing and Wireless Networking (all run in GNU Octave), and
  `r` covers Statistics I and II. `html`, `css`, `javascript`, `php` and `xml`
  cover Web Technology, and the PHP folder has a small E-Commerce store with a
  clearly simulated payment gateway; PHP database examples use SQLite through
  PDO so they run without a MySQL server. `c#` and `razor` cover NET Centric
  Computing (built with the dotnet SDK) and Game Technology (Unity scripts and
  engine-independent console programs). `java`, `jsp` and the `android_`
  files in `xml` cover Advanced Java (Swing, JDBC, networking, servlets, JSP,
  RMI), algorithms, Distributed Networking and Android. `python` covers
  Cryptography, Simulation and Modeling, Neural Networks, Automation and
  Robotics, Information Retrieval, Data Mining, Network Security, Multimedia
  Computing, Cognitive Science, Cloud Computing, GIS and Wireless Networking
  (DSDV, AODV and other protocols), in the standard library only.
- The original `factorial.*` programs (c, c++, c#, fortran, java,
  javascript, php, prolog, python) now follow the house style of the other
  programs: a header naming the course and unit, with build and run lines.
  `factorial.php` also works from the command line (`php factorial.php 5`),
  and `factorial.pl` runs with `swipl -q -g main -t halt factorial.pl`.
- `cabal sdist` includes every program, whatever its extension.
- On Windows, `cscli serve` on a port that is already in use now fails with
  the "Pick another with --port" error. Before, it started anyway and shared
  the port with the other server, because Warp's `SO_REUSEADDR` allows that
  on Windows; the socket now uses `SO_EXCLUSIVEADDRUSE` there.
- On Windows, `view --output` into a directory that does not exist says so,
  instead of "invalid argument".
- On Windows, `--version`, help and error messages end lines in LF, like the
  rest of the output, instead of CRLF.
- The embedding module is recompiled whenever cabal builds the library, so a
  program added under `programs/` is not missed once a build runs. cabal can
  still skip the build when files were only added; README.md says how to
  force it.

## 2.0.0 - 2026-12-05

One Haskell project and one executable: `cscli serve` runs the API, and the
other commands are its client.

### The server (`cscli serve`)

- The routes: `/`, `/api`, `/languages`, `/list/{language}`, `/view/{program}`,
  `/view/{language}/{program}`.
- An error message and a hint for every failure, and welcome and reference
  texts.
- Plain text by default and JSON for `Accept: application/json`.
- `X-Cscli-Language`, `ETag` (the SHA-256 of the body), `Cache-Control:
  public, max-age=300`, and `If-None-Match` with weak comparison, lists and
  `*`.
- Percent-decoding after the split, and `+` read as a plus sign.
- The allowlist rule: no path is built from a caller's name.
- A 1 MiB limit, checked before reading, and dotfiles never listed.
- `--port`, `--host` and `--root`, or `CSCLI_PORT`, `CSCLI_HOST` and
  `CSCLI_ROOT`.
- The example programs are compiled into the executable. `--root DIR` serves
  a directory instead, and picks up changes without a restart.
- Methods other than `GET` and `HEAD` get `405 Method Not Allowed` with an
  `Allow` header.
- Responses carry `Content-Length`.
- `--verbose` logs one line per request to stderr.

### The client (`cscli`)

Following [clig.dev](https://clig.dev):

- On a terminal, `languages` and `programs` print a bold heading and indented
  names. When stdout is not a terminal they print one name per line, with no
  heading. `--plain` forces that form on a terminal. `--json` prints JSON.
- Confirmations ("Saved ..."), notes ("No programs found ...") and
  next-step suggestions go to stderr, not stdout.
- `--no-input` never prompts. `-f` / `--force` overwrites without asking.
  Without a terminal to ask on, an existing file is refused with a message
  pointing at `--force`. `-q` hides the chatter on stderr.
- `--verbose`, `--no-color` and `--version`. `NO_COLOR`, `CSCLI_NO_COLOR` and
  `TERM=dumb` turn colour off.
- Exit status: 2 for usage errors, 3 for an unknown language or program, 4
  when the API cannot be reached or times out, 130 for Ctrl-C. 1 for
  everything else.
- A bare `cscli` prints short help on stderr and exits 2.
- `--api-url` (over `CSCLI_API_URL`, where an empty value means the default),
  `--timeout` / `CSCLI_TIMEOUT`, `view --json`, `view -o -` for stdout,
  `view --no-pager`.
- `view` pages through `CSCLI_PAGER`, `PAGER` or `less -FIRX` when stdout is
  a terminal. Piped or redirected, it is the program byte for byte.
- `view -l` / `--language` picks the language, where an empty value means
  none. Names that are only dots are sent encoded.
- `view --output` writes atomically, through a temporary file and a rename.
- Errors go to stderr. Errors for an unknown language or program suggest close
  names. A mistyped command suggests the right one.
- A request that takes more than a quarter of a second shows a progress line
  on a terminal.
- Global flags work before or after the command.
- `cscli help COMMAND` works as well as `cscli COMMAND --help`. Shell
  completion comes from `--bash-completion-script`,
  `--zsh-completion-script` and `--fish-completion-script`.
- There is a man page in `man/cscli.1`.
