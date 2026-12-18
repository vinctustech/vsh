# An unquoted *, ? or [...] makes a word a pattern: one argument per matching path, sorted by bytes.
touch b.c a.c Z.c a.h .hidden.c 'x*y.c' 'q?.c'
printf '<%s>\n' *.c
printf '<%s>\n' ?.h [ab].c [!ab].c [a-z].?
# A name starting with '.' is matched only by a pattern that starts with '.'.
printf '<%s>\n' .*
# Quoted pattern characters, and the contents of a variable, are literal.
printf '<%s>\n' 'x*y'.c "q?".c x\*y.c
let p = "*"
printf '<%s>\n' $p "$p" ${p}.c
# Only the part written in the source is a pattern: a directory whose name has spaces works.
mkdir 'my dir' 'my dir/sub' 'odd[1]'
touch 'my dir/one.txt' 'my dir/two.txt' 'my dir/sub/three.txt' 'odd[1]/in'
printf '<%s>\n' "my dir"/*.txt
let dir = "my dir"
printf '<%s>\n' $dir/*.txt
let dir = "odd[1]"
printf '<%s>\n' $dir/*
printf '<%s>\n' */
printf '<%s>\n' my*/*/*.txt
# ** is any number of directories.
printf '<%s>\n' **/*.txt
printf '<%s>\n' my\ dir/**
# A pattern as the command, and as a redirect's one file.
mkdir bin
printf '#!/bin/sh\necho ran $0\n' > bin/tool.sh
chmod +x bin/tool.sh
bin/*.sh
printf 'into\n' > *.h
cat a.h
# Matching nothing is an error naming the pattern; matching several is wrong for a redirect.
try { $VSH -c 'printf "%s\n" *.none; printf "not reached\n"' }
printf 'status %s\n' $status
try { $VSH -c 'printf "%s\n" "my dir"/*.none' }
try { $VSH -c 'printf "%s\n" *hidden*' }
try { $VSH -c 'printf x > *.c' }
printf 'status %s\n' $status
