# `try { } catch { }`: a failure or an error inside try runs catch, which sees the message as
# $error and the status as $status.
try { printf 'body\n' } catch { printf 'not run\n' }
try {
    printf 'before\n'
    sh -c 'exit 3'
    printf 'not reached\n'
} catch {
    printf 'caught status %s: %s\n' $status $error
}
try { no-such-command } catch { printf 'caught %s: %s\n' $status $error }
try { printf '%s\n' $undefined } catch { printf 'caught %s: %s\n' $status $error }
try { cat < missing } catch { printf 'caught %s: %s\n' $status $error }
try { printf '%s\n' *.none } catch { printf 'caught %s: %s\n' $status $error }
# The status after catch is the catch's.
try { false } catch { true }
printf 'status %s\n' $status
# Without catch, the failure is swallowed and its status kept.
try { false }
printf 'status %s\n' $status
try { sh -c 'exit 9'; printf 'not reached\n' }; printf 'status %s\n' $status
# A failure inside a called function, a loop or a nested try.
fn deep { while true { sh -c 'exit 5' } }
try { deep } catch { printf 'from deep: %s\n' $error }
try {
    try { false } catch { sh -c 'exit 2' }
} catch {
    printf 'outer caught: %s\n' $error
}
# break, continue and return pass through try.
for x in 1 2 3 {
    try { if test $x = 2 { continue }; if test $x = 3 { break } }
    printf 'x %s\n' $x
}
fn leaves { try { return 0 } catch { printf 'not run\n' }; printf 'not reached\n' }
leaves
# exit is not caught.
try { exit 6 } catch { printf 'not run\n' }
printf 'not reached\n'
