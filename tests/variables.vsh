# let makes a shell variable; export makes an environment variable, which children see.
let greeting = hello
printf '%s\n' $greeting "${greeting}, world"
let greeting = again
printf '%s\n' $greeting
let copy = $greeting
printf '%s\n' $copy
let spaced = "x   y"
let copy = $spaced
printf '[%s]\n' $copy
sh -c 'printf "[%s]\n" "${greeting-not exported}"'
export SHARED = "visible to children"
sh -c 'printf "[%s]\n" "$SHARED"'
printf '[%s]\n' $SHARED
let SHARED = "still exported"
sh -c 'printf "[%s]\n" "$SHARED"'
unset SHARED
sh -c 'printf "[%s]\n" "${SHARED-gone}"'
printf '[%s]\n' $HOME
let _under_score1 = ok
printf '%s\n' $_under_score1
