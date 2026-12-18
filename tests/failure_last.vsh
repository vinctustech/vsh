# The last command of a chain is the one whose failure is not handled.
true && sh -c 'exit 8'
printf 'not reached\n'
