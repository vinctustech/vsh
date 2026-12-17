# A program killed by a signal leaves 128 plus the signal's number, and the script goes on.
sh -c 'kill -9 $$'
printf '%s\n' $status
sh -c 'kill -15 $$'
printf '%s\n' $status
printf 'x\n' | sh -c 'kill -2 $$'
printf '%s\n' $status
