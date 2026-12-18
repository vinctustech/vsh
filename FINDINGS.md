# vsh — findings against sysl 0.20.1, rechecked against 0.21.0

Library gaps found while writing vsh, each with the shortest input that shows it and the workaround
vsh uses. No compiler bug was found. Every finding below was checked again against sysl 0.21.0 at
milestone 3, and every one is still present there, so every workaround stays.

## `sysl.term.edit` over `stdout()` shows nothing until Enter

Still present in 0.21.0: `Stdout.write` is still `putbytes`, a bare `fwrite`.

`editor(&input, stdout())` at a terminal in raw mode shows neither the prompt printed before
`getline` nor the keystrokes it echoes until the line ends. `getline` writes a zero-length slice to
give the sink a chance to flush, but `Stdout.write` is `putbytes`, which only calls `fwrite`, and C's
standard output to a terminal is line-buffered.

```sysl
import sysl.io.stdin
import sysl.term.edit.editor
import sysl.tty.{cooked, raw}

main()
    var input = stdin()
    var ed = editor(&input, stdout())

    prints("prompt> ")
    raw()
    val line = ed.getline()     // nothing is on the screen while the line is typed
    cooked()
    println("got", line.unwrap_or(""))
```

Workaround: `com/vinctus/vsh/repl/repl.sysl` hands the editor a `Writer` of its own that
calls `flush()` after
every write.

## No way to give a child the program's own standard output as its standard error

Still present in 0.21.0: `Stdio` has the same five cases, and `adopted` is still `private[sysl]`.

`2>&1` with standard output not redirected sends the child's standard error to where the shell's
standard output goes. `sysl.process.Stdio` names each stream's own `Inherit` only, and there is no
public way to get a `File` for descriptor 1 (`sysl.fs.adopted` is `private[sysl]`, and would close the
descriptor when dropped).

Workaround: `com/vinctus/vsh/exec/exec.sysl` opens `/dev/fd/1` for writing and passes it
as `Stdio.ToFile`. That
is a path of the platform's, which vsh otherwise avoids; a `Stdio.ToStdout` (and `ToStderr`), or a
`File` that borrows a descriptor without owning it, would remove it.

## `spawn` cannot set `argv[0]` apart from the program

Still present in 0.21.0: `spawn` has no such parameter.

`spawn(program, args, ...)` uses `program` both as the file to run and as `argv[0]`. vsh looks
programs up on `$PATH` itself, to tell "not found" (127) from "not executable" (126), and so passes
the full path: a child started as `ls` sees `/bin/ls` as its `argv[0]`. Passing the bare name instead
would have `spawn` search `PATH` a second time, possibly differently.

Workaround: none; children see the resolved path. A separate `arg0` parameter would fix it.

## `sysl.process` cannot report a stopped child (milestone 1)

Still present in 0.21.0: `Status` has the same three cases, and the reproduction prints `Ok(None)`.

`Status` is `Exited`, `Signalled` or `TimedOut`, and the wait and poll hooks reap with `wait4`
without `WUNTRACED`, so a stopped child is indistinguishable from a running one: `try_wait` answers
`None` and `wait` blocks until something continues and ends it. A job-control shell cannot tell
that Ctrl-Z stopped its foreground job, which blocks job control outright.

```sysl
import sysl.process.{Group, spawn}
import sysl.signal.{STOP, send}
import sysl.time.{millis, sleep}

main()
    var child = spawn("/bin/sleep", ["5"], group = Group.New).unwrap()

    send(i64(child.pid()), STOP).unwrap()
    sleep(millis(200))
    println(child.try_wait())     // Ok(None): a stopped child looks the same as a running one
    _ = child.kill(9)
```

Workaround: `com/vinctus/vsh/jobs/__posix__/jobs.c`, a C shim beside the module that
declares it, answers
`vsh_wait` over `waitpid` with `WUNTRACED | WCONTINUED` and decodes the status with C's own macros
(`WIFSTOPPED` and the rest have no symbol, so a shim rather than an `extern` to `waitpid`). vsh
`detach`es every `Spawned` once a pipeline has started, so that no handle ends a stage when dropped,
and waits by process id or group through the shim. A `Status.Stopped(signal)` and
`Status.Continued`, reported by `wait`/`try_wait` when asked (an `untraced` parameter, or a
`wait_job` beside `wait_pid` that also takes a negative group), would remove the shim. On a target
without POSIX the shim is absent and its hooks (`vsh_wait`, `vsh_terminal_save`,
`vsh_terminal_restore`) are for the platform to answer with `@export`, as `sysl.process.sys`'s are.

## `sysl.tty` cannot save and restore a terminal's whole mode (milestone 1)

Still present in 0.21.0: `sysl.tty` has `mode` and `set_mode` and nothing that saves more.

`sysl.tty.Mode` holds seven settings (echo, canonical, signals, output processing, CRLF, `VMIN`,
`VTIME`). A shell has to save the whole mode a stopped `vi` or `less` left and put back its own
before the prompt; `set_mode` changes only the seven, so whatever else the program changed (`ICRNL`,
`IEXTEN`, flow control, the special characters) stays changed. `cooked()` also restores the mode
found at the first `raw()`, ignoring a change the user made since with `stty`.

```sysl
import sysl.tty.{mode, set_mode}
import sysl.process.run

main()
    val saved = mode().unwrap()

    _ = run("stty", ["-icrnl", "intr", "^G"])
    set_mode(saved)               // ICRNL is still off and Ctrl-C is still ^G
```

Workaround: the same shim answers `vsh_terminal_save` and `vsh_terminal_restore` over `tcgetattr`
and `tcsetattr(TCSANOW)`, copying `struct termios` into an opaque 256-byte `TerminalModes` (the shim
refuses a platform whose `termios` is larger). vsh enters raw mode for its line editor with
`set_mode(raw_of(mode()))` and leaves it by restoring the whole mode it saved, never with
`cooked()`. An opaque `sysl.tty.saved()` and `restore(saved)` would remove it.

## `sysl.term.edit` takes input beyond the line it returns (milestone 1)

Still present in 0.21.0: the reproduction prints `0`.

The editor reads its source 64 bytes at a time and keeps what follows the end of the line for the
next `getline`. At a terminal, text typed ahead for the program the line starts (or a Ctrl-C typed
just after Enter, which arrives as a byte in raw mode) is taken by the shell instead of being left
in the terminal for the program.

```sysl
import sysl.io.{bytes_reader, bytes_writer}
import sysl.term.edit.editor

main()
    var typed = bytes_reader("ls\rtyped ahead for ls".bytes)
    var echo = bytes_writer()
    var ed = editor(&typed, &echo)

    println(ed.getline())
    println(typed.read([0; 64]).len)   // 0: the editor took the bytes after the line too
```

Workaround: `com/vinctus/vsh/repl/repl.sysl` hands the editor a `Reader` of its own
(`Keys`) that reads standard input one byte per call. An editor that stops reading at the end of a
line, or a way to take back what it has buffered, would remove it.

## No way to find another user's home directory (milestone 3)

`~name` is another user's home directory in every shell. `sysl.process` answers a user's id from
its name (`user_id`, over `getpwnam_r`) and a name from an id (`user_name`), but nothing answers the
entry's home directory (`pw_dir`), and `sysl.fs.home_dir` reads only `$HOME`.

```sysl
import sysl.process.{user_id, user_name}

main()
    val id = user_id("root").unwrap()

    println(user_name(id))     // Ok(root); there is no `user_home(id)` to ask for /var/root
```

Workaround: none. vsh refuses `~name` as a syntax error that says why, and expands only `~` and
`~/...`, from `$HOME`. A `user_home(id) -> Result[string, IoError]` beside `user_name` would let
vsh expand `~name`.
