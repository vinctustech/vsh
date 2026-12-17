# Syntax that a later version gives a meaning is refused now rather than read some other way.
# Each case runs in its own vsh, which exits with status 2.
$VSH -c 'printf "%s\n" *.txt'
printf 'status %s\n' $status
$VSH -c 'printf "%s\n" a?'
$VSH -c 'printf "%s\n" [abc]'
$VSH -c 'printf "%s\n" ~/x'
$VSH -c 'printf "%s\n" (pwd)'
$VSH -c 'printf "%s\n" {a}'
$VSH -c 'printf "%s\n" $@xs'
$VSH -c 'printf "%s\n" a |> cat'
$VSH -c 'sleep 1 &> f'
$VSH -c 'if true'
$VSH -c 'while true'
$VSH -c 'for x'
$VSH -c 'cat <<EOF'
$VSH -c 'printf x >&2'
$VSH -c 'printf $'
$VSH -c 'printf ${a'
printf 'status %s\n' $status
$VSH -c 'printf ${1a}'
$VSH -c 'let x=1'
$VSH -c 'let x = 1 2'
$VSH -c 'printf "%s\n" a | let x = 1'
$VSH -c 'let x = 1 > f'
$VSH -c '> f'
$VSH -c 'printf a ;; printf b'
$VSH -c '| cat'
$VSH -c 'printf a &&'
printf 'status %s\n' $status
# Quoted, the same text is an ordinary argument, and a quoted keyword is a command name.
printf '%s\n' '*.txt' "~" '(pwd)' '$@xs' '|>' '&' 'if'
$VSH -c "'if'"
printf 'status %s\n' $status
