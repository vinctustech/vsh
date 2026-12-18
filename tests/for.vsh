# `for x in words` sets x to each argument the words expand to, in turn.
for x in a 'b c' "" { printf '<%s>\n' $x }
touch two.c one.c
for f in *.c { printf 'file %s\n' $f }
let xs = @[p 'q r']
for x in first $@xs last { printf '<%s>\n' $x }
for line in $@(printf 'l1\nl2\n') { printf 'line %s\n' $line }
# No elements: the body runs no times, and that is no error.
let none = @[]
for x in $@none { printf 'never\n' }
for x in { printf 'never\n' }
printf 'status %s\n' $status
# The variable keeps its last value.
printf 'x is %s\n' $x
# Elements are not split or globbed again.
let star = '*.c'
for x in $star { printf '<%s>\n' $x }
# A pattern that matches nothing is an error, as in any command.
for x in *.none { printf 'never\n' }
printf 'not reached\n'
