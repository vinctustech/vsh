# vsh runs a file, the text after -c, or what it reads from standard input when that is not a
# terminal.
try { $VSH -c 'printf "from -c\n"; exit 4' }
printf 'status %s\n' $status
try { printf 'printf "from stdin\\n"\nsh -c "exit 5"\n' | $VSH }
printf 'status %s\n' $status
printf 'printf "from a file\\n"\n' > script.vsh
$VSH script.vsh
printf 'status %s\n' $status
try { printf 'printf "bad" |\n|\n' | $VSH }
printf 'status %s\n' $status
try { $VSH no-such-script.vsh }
printf 'status %s\n' $status
try { $VSH -c }
printf 'status %s\n' $status
try { $VSH -x }
printf 'status %s\n' $status
$VSH script.vsh extra
printf 'status %s\n' $status
# A program the script starts reads its standard input, not the rest of the script.
printf 'cat\nprintf "after cat\\n"\n' | $VSH
