# vsh roadmap

vsh is an interactive shell written in [sysl](https://sysl.sh). It is the native shell of
[VOS](https://github.com/vinctustech/vos), and it is developed and used on macOS first.

vsh is not a POSIX `sh`. Scripts that need `sh` keep using it: `/bin/sh` on macOS, and a port of
dash on VOS. vsh keeps the parts of the shell that work well (commands and arguments as words, byte
pipes, redirects, job control) and drops the parts that cause bugs.

## Principles

- **No word splitting.** `$x` is always exactly one argument, whatever it contains. A list is a
  value, and spreading it into several arguments is written explicitly (`$@xs`).
- **Explicit globs.** An unquoted `*`, `?` or `[...]` is a pattern. A pattern that matches nothing
  is an error, not the literal text. A quoted pattern is never expanded.
- **Real errors.** A command that cannot be started (not found, not executable) is an error that
  names the command and the reason. In a script, a failing command stops the script unless the
  failure is handled. Interactively, a non-zero status is shown in the prompt.
- **Byte pipes and value pipes.** `|` connects programs by bytes, as in every shell. `|>` (later)
  passes structured values between builtins, with no parsing of text in between.
- **One process model: spawn.** vsh starts programs with `sysl.process.spawn` (`posix_spawn` on
  macOS) and never forks itself. The same code then runs on VOS, where spawning is a service and
  copy-on-write fork arrives late.
- **Portable core, thin platform edge.** Everything vsh asks of the system goes through
  `sysl.process`, `sysl.fs`, `sysl.env`, `sysl.tty`, `sysl.signal` and `sysl.term.edit`. vsh has no
  platform-specific code of its own.

## Language (first pass)

```
# a comment
ls -l /tmp                       # words separated by blanks
echo 'single $quoted'            # no interpolation inside '...'
echo "home is $HOME"             # $name and ${name} interpolate inside "..." and bare words
echo a\ b                        # \ escapes the next character
let name = value                 # a shell variable
export NAME = value              # an environment variable, passed to children
cmd1 | cmd2 | cmd3               # byte pipeline
cmd < in > out 2> err            # redirects; also >>, 2>>, 2>&1
cmd1; cmd2                       # sequence
cmd1 && cmd2 || cmd3             # by exit status
cmd &                            # a job in the background; also a separator: cmd1 & cmd2
jobs   fg [%n]   bg [%n]         # job control; Ctrl-Z stops the foreground job
wait [%n]                        # wait for background jobs
cd dir   pwd   exit [n]          # builtins
$status                          # status of the last command or pipeline
ls *.c src/**/*.h [a-c]?.txt     # patterns: the matching paths, sorted; no match is an error
cd ~/notes                       # ~ alone or before / at the start of a word: $HOME
echo (date +%s) "in (pwd)"       # command substitution: one argument, less one trailing newline
let xs = @[a 'b c' *.c]          # a list, the value of let; a pattern or a spread is one too
cmd $@xs $@(ls)                  # spreading a list, or a command's output one line per argument
```

### Decisions made in milestone 0

- **Errors and statuses.** A command that cannot be started is an error naming the command and the
  reason: status 127 for not found, 126 for not executable or a directory. An undefined variable, a
  redirect whose file cannot be opened and a misused builtin are errors too (status 1, or 2 for a
  usage error). An error stops a script, even inside `&&` or `||`; interactively it abandons the rest
  of the line. A program that runs and exits non-zero does not stop a script: how a script handles a
  failing program is decided with `try` in milestone 2.
- **Syntax errors** report `line:column`. A script is parsed whole before anything runs, so a syntax
  error anywhere runs nothing and exits with status 2. Interactively the error is shown and the
  session goes on; an unfinished line (an open quote, a trailing `|`, `&&` or `||`) is continued on
  the next.
- **Variables.** One table holds every variable. The environment vsh starts with is exported. `let`
  sets a variable and leaves an exported one exported; `export` sets one and exports it. `$status` is
  set by the shell alone. `unset` of a name that is not set is an error.
- **Quoting.** Inside `"..."`, `\` escapes only `$`, `"`, `\` and a newline (and, since milestone
  3, `(` and `)`); before anything else it is kept. Outside quotes it escapes any character.
- **`&&` and `||`** have equal precedence and group from the left: `a && b || c` is `(a && b) || c`.
- **`$status` of a pipeline** is the status of its last stage. A program killed by a signal leaves
  128 plus the signal's number.
- **Builtins** (`cd`, `pwd`, `exit`, `unset`) take redirects but cannot be a stage of a pipeline,
  which is an error. `let` and `export` are syntax, not commands. The shell's own error messages go
  to its standard error, not to a command's `2>`.
- **Reserved syntax** is refused rather than read some other way, until the milestone that gives it a
  meaning (milestone 3 gave one to the pattern characters, `~`, `(`, `)` and `$@`):
  an unquoted `*`, `?` or `[`; `~` at the start of a word; `(`, `)`, `{` and `}`; `&`
  (until milestone 1); `|>`; `$@`; `<<`; `>&` other than `2>&1`; and `if`, `else`, `while`, `for`,
  `return` and `try` as a command name. Quoted, each is ordinary text.
- **Standard input as a script** is read to its end before anything runs, so a program the script
  starts does not read the rest of the script. A script takes no arguments yet.
- **Ctrl-C.** While a line is edited the terminal is in raw mode and Ctrl-C abandons the line. While a
  program runs, the shell and the program share the terminal's process group, so Ctrl-C signals both:
  the shell watches `SIGINT` and `SIGQUIT` (`sysl.signal.watch`) and so survives, and the program,
  started with every signal at its default, ends. Ctrl-Z stops the shell and the program together
  until milestone 1 gives each job its own process group. (Milestone 1 replaces this; see below.)

### Decisions made in milestone 1

- **A job is a pipeline.** Every pipeline the shell starts is a job, whether it runs in the
  foreground or after `&`. Interactively each job is a process group: its first stage is spawned
  with `Group.New`, later stages `Join` it, and a foreground job's first stage is spawned with
  `foreground = true`, so the terminal is the job's before its program runs. The shell takes the
  terminal back with `set_foreground_group(process_group())` when the job ends or stops. Every stage
  is `detach`ed once the pipeline has started, because a dropped `Spawned` ends its child, and the
  shell waits for jobs by process id from then on.
- **Stopped children** are seen through a small C shim (`jobs/__posix__/jobs.c`) over `waitpid` with
  `WUNTRACED | WCONTINUED`, because `sysl.process` cannot report a stopped child (FINDINGS.md).
  A foreground job is waited for as a group (`waitpid(-pgid)`) until every process has ended or none
  runs and one is stopped; background jobs are polled by process id, without blocking.
- **Startup.** An interactive session waits until it is in the foreground of its terminal (sending
  itself `SIGTTIN` until it is), ignores `SIGTSTP`, `SIGTTIN` and `SIGTTOU`, makes itself the leader
  of its own process group and takes the terminal. On leaving it puts back the terminal's mode and
  gives the terminal to the group that had it. Children start with default dispositions:
  `sysl.process` resets the job signals for every child it starts in a group.
- **Ctrl-C and Ctrl-\\** reach only the foreground job. The shell *counts* `SIGINT` and `SIGQUIT`
  (`sysl.signal.watch`) rather than ignoring them: either way it survives them, and counting lets a
  key typed after a line is entered but before its job has the terminal be sent on to the job
  (`send(-pgid, INT)`). What was counted before the line was entered is discarded.
- **A stopped job** is reported at once (`[1]+ Stopped  sleep 30`) and abandons the rest of its
  line, as an error does: `sleep 30 && echo done`, stopped, never prints `done`. `$status` is 128
  plus the stop signal (146 on macOS, where `SIGTSTP` is 18).
- **Job numbers** are one more than the highest in use, and restart at 1 once the table is empty. A
  foreground job gets a number only when it stops. The current job (`+`, which `fg` and `bg` take by
  default) is the most recently stopped job, or else the most recently backgrounded one; `-` is the
  one before it. `fg` and `bg` take `%n`, `%+`, `%%` and `%-`.
- **`jobs`** shows `[n]+ State  text`, the text being the pipeline as it was written; a running job
  shows ` &` after it. States are `Running`, `Stopped`, `Done`, `Done (status n)` and
  `Killed (signal n)`. A job shown as ended is forgotten.
- **Reports before the prompt.** Before each prompt the shell polls every job without blocking and
  reports each that ended or stopped since it was last reported, on standard error.
- **`&`** ends a single pipeline and runs it in the background, printing `[n] pgid` interactively;
  `$status` is 0. It also separates commands, so `cmd1 & cmd2` runs `cmd2` at once. A chain with
  `&&` or `||`, `let`/`export` (syntax errors) and a builtin (status 2) cannot run in the
  background, since the shell has no way to run them apart from itself without forking. `&>` is
  refused.
- **`exit` with stopped jobs** fails with a warning (status 1); an `exit` on the very next line
  leaves. Leaving sends each stopped job `SIGHUP` and then `SIGCONT`, so none stays stopped forever.
  Running background jobs are left running. Ctrl-D on an empty line leaves at once: the line editor
  reads no further input once it has seen the end of it.
- **Terminal modes** are saved whole (the platform's `termios`, through the shim), because
  `sysl.tty.Mode` names only a few settings. The shell keeps its own mode and puts it back before
  every prompt. A job that stops has its mode saved, and `fg` puts that back before resuming it. A
  job that exits normally may have changed the mode on purpose (`stty`), so the shell adopts the
  mode it left; one killed by a signal or stopped does not change the shell's mode.
- **Scripts have no job control.** In a script `&` starts the job in the shell's own process group
  with no terminal handover and prints nothing; `jobs` and `wait` work, and `fg` and `bg` fail with
  "there is no job control in a script". When a script ends, its background jobs go on running.
- **`wait`** waits for every background job (status 0) or for `%n` (that job's status), polling
  every 10 ms so that Ctrl-C can end the wait (status 130) without ending the jobs. A job that stops
  ends the wait for it.
- **Builtins** `jobs`, `fg`, `bg` and `wait` follow the milestone-0 rule: they take redirects but
  are not stages of a pipeline. Output a builtin writes is flushed before the shell goes on.
- **The two terminal gaps of milestone 0.** A Ctrl-C typed after a line is entered but before its
  job has the terminal now reaches the job (above). The line editor reads standard input one byte
  at a time, so text typed ahead of a program is left in the terminal for it rather than taken by
  the editor, and the terminal goes into raw mode before the prompt is printed, so nothing typed at
  a visible prompt is read as a cooked line. One case remains: a Ctrl-C that arrives in the same
  read as the Enter before it (a paste) reaches the terminal in raw mode, so it is a byte of input,
  which the next prompt reads as an abandoned line. Text typed while a job holds the terminal is
  still shown twice, once by the terminal's own echo in the job's mode and again by the editor at
  the next prompt, as in bash and zsh: removing it would need an editor that can take a line
  already on the screen.

### Decisions made in milestone 3

- **What is a pattern.** Only characters written unquoted in the source are wildcards: `*`, `?` and
  a class `[...]` (`[!...]` or `[^...]` negated, `a-z` ranges, a `]` first in the class one of its
  characters). Quoted text, a variable's value, `~` and a substitution's output are always literal,
  so `$dir/*.c` globs only the `*.c` part and `"my dir"/*.txt` works. A `[` whose class is not
  closed within its word is a syntax error rather than a literal `[`, so `[ -f x ]` has to be
  written `test -f x` or `'[' -f x ']'`. A class cannot hold a `/`.
- **Matching.** A pattern is matched one path component at a time over `sysl.fs` directory
  listings. A name starting with `.` is matched only by a component that starts with `.` itself
  (`.` and `..` never are). `**` as a whole component is any number of directories, not counting
  ones whose names start with `.` and not following symbolic links; as the last component it is
  everything beneath. Results are sorted by their bytes, with duplicates removed. A name that is
  not UTF-8 cannot be an argument, so it is never matched. A directory that cannot be listed
  contributes nothing.
- **No match is an error** naming the pattern as written, with variables written in (`no match for
  'my dir/*.none'`), status 1. A redirect's file name may be a pattern or a substitution, but must
  come to exactly one file.
- **`~`** alone or before `/`, unquoted at the start of a word, is `$HOME`; anywhere else it is a
  `~`. An unset or empty `HOME` is an error when `~` is used. `~name` is a syntax error, because
  sysl has no way to look up another user's home directory (FINDINGS.md). The prompt shows the
  working directory with `~` exactly where typing that `~` gives the same path back.
- **Command substitution** `(...)` holds a whole script (sequences, pipelines, `&&`, `||`, `&`,
  newlines), may be nested, may be part of a word and may be inside double quotes, where `\(` and
  `\)` are literal parentheses. It is always one argument, never split or globbed.
- **One trailing newline is removed**, not all of them as in POSIX: `(printf 'a\n\n')` is `a` and a
  newline. Output is passed on as exactly as it can be, and one newline is what a program adds to
  end its last line; `$@(...)` keeps blank lines the same way. Output holding a NUL byte, or not
  UTF-8, is an error, since neither can be an argument.
- **How it runs.** In the shell's own process, with no fork: each pipeline it starts has the
  standard output of its last stage on a pipe of its own, which the shell reads to its end before
  waiting for the pipeline, so neither a large output nor a sequence of commands can fill a pipe
  nobody reads. Standard error passes through. Builtins write into the captured output directly.
  It behaves as a subshell would: the variables and working directory it changes are put back
  when it ends, and `exit` ends only it. A command in it that cannot start is an error, as
  anywhere; otherwise its last status becomes `$status` and a non-zero one stops nothing.
  `let x = (cmd)` leaves that status.
- **No job control inside a substitution.** Its programs run in the shell's own process group,
  which holds the terminal; they inherit the shell's ignored `SIGTSTP`, so Ctrl-Z does not stop
  them (as in bash), and Ctrl-C ends them and abandons the line with `interrupted` (status 130).
- **Lists** are written `@[word ...]`. `[...]` is a pattern's class and `(...)` a command
  substitution, so a list needed brackets of its own; `@` already marks lists in `$@xs`, and `@[`
  at the start of a word was refused syntax until now, so nothing changed meaning. The words may
  span lines and hold comments; each is expanded as an argument is, so a pattern or a spread in a
  list adds its elements. Lists are flat: a list cannot hold a list. A list literal is only the
  value of `let`; anywhere else it is a syntax error.
- **A list variable** is made by `let` from a list literal, a pattern (`let files = *.c`) or a
  spread (`let ys = $@xs`, `let lines = $@(cmd)`). `$xs` of a list is an error, not a joined
  string: splitting is never implicit, and neither is joining. `$@xs` of a string is an error too.
- **Spreading.** `$@xs` and `$@(cmd)` are unquoted words of their own, one argument per element or
  per line (a last line with no newline counts), and may give none. A command whose words come to
  nothing is an error.
- **The environment holds only strings.** `export` of a list, or `let` of a list to an exported
  name, is an error; `export X = @[...]` and `export X = $@xs` are syntax errors.

## Milestones

0. **REPL.** Prompt and line editing (`sysl.term.edit`), the language above, `PATH` lookup, pipes,
   redirects, `;` `&&` `||`, builtins `cd` `pwd` `exit` `let` `export` `unset`. Scripts:
   `vsh file`, `vsh -c 'text'`, and commands read from stdin when it is not a terminal. Transcript
   tests.
1. **Job control.** *(done)* Each job in its own process group with the terminal handed over
   (`Group.New`, `foreground = true`), Ctrl-C and Ctrl-Z reaching the job and not the shell, `&`,
   `jobs`, `fg`, `bg`, `wait`, and reporting of finished background jobs.
2. **Control flow.** `if`/`else`, `while`, `for x in ...`, functions, `return`, blocks, and
   handling failures (`try`).
3. **Expansion.** *(done)* Globs, `~`, command substitution `(cmd)` (one argument, trailing newline
   removed), lists and `$@xs`.
4. **Editor.** Persistent history, history search, completion of commands and paths.
5. **Value pipes.** `|>` and builtins that produce and consume structured values (`ls`, `where`,
   `sort-by`, `to-text`).
6. **VOS.** vsh runs as VOS's interactive shell (see below).

## Running on VOS

All of vsh's process work goes through `sysl.process`, which passes every request to the hooks of
`sysl.process.sys`. On macOS the sysl library answers those hooks with the C library. On VOS there
are two ways to answer them:

- **Hosted, over yalibc.** vsh is built as a hosted sysl program whose C library is
  [yalibc](https://github.com/edadma/yalibc) with VOS's POSIX layer. This needs a sysl target for
  VOS that links yalibc.
- **Native, over VOS's runtime.** vsh is built freestanding, and VOS's user-space runtime
  (`lib/rt` in the VOS repo) answers the `sysl.process.sys`, `sysl.fs` and `sysl.tty` hooks with
  `@export` functions that talk to VOS's servers directly. No C library is involved.

The native route is preferred: it is smaller and does not wait for the POSIX layer. Which of the
two works first decides VOS's milestone order for the shell. In both cases vsh's own source does
not change.

## Layout

```
sysl.hocon         package
bin/vsh.sysl       the executable: chooses interactive, file, -c or stdin

com/vinctus/vsh/   the modules, com.vinctus.vsh.<name>:
  syntax/          lexer, parser and the tree they build
  shell/           the shell's state: variables, $status, jobs
  glob/            patterns and the paths they match
  exec/            words to arguments, command substitution, pipelines, redirects, PATH
                   lookup, &&, ||, starting jobs
  jobs/            waiting for jobs, the job table, terminal modes; __posix__/jobs.c is the shim
  builtins/        cd, pwd, exit, unset, jobs, fg, bg, wait
  repl/            the prompt, the line editor, running a whole text

tests/             transcript tests: <name>.vsh with <name>.out (and optional .err, .status)
tests/interactive/ expect scripts that drive vsh on a pseudo-terminal
tests/run.sysl     the test runner
```

## Testing

Every language feature has transcript tests. A test is a script run by `vsh` with its stdout,
stderr and exit status compared with the expected files. Tests run non-interactively, so they never
need a terminal. Line-editing behaviour is tested through `sysl.term.edit`'s own reader and writer
interfaces, not through a terminal.

Job control needs a terminal, so it is tested by `expect` scripts in `tests/interactive/`, which
drive vsh on a pseudo-terminal: `sysl run tests/run.sysl -- --interactive` runs them after the
transcript tests. Each program they start has arguments no other process has (`sleep 37.17`), so a
failing test ends only what it started, and every test checks that nothing it started is left.

`sysl run tests/run.sysl` builds `vsh` and runs the transcript tests; each runs in a fresh temporary
directory that is also its `$HOME`, with `$VSH` naming the binary under test. `sysl test` runs the
unit tests of the parser, of the pattern matcher and of reading commands at the prompt.
