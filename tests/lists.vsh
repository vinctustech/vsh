# @[...] is a list, the value of let; $@name spreads it, one argument per element.
touch b.c a.c
let xs = @[one 'two words' "" *.c (printf sub) ~]
printf '<%s>\n' $@xs
printf '%s\n' "count" $@xs | wc -l | tr -d ' '
let empty = @[]
printf '<%s>\n' before $@empty after
let lines = @[
    first   # a comment
    second
]
printf '<%s>\n' $@lines
# A pattern or a spread assigned with let is a list too, and a list is copied whole.
let files = *.c
printf '<%s>\n' $@files
let copy = $@xs
printf '<%s>\n' $@copy
# $@(cmd) spreads a command's output, one argument per line; blank lines are kept.
printf '<%s>\n' $@(printf 'l 1\n\nl 3\n')
printf '<%s>\n' $@(printf 'no newline')
printf '<%s>\n' x $@(printf '') y
let found = $@(printf 'a\nb\n')
printf '<%s>\n' $@found
printf '%s\n' $@(seq 20000) | tail -n 1
# The elements are not split or globbed again.
let stars = @["*.c" '$xs']
printf '<%s>\n' $@stars
# A list can be unset and replaced by a string.
unset xs
let files = text
printf '<%s>\n' $files
# Errors.
try { $VSH -c 'let xs = @[a b]; printf "%s\n" $xs' }
printf 'status %s\n' $status
try { $VSH -c 'let xs = @[a b]; printf "%s\n" "${xs}"' }
try { $VSH -c 'let s = text; printf "%s\n" $@s' }
try { $VSH -c 'printf "%s\n" $@missing' }
try { $VSH -c 'export XS = *.c' }
printf 'status %s\n' $status
try { $VSH -c 'let PATH = @[/bin]' }
try { $VSH -c 'export XS = @[a]' }
printf 'status %s\n' $status
try { $VSH -c 'printf "%s\n" @[a b]' }
try { $VSH -c 'let empty = @[]; $@empty' }
printf 'status %s\n' $status
