# exit with no status leaves with the status of the last command.
try { sh -c 'exit 9' }
exit
printf 'not reached\n'
