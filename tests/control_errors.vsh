# Control flow written wrongly is a syntax error, so nothing in the script runs (status 2). Each
# case runs in its own vsh.
try { $VSH -c 'printf ran; if true' }
printf 'status %s\n' $status
try { $VSH -c 'if { true }' }
try { $VSH -c 'if true; { true }' }
try { $VSH -c 'if true { true }
else { true }' }
try { $VSH -c 'else { true }' }
try { $VSH -c 'try { true }
catch { true }' }
try { $VSH -c 'if true { printf x } > f' }
try { $VSH -c 'while true { break } | cat' }
try { $VSH -c 'for x in a { true } &' }
try { $VSH -c 'while true' }
try { $VSH -c 'for x' }
try { $VSH -c 'for x of a { }' }
try { $VSH -c 'for status in a { }' }
try { $VSH -c 'fn 9 { }' }
try { $VSH -c 'fn for { }' }
try { $VSH -c 'fn f x x { }' }
try { $VSH -c 'fn f @a b { }' }
try { $VSH -c 'fn f $x { }' }
try { $VSH -c 'break' }
try { $VSH -c 'continue' }
try { $VSH -c 'return' }
try { $VSH -c 'fn f { return 1 2 }' }
try { $VSH -c 'while true { break > f }' }
try { $VSH -c '{ printf a' }
try { $VSH -c 'printf a }' }
try { $VSH -c 'printf {a}' }
printf 'status %s\n' $status
