# A program killed by a signal leaves 128 plus the signal's number; `try` lets the script go on.
try { sh -c 'kill -9 $$' }
printf '%s\n' $status
try { sh -c 'kill -15 $$' }
printf '%s\n' $status
try { printf 'x\n' | sh -c 'kill -2 $$' }
printf '%s\n' $status
