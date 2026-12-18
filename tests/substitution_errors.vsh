# A command in a substitution that cannot start is an error, which stops the script.
try { $VSH -c 'printf "<%s>\n" (no-such-command); printf "not reached\n"' }
printf 'status %s\n' $status
try { $VSH -c 'printf "<%s>\n" (printf "\0")' }
try { $VSH -c 'printf "<%s>\n" (printf "\377")' }
try { $VSH -c 'printf "<%s>\n" (printf a' }
printf 'status %s\n' $status
try { $VSH -c 'printf "<%s>\n" a)' }
printf 'status %s\n' $status
# In the script itself, the error ends the script with the command's status.
printf '<%s>\n' (no-such-command)
printf 'not reached\n'
