# (cmd) is one argument: what the command line writes to standard output, less one trailing newline.
printf '<%s>\n' (printf 'a b') (printf 'one\n') (printf 'two\n\n') (printf '') (printf '\n')
printf '<%s>\n' (printf 'x\ny\n')
# Inside double quotes, and as part of a word.
printf '<%s>\n' "[(printf 'in quotes')]" file-(printf 7).log "\(not run\)"
# A whole command line: pipelines, && and ||, sequences, and builtins.
printf '<%s>\n' (printf 'b\na\n' | sort | tr '\n' ' ')
printf '<%s>\n' (false || printf 'or'; printf ' then')
printf '<%s>\n' (pwd)
# Nested.
printf '<%s>\n' (printf '%s-%s' (printf outer) (printf '%s' (printf inner)))
# The output is never split or read as a pattern.
touch a.c b.c
printf '<%s>\n' (printf '*.c') (printf '%s' *.c)
# stderr passes through; the status is the command's, and a failure does not stop the script.
printf '<%s>\n' (sh -c 'echo to stderr >&2'; printf out)
printf '<%s> status %s\n' (printf 'x'; false) $status
let failed = (sh -c 'exit 3')
printf 'status %s\n' $status
let ok = (printf fine)
printf 'status %s\n' $status
# It runs as a subshell would: what it changes in the shell is put back, and exit ends only it.
let v = outer
printf '<%s>\n' (let v = inner; cd /; printf '%s %s' $v (pwd))
printf '<%s> %s\n' $v (pwd)
let exited = (printf before; exit 4; printf after)
printf '<%s> status %s\n' $exited $status
# Redirects inside it, and output that is not the last stage's.
printf '<%s>\n' (printf 'to a file' > f; cat f)
printf '<%s>\n' (sh -c 'echo err >&2' 2>&1)
# Large output does not deadlock.
let big = (head -c 1048576 /dev/zero | tr '\0' a)
printf '<%s>\n' (head -c 200000 /dev/zero | tr '\0' b | wc -c | tr -d ' ')
let mid = (head -c 200000 /dev/zero | tr '\0' c)
printf '%s' $mid | wc -c | tr -d ' '
printf '<%s>\n' (printf '%s' (head -c 300000 /dev/zero | tr '\0' d) | wc -c | tr -d ' ')
# A redirect's file name.
printf 'named\n' > (printf out.txt)
cat out.txt
