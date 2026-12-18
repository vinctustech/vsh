# `if` runs the body of the first condition whose status is 0. A condition is a chain: pipelines,
# `&&` and `||`. Its failure is handled, so it stops nothing.
if true { printf 'true\n' }
if false { printf 'not printed\n' }
printf 'status after an if that ran nothing: %s\n' $status
if false { printf no } else { printf 'else\n' }
let x = b
if test $x = a { printf a } else if test $x = b { printf 'b\n' } else { printf c }
if test $x = c {
    printf c
} else if test $x = d {
    printf d
} else {
    printf 'neither c nor d\n'
}
if printf 'x\n' | grep -q x { printf 'pipeline\n' }
if false || true && true { printf 'chain\n' }
if sh -c 'exit 3' { printf no } else { printf 'condition status %s\n' $status }
# A failure anywhere in the condition is handled too.
if false && true { printf no } else { printf 'failed on the left\n' }
# A condition on more than one line.
if true &&
    true {
    printf 'continued\n'
}
if true
{
    printf 'brace on the next line\n'
}
# Nested.
for n in 1 2 3 {
    if test $n = 2 { printf 'two\n' } else { if test $n = 3 { printf 'three\n' } }
}
# A body's failure is not handled: it stops the script.
if true { false }
printf 'not reached\n'
