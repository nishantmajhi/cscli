# cscli

Browse and fetch example programs from the terminal. The programs live in a
tree with one directory per language. `cscli` asks a cscli API three things:
which languages it has, which programs are in a language, and what is in a
program. `cscli serve` runs that API.

```sh
cscli serve &                                  # the API, on localhost:6300
cscli languages                                # c, c#, c++, fortran, ...
cscli programs php                             # factorial.php, ...
cscli view factorial.php > factorial.php       # an exact copy
```

This is one Haskell project, and it replaces two PHP projects:
[`cscli-api`](https://github.com/nishantmajhi/cscli-api) (the server) and
[`cscli`](https://github.com/nishantmajhi/cscli) (the client). See
[Coming from the PHP projects](#coming-from-the-php-projects) for what
changed.

## Installing

You need GHC 9.4 or later and cabal-install 3.8 or later
([GHCup](https://www.haskell.org/ghcup/) installs both).

```sh
cabal install exe:cscli
```

That builds one executable, `cscli`, and copies it to `~/.local/bin` (or
`~/.cabal/bin` on older cabal versions). The example programs are compiled
into it, so there is nothing else to install and nothing else to copy.

To uninstall, delete that one file:

```sh
rm "$(command -v cscli)"
```

### Shell completion and the man page

```sh
cscli --bash-completion-script "$(command -v cscli)" > ~/.local/share/bash-completion/completions/cscli
cscli --zsh-completion-script  "$(command -v cscli)"   # zsh
cscli --fish-completion-script "$(command -v cscli)"   # fish
man ./man/cscli.1
```

## Using it

`cscli --help` lists every command and option, and `cscli help COMMAND` (or
`cscli COMMAND --help`) explains one command, with examples.

```sh
cscli languages                     # the languages
cscli languages --json              # {"languages": [...]}

cscli programs php                  # the programs in one language
cscli programs 'c#' --json          # {"language": "c#", "programs": [...]}

cscli view factorial.php            # the source, to stdout (through a pager on a terminal)
cscli view factorial.php -o f.php   # or to a file
cscli view factorial.php -l python  # the python one, not the php one
cscli view factorial.php --json     # {"program", "language", "source"}

cscli serve                         # the API, with the built-in programs
cscli serve --root ./programs       # the API, from a directory
cscli serve --port 8080 --host 0.0.0.0
```

### Which `factorial.php`?

A program name on its own is looked for in every language, in alphabetical
order, and the first match is printed. If two languages both have a file of
that name, `--language` (`-l`) says which one you want. `--verbose` says
which language a program came from.

### Pointing it at a server

The client talks to `http://localhost:6300` unless told otherwise. A flag wins
over an environment variable, and an environment variable wins over the
default.

| Setting | Flag | Environment | Default |
| --- | --- | --- | --- |
| API URL | `--api-url URL` | `CSCLI_API_URL` | `http://localhost:6300` |
| Request timeout | `--timeout SECONDS` | `CSCLI_TIMEOUT` | `10` |
| Server port | `serve --port PORT` | `CSCLI_PORT` | `6300` |
| Server address | `serve --host HOST` | `CSCLI_HOST` | `localhost` |
| Server programs | `serve --root DIR` | `CSCLI_ROOT` | built in |
| Pager | | `CSCLI_PAGER`, then `PAGER` | `less -FIRX` |
| No colour | `--no-color` | `NO_COLOR`, `CSCLI_NO_COLOR` | colour on a terminal |

An environment variable that is empty counts as not set. Exception:
`CSCLI_PAGER=` (empty) means "no pager". A URL with a path works:
`http://host/cscli` asks for `http://host/cscli/languages`. `HTTPS_PROXY` and
`HTTP_PROXY` are respected.

## What it prints, and where

The interface follows the [Command Line Interface Guidelines](https://clig.dev).

- **The result goes to stdout. Everything else goes to stderr.** That covers
  errors, the "Saved to" confirmation, suggestions for what to run next, the
  progress line and `--verbose` detail. `cscli languages | wc -l` counts
  languages and nothing else.
- **Output is for a person on a terminal and for programs elsewhere.** On a
  terminal a list has a bold heading and indented names. When stdout is not a
  terminal it is one name per line, so `grep`, `while read` and `xargs` get
  exactly the names. `--plain` gives the piped form on a terminal too.
- **`--json` is for scripts**, and is the form to rely on if the output has to
  stay the same between versions. Names that are not valid UTF-8 come through
  as U+FFFD.
- **`view` prints the source byte for byte.** Nothing is added, not even a
  final newline, so `cscli view x > x` is an exact copy. `--output` writes
  the same bytes, and writes them atomically: an interrupted run leaves the
  old file or the new one, never half a file.
- **On a terminal, `view` pages long sources**, with `less -FIRX` unless
  `CSCLI_PAGER` or `PAGER` says otherwise. `-FIRX` does not page anything that
  fits on one screen. `--no-pager` turns paging off. Piped, it never pages.
- **Colour only on a terminal**, and only to mark errors and headings. It is
  checked separately for stdout and stderr, and turned off by `NO_COLOR`,
  `CSCLI_NO_COLOR`, `TERM=dumb` or `--no-color`.
- **`-q` hides the chatter, not the answer.** You still get the source, the
  list or the JSON, and you still get errors. What goes is the confirmation,
  the notes and the suggestions.
- **Nothing is overwritten without asking.** If `view --output` would replace
  a file, it asks when there is a terminal to ask on. Without one, or with
  `--no-input`, it stops and tells you to pass `--force`. It checks before
  fetching anything.
- **Errors say what to do next.** If a language or program name is close to
  one that exists, the error suggests it. A connection failure says which URL
  it tried and how to point it somewhere else. Mistyped commands get a
  suggestion, but are never run. There are no abbreviations, so a script that
  works today will keep working when a command is added.
- **A slow request says what it is waiting for** after a quarter of a second,
  on a terminal, and the line is erased when the answer comes. Every request
  gives up after `--timeout` seconds.
- **Ctrl-C stops it at once**, with exit status 130.

### Exit status

| | |
| --- | --- |
| `0` | it worked |
| `1` | it failed: the server reported an error, a file could not be written, an overwrite was refused |
| `2` | the command line was wrong: an unknown command or option, a missing argument, an unusable URL, port or timeout |
| `3` | no such language or program |
| `4` | the API could not be reached, or did not answer in time |
| `130` | interrupted with Ctrl-C |

## The API

`cscli serve` answers these:

```
GET /                              a one-line greeting
GET /api                           the endpoint reference, as text
GET /languages                     the languages, one per directory
GET /list/{language}               the programs in a language
GET /view/{program}                a program, looked for in every language
GET /view/{language}/{program}     a program in a named language
```

Names are percent-decoded, so `c#` and `c++` are sent as `c%23` and
`c%2B%2B`. A `+` is a plus sign, not a space. Every successful `/view` has
an `X-Cscli-Language` header naming the language it came from.

The default is plain text, so `curl` and a browser both show something
readable. Send `Accept: application/json` to get the same data as JSON:

```sh
curl localhost:6300/languages
curl -H 'Accept: application/json' localhost:6300/languages
```

The same applies to errors. In text an error is the message and then a line
saying what to try instead. In JSON it is `{"error": ..., "hint": ...}`.

| | |
| --- | --- |
| `200` | here it is |
| `304` | you already have this (see below) |
| `400` | something is missing: `/list` with no language |
| `404` | no such route, language or program |
| `405` | a method other than `GET` or `HEAD` |
| `413` | the program exists but is over 1 MiB |
| `500` | the program is listed but could not be read |

Each successful response has an `ETag` (the SHA-256 of the body) and
`Cache-Control: public, max-age=300`. If you send the tag back as
`If-None-Match` and the answer has not changed, you get a `304` with no
body. Error responses have no `ETag`.

### The programs

`programs/` holds example programs for the BSc CSIT syllabus (Tribhuvan
University, 2079). Every file begins with a comment naming its course and
unit and giving the command that builds and runs it. Where a folder holds
programs for several courses, a prefix tells them apart:

| Folder | Courses (file prefix) |
| --- | --- |
| `c` | C Programming (no prefix), Data Structures and Algorithms (`ds_`), Design and Analysis of Algorithms (`dsa_`), Operating Systems (`os_`), Computer Networks (`cn_`), Real Time Systems (`rts_`), Embedded Systems (`emb_`), Compiler Design (`cd_`) |
| `c++` | Object Oriented Programming (`oop_`), Computer Architecture (`ca_`), Computer Graphics with OpenGL (`cg_`) |
| `fortran` | Numerical Method |
| `vhdl` | Digital Logic (`dl_`), Computer Architecture (`ca_`), Digital System Design (`dsd_`), Computer Hardware Design (`chd_`) |
| `assembly-8085`, `assembly-8086` | Microprocessor |
| `assembly-8051` | Microprocessor Based Design; Embedded Systems (`emb_`) |
| `perl` | Theory of Computation (`toc_`) |
| `lex`, `yacc` | Compiler Design (`cd_`); a `.l` and a `.y` with the same name go together |
| `prolog` | Artificial Intelligence (`ai_`), Applied Logic (`logic_`), Decision Support System and Expert System (`dss_`) |
| `lisp` | Artificial Intelligence (`ai_`), Cognitive Science (`cog_`) |
| `sql` | Database Management System (`dbms_`), Advanced Database (`adb_`), Database Administration (`dba_`, mostly Oracle), Distributed and Object Oriented Database (`dood_`), Data Warehousing (`dw_`); each header names the dialect |
| `shell` | Operating Systems (`os_`), Computer Networks (`cn_`), Network and System Administration (`nsa_`) |
| `matlab` | Image Processing (`ip_`), Wireless Networking (`wn_`); every file runs in GNU Octave |
| `r` | Statistics I (`stat1_`), Statistics II (`stat2_`) |
| `html`, `css`, `javascript`, `php` | Web Technology (`wt_`), E-Commerce (`ec_`); serve them with `php -S localhost:8000` run from `programs/`, since pages link across folders |
| `xml` | Web Technology (`wt_`): XML, DTD, XSD, XSLT and XQuery (`.xq`); Mobile Application Development (`android_`): layouts, menus, styles and the manifest |
| `java` | Advanced Java Programming (`aj_`), Design and Analysis of Algorithms (`daa_`), Distributed Networking (`dn_`), Mobile Application Development (`android_`, each Activity with a layout of the same stem in `xml`) |
| `jsp` | Advanced Java Programming (`aj_`); a JSP shares its servlet's name stem |
| `python` | Cryptography (`crypto_`), Simulation and Modeling (`sim_`), Neural Networks (`nn_`), Automation and Robotics (`robot_`), Information Retrieval (`ir_`), Data Warehousing and Data Mining (`dm_`), Network Security (`netsec_`), Multimedia Computing (`mm_`), Cognitive Science (`cog_`), Cloud Computing (`cloud_`), GIS (`gis_`), Wireless Networking protocols (`wn_`); standard library only |
| `c#`, `razor` | NET Centric Computing (`nc_`; a `.cshtml` view shares its controller's name stem), Game Technology (`game_`: Unity scripts and plain console programs) |

The other folders are still being filled in.

### Adding a language or a program

Make a directory under `programs/` and put files in it. That is the whole
mechanism: there is no registry. The directory name is the language name.
Files and directories whose names begin with a dot are never listed.

The built-in copy is taken when the executable is compiled, so rebuild after
changing `programs/`. Or serve the directory directly while you work on it:
`cscli serve --root programs` picks up changes without a restart. A file
with an extension that `extra-source-files` in `cscli.cabal` does not list
yet still works in a checkout, but is left out of `cabal sdist`, so add the
extension there.

When the only change is new files under `programs/`, cabal (3.16 at least)
may answer "Up to date" and keep the old copy. Remove its build cache for
the package and build again; the embedding module is then recompiled:

```
rm -r dist-newstyle/build/*/*/cscli-*/cache/build
cabal build all
```

### The one rule worth knowing

The server never builds a filesystem path from a name the caller supplied.
It looks the name up in a directory listing it read itself, and if the name
is there, it builds the path from the listing's own entry. There is no check
for `..`, no canonicalisation and no list of forbidden characters. Those all
try to describe the set of bad names, and the set of good names is a few
directory reads away. That is why decoding `%23` is safe, and why `/list/..`,
`/view/..%2F..%2Fsecret` and a NUL byte in a name are all ordinary 404s.

Do not put `programs/` behind a web server that serves files statically.
`programs/php/factorial.php` is meant to be read, but a PHP-enabled server
would run it.

## How it is put together

```
app/Main.hs                     calls Cscli.Cli.main
src/Cscli/Name.hs               names as bytes, and turning them into text
src/Cscli/Catalog.hs            the program tree: on disk or in memory, and the rule above
src/Cscli/Catalog/Builtin.hs    programs/, compiled into the executable
src/Cscli/Api/Router.hs         a request path -> decoded segments
src/Cscli/Api/Response.hs       responses as values; text and JSON bodies
src/Cscli/Api/Dispatch.hs       the route table: a request -> a response, plus caching
src/Cscli/Api/Server.hs         the route table as a WAI application, served by Warp
src/Cscli/Client.hs             the HTTP calls the commands make
src/Cscli/Cli/Options.hs        commands, flags and help text (optparse-applicative)
src/Cscli/Cli/Terminal.hs       stdout vs stderr, TTYs, colour, --quiet, prompts, pager, progress
src/Cscli/Cli/Commands.hs       what each command does
src/Cscli/Cli.hs                arguments in, exit code out
programs/                       the programs being served
man/cscli.1                     the man page
test/                           the suite
```

`dispatch` takes a catalog and a request and returns a response. It does not
read a socket or print anything. `runCli` takes a `Terminal` record (the three
streams, whether each is a TTY, and the environment) and returns an exit code.
Because of those two boundaries, the suite can test every route and every
terminal case without a real terminal.

## Tests

```sh
cabal test
```

126 tests, in about two seconds:

| | |
| --- | --- |
| `CatalogSpec` | listings, refusals, traversal names, the size limit, the built-in tree against `programs/` |
| `RouterSpec` | paths to segments, percent-decoding, `+`, `%2F` |
| `DispatchSpec` | every route and status code against a fixture tree, JSON, ETags and 304s |
| `ServerSpec` | the same over a real socket against the built-in programs, plus `HEAD` and `405` |
| `ClientSpec` | every request the client makes, and every way one can fail |
| `CliSpec` | each command in-process, with terminals that are and are not TTYs: colour, `--plain`, `--json`, `-q`, prompts, `--force`, `--no-input`, exit codes, help |
| `ExecutableSpec` | the built `cscli` as real processes: `serve` in one, the client in others, Ctrl-C included |

## Coming from the PHP projects

The HTTP API behaves the same. The routes, status codes, messages, headers,
caching and content negotiation are unchanged. The one addition is that
methods other than `GET` and `HEAD` now get a `405`. Any client of the old
API works against `cscli serve`, and the new client works against the old
API.

The command-line client changed where clig.dev asked it to. The details are
in [CHANGELOG.md](CHANGELOG.md). In short:

| PHP `cscli` | Haskell `cscli` |
| --- | --- |
| `php -S localhost:6300 index.php` in `cscli-api` | `cscli serve` |
| PHP 8.2 and Composer | one executable |
| lists always had a heading | heading on a terminal, one name per line when piped (`--plain` forces the latter) |
| `[OK] Saved to x` on stdout | `Saved x (lang) to x.` on stderr |
| `-n` / `--no-interaction` | `--no-input` (`-n` conventionally means dry run) |
| `-q` implied "do not overwrite" | `-q` only hides chatter; overwriting needs a terminal to ask on, or `--force` |
| no way to overwrite from a script | `-f` / `--force` |
| `--silent` | removed: use `-q` with `2>/dev/null` |
| `-v`, `-vv`, `-vvv` | `--verbose` (`-v` is ambiguous between verbose and version) |
| `--ansi` / `--no-ansi` | colour follows the terminal; `--no-color`, `NO_COLOR` |
| exit 1 for every failure | 1, 2, 3, 4 and 130, as above |
| `cscli` alone listed the commands, exit 0 | short help on stderr, exit 2 |
| | `--api-url`, `--timeout`, `--plain`, `--no-pager`, `view --json`, `-o -` |
| | suggestions for mistyped names |

The example programs moved from `cscli-api/src/` to `programs/`, unchanged,
and many more were added (see [The programs](#the-programs)).

## Licence

Free for personal, non-commercial use. You may use, study and modify this
software for yourself, but you may not use it commercially, and you may not
share or publish it, in its original form or modified. See [LICENSE](LICENSE)
for the full terms.
