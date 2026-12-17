# A syntax error anywhere stops the script before anything runs.
printf 'not printed\n'
printf 'a' |
printf 'b' | | printf 'c'
