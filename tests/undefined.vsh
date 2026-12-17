# An undefined variable is an error, not an empty string, and it stops the script.
printf 'before\n'
printf '%s\n' "$nope"
printf 'not reached\n'
