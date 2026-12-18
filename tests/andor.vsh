# && runs the right side when the left succeeded, || when it failed. They have equal precedence and
# group from the left: a && b || c is (a && b) || c.
true && printf '1 ran\n'
false && printf 'not printed\n'
false || printf '2 ran\n'
true || printf 'not printed\n'
false && printf 'not printed\n' || printf '3 ran\n'
true || printf 'not printed\n' && printf '4 ran\n'
false || false || printf '5 ran\n'
true && false && printf 'not printed\n'
printf 'status after a failed &&: %s\n' $status
false || printf 'x\n' | tr x X
true &&
    printf '6 ran\n'
try { false }; true && printf '7 ran\n'
