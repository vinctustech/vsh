# `while` runs its body while its condition's status is 0; `break` leaves the loop and `continue`
# starts the next turn.
let n = (printf 0)
while test $n != 3 {
    let n = (expr $n + 1)
    printf 'turn %s\n' $n
}
printf 'status %s\n' $status
while true {
    let n = (expr $n + 1)
    if test $n = 5 { continue }
    if test $n = 7 { break }
    printf 'n %s\n' $n
}
while false { printf 'never\n' }
printf 'status %s\n' $status
# break and continue act on the innermost loop.
for a in x y {
    while true {
        printf '%s\n' $a
        break
    }
    continue
    printf 'not reached\n'
}
# A failing condition is handled; a failing body is not.
while sh -c 'exit 4' { printf no }
printf 'status %s\n' $status
while true { sh -c 'exit 6' }
printf 'not reached\n'
