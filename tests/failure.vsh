# In a script a program that exits other than 0 stops the script, unless its failure is handled:
# by a condition, by being anywhere in a chain but its last command, or by try.
false && printf 'not printed\n'
printf 'left of &&: %s\n' $status
false || printf 'right of ||\n'
true && false && printf 'not printed\n'
printf 'middle of a chain: %s\n' $status
false || false || true
if false { } else { printf 'condition\n' }
while false { }
try { false }
# A pipeline's status is its last stage's: a failing earlier stage is no failure.
false | true
printf 'pipeline: %s\n' $status
# A command substitution keeps a failure inside it: it ends the substitution, and is its status.
let ended = (printf a; false; printf b)
printf '<%s> substitution: %s\n' $ended $status
let quiet = (sh -c 'exit 2')
printf 'let: %s\n' $status
# The failing command is named, with its status; the script exits with that status.
printf 'x\n' | grep -q y
printf 'not reached\n'
