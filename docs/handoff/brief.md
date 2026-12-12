# Brief: example programs for the BSc CSIT syllabus (cscli `programs/` tree)

You are one of several agents writing teaching programs in parallel. Each agent
owns one set of language folders. Follow this brief exactly.

## Context

- The repository is a Haskell project. `cscli serve` serves the tree
  `programs/`: **each subdirectory is a language, and each
  regular file directly inside one is a program**. Students run
  `cscli programs <language>` and `cscli view <file>` to read them.
- The syllabus text is in
  `docs/handoff/syllabus.txt` (pdftotext of
  `docs/handoff/BSc-CSIT-Syllabus-2079.pdf`, the official Tribhuvan University BSc CSIT syllabus, 2079). Each course starts
  at a line containing `Course Title: <name>`. Read the **whole course
  section** for every course you are assigned (units and their topics AND the
  "Laboratory Works" part), not just the lab part: the units tell you which
  algorithms and concepts a student will want to see.
- Many folders are already filled; see `docs/handoff/HANDOFF.md` for what
  is done. The original programs (the 52 unprefixed files in `programs/c/`
  and one `factorial.*` in each of c#, c++, fortran, java, javascript, php,
  prolog, python) belong to the project owner: never change them. (The
  owner had the `factorial.*` files restyled to the house style.) Look at `programs/c/pointer_basic.c` and
  `programs/c/bubble_sort.c` for the house style.

## The goal

"All the possible programs that a student might need to see" for your
courses: every algorithm, data structure, technique or concept from the
course units and lab list that a student would reasonably write or study as
a program. Be thorough. A typical course should get roughly 15-40 programs
depending on how practical it is. Prefer one focused program per concept
over one giant file.

## Hard rules

1. **Write only inside the folders you are assigned** under
   `programs/`. Create a folder if it does not exist. If you
   share a folder with another agent, every file you write there must begin
   with the prefix you were given. Never modify or delete files you did not
   create (in particular the existing ones).
2. **Flat folders only.** No subdirectories inside a language folder: they
   are invisible to cscli. If a program needs several files (e.g. a servlet
   plus its JSP, a lex file plus a yacc file), give them a shared name stem.
3. **File names:** lowercase `snake_case`, descriptive, with the language's
   normal extension, unique within the folder, never starting with a dot.
   Examples: `dda_line.cpp`, `bisection_method.f90`, `bankers_algorithm.c`.
   Check `ls` first so you never overwrite anything.
4. **Every file starts with a comment header** in the language's comment
   syntax, giving:
   - the course, as `Course: CSC212 Numerical Method` (code + title from the
     syllabus course structure table),
   - the unit and topic, as `Unit 2: Solution of Nonlinear Equations` style,
   - one or two lines on what the program demonstrates,
   - how to build and run it (exact command), and any input it expects.
   Keep the header short (about 3-8 lines).
5. **Correct, self-contained, idiomatic, readable** code at a level a student
   in that semester can follow, with comments where they teach something.
   Standard library only unless the course itself requires a library (OpenGL
   for graphics, JDBC, Servlet API, Android, Unity, etc.); say so in the
   header. Programs should run non-interactively where possible (built-in
   sample data), or read clearly prompted input from stdin. Print results
   with labels.
6. **Verify.** Compile and run every program whose toolchain exists on this
   machine, and fix it until it works and produces correct output. Do builds
   in your own scratch directory
   `<scratch>/agents/<your-agent-name>/ (a scratch directory outside the repository)`, never
   inside `programs/`, and leave no build artefacts (binaries, .o, .class,
   .hi, a.out, work-obj93.cf...) in `programs/`. Toolchains the original machine had (install what you need, see HANDOFF.md): gcc,
   g++ (with freeglut/GLU headers for OpenGL), gfortran, perl, python3 (stdlib
   only; you may `pip install` numpy if truly needed, but prefer stdlib),
   java/javac (no servlet or Android jars), swipl, sbcl, Rscript, octave,
   ghdl (VHDL), flex, bison, mcs/mono (C#), sqlite3, psql client (no server),
   php, node, nasm, sdcc/sdas8051 (8051). Programs
   that cannot run here (OpenGL windows, servlets, Android, Unity, 8085
   trainer kits, MASM/DOS INT 21h) must still compile where a compile check is
   possible (e.g. `g++ -c` with GL headers), and must be written carefully.
   Do not run the cscli build or tests; do not touch anything outside your
   folders and your scratch directory.
7. Each file under 200 KB, UTF-8 text, Unix line endings.

## When you finish

Reply with a concise report: the folders you wrote to, the number of files
per folder, a list of files grouped by course, which files were verified by
compiling/running and which could not be (and why), and anything you think
the integrator should know. Do not paste file contents.
