# Syntax that vsh does not have, or that a later version gives a meaning, is refused rather than
# read some other way; so is a brace inside a word, since a brace is a word of its own.
# Each case runs in its own vsh, which exits with status 2.
try { $VSH -c 'printf "%s\n" {a}' }
printf 'status %s\n' $status
try { $VSH -c 'printf "%s\n" a}' }
try { $VSH -c 'printf "%s\n" a |> cat' }
try { $VSH -c 'sleep 1 &> f' }
try { $VSH -c 'cat <<EOF' }
try { $VSH -c 'printf x >&2' }
try { $VSH -c 'printf $' }
try { $VSH -c 'printf ${a' }
printf 'status %s\n' $status
try { $VSH -c 'printf ${1a}' }
try { $VSH -c 'let x=1' }
try { $VSH -c 'let x = 1 2' }
try { $VSH -c 'printf "%s\n" a | let x = 1' }
try { $VSH -c 'let x = 1 > f' }
try { $VSH -c '> f' }
try { $VSH -c 'printf a ;; printf b' }
try { $VSH -c '| cat' }
try { $VSH -c 'printf a &&' }
printf 'status %s\n' $status
# Quoted, the same text is an ordinary argument, and a quoted keyword is a command name.
printf '%s\n' '*.txt' "~" '(pwd)' '$@xs' '|>' '&' 'if'
try { $VSH -c "'if'" }
printf 'status %s\n' $status
