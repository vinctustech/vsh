# A command in a substitution that cannot start is an error, which stops the script.
$VSH -c 'printf "<%s>\n" (no-such-command); printf "not reached\n"'
printf 'status %s\n' $status
$VSH -c 'printf "<%s>\n" (printf "\0")'
$VSH -c 'printf "<%s>\n" (printf "\377")'
$VSH -c 'printf "<%s>\n" (printf a'
printf 'status %s\n' $status
$VSH -c 'printf "<%s>\n" a)'
printf 'status %s\n' $status
# In the script itself, the error ends the script with the command's status.
printf '<%s>\n' (no-such-command)
printf 'not reached\n'
