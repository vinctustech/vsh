# $status is the status of the last command or pipeline. A failing program stops a script unless
# the failure is handled, here by `try`; the last line fails, and its status is the script's.
true
printf '%s\n' $status
try { false }
printf '%s\n' $status
try { sh -c 'exit 42' }
printf '%s\n' $status
printf '%s\n' $status
let s = $status
printf 'saved %s\n' $s
sh -c 'exit 3'
