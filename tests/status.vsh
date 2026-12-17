# $status is the status of the last command or pipeline. A failing program does not stop a script.
true
printf '%s\n' $status
false
printf '%s\n' $status
sh -c 'exit 42'
printf '%s\n' $status
printf '%s\n' $status
let s = $status
printf 'saved %s\n' $s
sh -c 'exit 3'
