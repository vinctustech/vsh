# `fn name parameters { body }` defines a function, which is called like a command.
fn greet who {
    printf 'hello %s\n' $who
}
greet world
greet 'two words'
# A last `@rest` parameter takes the remaining arguments as a list, which may be empty.
fn show first @rest {
    printf 'first <%s>, %s more\n' $first (printf '%s\n' $@rest | grep -c .)
    for item in $@rest { printf '  <%s>\n' $item }
}
show a b 'c d'
fn all @items { printf '<%s>\n' x $@items y }
all
# Parameters and `let` inside a function belong to the call; `export` sets the shell's variable.
let name = outer
fn scoped name {
    let name = changed
    let only = inside
    export SEEN = yes
    printf 'inside: %s %s %s\n' $name $only $HOME
}
scoped arg
printf 'outside: %s %s\n' $name $SEEN
try { printf '%s\n' $only } catch { printf 'only: %s\n' $error }
# A call sees the shell's variables, but not its caller's.
fn inner { printf 'inner sees %s\n' (try { printf '%s' $local } catch { printf nothing }) }
fn outer { let local = mine; inner }
outer
# The status is the last command's, or what `return` gives; one that is not 0 is a failure.
fn yes { true }
fn no { return 3 }
fn early {
    printf 'before\n'
    return
    printf 'not reached\n'
}
yes && printf 'yes: %s\n' $status
no || printf 'no: %s\n' $status
early
let code = 7
fn status_of { return $code }
status_of || printf 'returned %s\n' $status
# A failure inside a function ends it; handled where the call is, it is only a status.
fn checks {
    test -e missing-file
    printf 'not reached\n'
}
if checks { printf no } else { printf 'checks: %s\n' $status }
# Redirects of a call apply to everything it runs.
fn report {
    printf 'out\n'
    sh -c 'printf "err\n" >&2'
    pwd
    cat
}
printf 'input\n' > in.txt
report < in.txt > out.txt 2> err.txt
cat out.txt | sed "s#$HOME#HOME#"
cat err.txt
report < in.txt > both.txt 2>&1
grep -c . both.txt
# Inside a command substitution, a function's output is captured.
fn twice x { printf '%s%s' $x $x }
printf '<%s>\n' (twice ab) "[(twice c)]"
printf '<%s>\n' $@(show p q)
# Recursion, and redefinition.
fn count n {
    if test $n = 0 { return }
    printf '%s ' $n
    count (expr $n - 1)
}
count 3
printf '\n'
fn greet who { printf 'hi %s\n' $who }
greet again
# A function hides a program of its name; the program is still reached by its path.
fn ls { printf 'not the program\n' }
ls
/bin/ls in.txt
