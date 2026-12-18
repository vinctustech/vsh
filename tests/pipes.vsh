# Byte pipelines. The status of a pipeline is the status of its last stage.
printf 'b\na\nc\n' | tr a-z A-Z
printf 'one\ntwo\nthree\n' | cat | cat | wc -l | tr -d ' '
printf 'x y z' | tr ' ' '\n' | tr a-z A-Z | cat
printf '\n'
false | true
printf 'false | true: %s\n' $status
try { true | false }
printf 'true | false: %s\n' $status
try { true | sh -c 'exit 5' | true | sh -c 'exit 7' }
printf 'last of four: %s\n' $status
printf 'a\nb\n' |
    wc -l |
    tr -d ' '
# More than a pipe's buffer passes through, so every stage runs at once.
printf '%0200000d' 0 | cat | wc -c | tr -d ' '
