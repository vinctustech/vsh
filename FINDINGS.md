# vsh — findings against sysl 0.20.1

Library gaps found while writing milestone 0, each with the shortest input that shows it and the
workaround vsh uses. No compiler bug was found.

## `sysl.term.edit` over `stdout()` shows nothing until Enter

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

Workaround: `src/repl/repl.sysl` hands the editor a `Writer` of its own that calls `flush()` after
every write.

## No way to give a child the program's own standard output as its standard error

`2>&1` with standard output not redirected sends the child's standard error to where the shell's
standard output goes. `sysl.process.Stdio` names each stream's own `Inherit` only, and there is no
public way to get a `File` for descriptor 1 (`sysl.fs.adopted` is `private[sysl]`, and would close the
descriptor when dropped).

Workaround: `src/exec/exec.sysl` opens `/dev/fd/1` for writing and passes it as `Stdio.ToFile`. That
is a path of the platform's, which vsh otherwise avoids; a `Stdio.ToStdout` (and `ToStderr`), or a
`File` that borrows a descriptor without owning it, would remove it.

## `spawn` cannot set `argv[0]` apart from the program

`spawn(program, args, ...)` uses `program` both as the file to run and as `argv[0]`. vsh looks
programs up on `$PATH` itself, to tell "not found" (127) from "not executable" (126), and so passes
the full path: a child started as `ls` sees `/bin/ls` as its `argv[0]`. Passing the bare name instead
would have `spawn` search `PATH` a second time, possibly differently.

Workaround: none; children see the resolved path. A separate `arg0` parameter would fix it.
