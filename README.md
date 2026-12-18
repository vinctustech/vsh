# vsh

vsh is an interactive shell written in [sysl](https://sysl.sh). It is the native shell of
[VOS](https://github.com/vinctustech/vos), and it runs on macOS as an ordinary shell.

vsh is not a POSIX `sh`. Its arguments are never split on spaces, patterns that match nothing are
errors, and failures are reported rather than ignored. See [ROADMAP.md](ROADMAP.md) for the
language and milestones.

## Layout

`bin/vsh.sysl` is the executable, and the shell's modules are under `com/vinctus/vsh/`
(`com.vinctus.vsh.syntax` and the rest). [ROADMAP.md](ROADMAP.md) lists them.

## Building

```
sysl build -o vsh
```

## Running

```
./vsh                  an interactive session when standard input is a terminal
./vsh script.vsh a b   a script, given the list $@args (a b)
./vsh -c 'text' a b    the text as a script, given $@args too
cmd | ./vsh            the commands on standard input
```

## Testing

```
sysl run tests/run.sysl                    transcript tests (builds vsh first)
sysl run tests/run.sysl -- --interactive   and the interactive tests, through expect
sysl test                                  unit tests
```

## License

ISC. See [LICENSE](LICENSE).
