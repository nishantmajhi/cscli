# Handoff: finishing the BSc CSIT programs

This file lets a new Claude session (or a person) pick up the work where the
last session stopped. Read it all before starting.

## What the project owner asked for

1. Migrate the PHP projects `cscli-api` (server) and `cscli` (client) into
   one Haskell project named cscli, with a terminal UI that follows
   <https://clig.dev/>. **Done** (see README.md and CHANGELOG.md).
2. Using the BSc CSIT syllabus 2079 (`BSc-CSIT-Syllabus-2079.pdf` here, text
   in `syllabus.txt`, lab sections only in `syllabus-labs.txt`), "write all
   the possible programs that a student might need to see when following the
   syllabus", one folder per language under `programs/`, creating folders as
   needed. Cover all languages and all possible programs. Where the syllabus
   offers a choice such as "C or Fortran" for Numerical Method, choose the
   language that does **not** already have its own course (so Fortran, not
   C). **Done**: see the status table below.

How the owner wants the work run:

- One sub-agent per language group, each given `brief.md` plus its own
  assignment from `assignments/`, and the integrator combines their work.
- **Only one sub-agent at a time** (usage limits cut off parallel agents).
- Do the remaining group with the **least work first**, so a usage limit is
  less likely to stop a group half-way.
- After each group: integrate (below), then give the owner a zip of the
  project and short instructions.

## Status

| Group | Folders | State |
| --- | --- | --- |
| c-core | `c` (no prefix, `ds_`, `dsa_`) | done |
| c-systems | `c` (`os_`, `cn_`, `rts_`, `emb_`), `shell` | done |
| cpp | `c++` (`oop_`, `ca_`, `cg_`) | done |
| fortran | `fortran` | done |
| assembly | `assembly-8085`, `assembly-8086`, `assembly-8051` | done (8086 never assembled: no MASM/TASM/DOS here) |
| vhdl | `vhdl` (`dl_`, `ca_`, `dsd_`, `chd_`) | done |
| toc-compiler | `perl` (`toc_`), `lex`, `yacc`, `c` (`cd_`) | done |
| sql | `sql` (`dbms_`, `adb_`, `dba_`, `dood_`, `dw_`) | done |
| prolog-lisp | `prolog` (`ai_`, `logic_`, `dss_`), `lisp` (`ai_`, `cog_`) | done |
| matlab-r | `matlab` (`ip_`, `wn_`), `r` (`stat1_`, `stat2_`) | done (63 `ip_`, 25 `wn_`, 33 `stat1_`, 43 `stat2_`; all run in Octave 11.3 / R 4.6) |
| web | `html`, `css`, `javascript`, `php`, `xml` (`wt_` only) | done (40 html, 12 css, 14 js, 62 php, 12 xml; `.xq` added to the cabal file; only `wt_db_mysqli.php` and the XQuery file could not run here) |
| csharp | `c#` (`nc_`, `game_`), `razor` | done (69 `nc_`, 46 `game_`, 16 razor; built with dotnet SDK 10 for .NET 6+; the 30 Unity scripts were only type-checked against a stand-in API) |
| java | `java` (`aj_`, `daa_`, `dn_`, `android_`), `jsp`, `xml` (`android_` only) | done (68 `aj_`, 51 `daa_`, 25 `dn_`, 35 `android_`, 13 jsp, 41 `android_` xml; Advanced Java is CSC409; servlets/JSP run on a scratch Tomcat 8.5; Android compiled, not run; `.jsp` added to the cabal file) |
| python | `python` (`crypto_`, `sim_`, `nn_`, `robot_`, `ir_`, `dm_`, `netsec_`, `mm_`, `cog_`, `cloud_`, `gis_`, `wn_`) | done in three runs (63 `crypto_`, 36 `sim_`, 24 `nn_`, 35 `robot_`, 37 `ir_` (CSC413), 39 `dm_` (CSC410), 32 `netsec_` (CSC416), 33 `mm_` (CSC330), 25 `cog_` (CSC385), 22 `cloud_` (CSC481), 30 `gis_` (CSC482), 19 `wn_` (CSC331)); standard library only |

All groups are done. A header line 2 containing "coding:" is read by Python
as an encoding declaration, so python headers avoid that word there.

The partial folders were written before a usage limit stopped their agents
and have **not been reviewed**. The agent that finishes a group must first
check what is already there (`ls`, read headers, compile/run) and fix or
complete it, never duplicate it.

## How to run a group

Give a general-purpose sub-agent this prompt, with the group's file:

> Your agent name is `<group>`. Read `docs/handoff/brief.md` and follow it
> exactly, then read your assignment in `docs/handoff/assignments/<group>.md`.
> Use `<scratch>` = a scratch directory outside the repository. Some of your
> folders already have files from an earlier run that was cut off: check
> with ls what exists, verify and fix it, then complete the rest. You are the
> only agent running. Work efficiently, verify everything you can, leave no
> build artefacts in `programs/`, and finish with the report the brief asks for.

The assignment files are the original prompts. Some course codes in them
were wrong; the headers must use the codes from the syllabus (agents found
CSC417 Digital System Design, CSC414 Database Administration, CSC410 Data
Warehousing and Data Mining). Check every code against `syllabus.txt`.

## Toolchains

Install what the group needs before starting it (Ubuntu/Debian names):

```
apt-get install -y ghc cabal-install zlib1g-dev        # the project itself
apt-get install -y octave r-base-core                   # matlab-r
apt-get install -y php-cli nodejs libxml2-utils         # web (xmllint for XML)
apt-get install -y mono-mcs                             # csharp (or dotnet-sdk)
apt-get install -y default-jdk                          # java
apt-get install -y python3                              # python
```

On the owner's Windows machine (no admin rights for installers), R 4.6.2 is
installed per-user in `C:\Users\Admin\tools\R` and Octave 11.3 unzipped in
`C:\Users\Admin\tools\octave` (`mingw64\bin\octave-cli.exe`). Octave 11.3
could not call functions defined at the end of a script, so the `.m` files
use inline code and anonymous functions only.

Earlier groups also used: gcc g++ gfortran freeglut3-dev libglu1-mesa-dev
sdcc nasm ghdl flex bison perl swi-prolog-nox sbcl sqlite3.

If `cabal update` fails with "root.json does not have enough signatures" or
a TLS error behind a proxy, put this in `~/.cabal/config`:

```
repository hackage.haskell.org
  url: https://hackage.haskell.org/
  secure: True
  root-keys: fe331502606802feac15e514d9b9ea83fee8b6ffef71335479a2e68d84adc6b0,1ea9ba32c526d1cc91ab5e5bd364ec5e9e8cb67179a471872f6e26f0ae773d42,0a5c7ea47cd1b15f01f5f51a33adda7e655bc0f0b0615baa8e271f4c3351e21d,51f0161b906011b52c6613376b1ae937670da69322113a246a09f807c62f6921,c7de58fc6a224b92b5b513f26fbb8b370f2d97c7cfe0075a951314a55734be93,d26e46f3b631aae1433b89379a6c68bd417eb5d1c408f0643dcc07757fece522
  key-threshold: 3
http-transport: curl
```

## Integrating a finished group

From the repository root:

1. Check the tree is still valid for cscli:
   ```
   find programs -mindepth 2 -type d        # must print nothing (flat folders)
   find programs -name '.*'                 # nothing (hidden files are ignored)
   find programs -type f -size +1M          # nothing (1 MiB serving limit)
   find programs -type f -exec file {} + | grep -v -E 'text|empty'   # nothing (no binaries)
   grep -rlI $'\r' programs                 # nothing (Unix line endings)
   rmdir programs/* 2>/dev/null             # remove empty language folders
   ```
2. Every extension under `programs/` must be in `extra-source-files` in
   `cscli.cabal` (one `programs/**/*.<ext>` line each). List them with
   `find programs -type f | sed 's/.*\.//' | sort -u`. New ones still to come
   include `.jsp` and perhaps `.kt`.
3. `cabal build all && cabal test`: all 126 tests must pass. The tests compare
   the embedded tree with `programs/` on disk, so they catch a missed file.
   (`src/Cscli/Catalog/Builtin.hs` is recompiled whenever the library is
   built. But if a group only *added* files, cabal may say "Up to date" and
   the "matches programs/ on disk" test fails: run
   `rm -r dist-newstyle/build/*/*/cscli-*/cache/build` and build again.)
4. Add the group's folders to the table under "The programs" in README.md
   and update the "Unreleased" entry in CHANGELOG.md (counts, new folders).
5. Update the status table in this file.
6. Commit, then build the zip and give it to the owner:
   ```
   git add -A && git commit -m "Add <group> programs"
   zip -qr ../cscli.zip . -x 'dist-newstyle/*' '*.zip'
   ```
   (`git archive --format=zip --prefix=cscli/ -o cscli.zip HEAD` gives a zip
   without the git history, which is what the owner tested with.)

## Things the owner should be told

- Original files belong to the owner and are left alone even when they do
  not run non-interactively (`programs/prolog/factorial.pl` asks for input).
- The owner builds on Windows. GHC 9.10 there failed on `network` and
  `old-time` with "requires a Unix compatibility toolchain such as
  MinGW+MSYS": the fix is GHC/cabal installed through GHCup, which brings
  MSYS2, and building from a shell where that toolchain is on PATH.
- `cabal test` now passes on Windows too (126/126). Before, it hung on
  "explains a port that is in use" and failed two newline/error-text tests;
  see CHANGELOG.md. If a run ever seems stuck, stop leftover `cscli serve`
  processes before rebuilding: they lock cscli.exe.
- Programs that could not be run here (8086 DOS, Oracle SQL, PostgreSQL
  without a server, 8051 hardware, servlets, Android, Unity) are marked as
  such in their headers.
