# A program killed by a signal is a failure too, named with the signal.
sh -c 'kill -15 $$'
printf 'not reached\n'
