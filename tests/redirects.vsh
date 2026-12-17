# Redirects: <, >, >>, 2>, 2>> and 2>&1, applied from left to right.
printf 'first\n' > out
printf 'second\n' >> out
cat < out
printf 'replaced\n' > out
cat out
tr a-z A-Z < out > upper
cat upper
sh -c 'printf "to err\n" >&2' 2> err
cat err
sh -c 'printf "more err\n" >&2' 2>> err
cat err
# Both streams into one file, in the order they were written.
sh -c 'printf "o1\n"; printf "e1\n" >&2; printf "o2\n"' > both 2>&1
cat both
# 2>&1 before > sends standard error where standard output went first: here, the script's stdout.
sh -c 'printf "o\n"; printf "e\n" >&2' 2>&1 > only-out
printf -- '-- only-out:\n'
cat only-out
# Standard error into a pipe.
sh -c 'printf "piped err\n" >&2' 2>&1 | tr a-z A-Z
# Redirects may come anywhere among the words, and on any stage.
> /dev/null printf 'not seen\n'
printf 'x\n' | cat > staged
cat staged
let name = "file with spaces"
printf 'spaced\n' > $name
cat "file with spaces"
cat < $name
