# A failure inside a loop ends the loop and the script.
for x in a b {
    printf '%s\n' $x
    test $x = b
}
printf 'not reached\n'
