# A function's misuse is an error. Each case runs in its own vsh; `try` keeps the script going.
try { $VSH -c 'fn f a { }; f' }
printf 'status %s\n' $status
try { $VSH -c 'fn f a { }; f x y' }
try { $VSH -c 'fn f { }; f x' }
try { $VSH -c 'fn f a b @rest { }; f x' }
# A function runs in the shell itself, so it cannot be a stage of a pipeline or run apart.
try { $VSH -c 'fn f { printf x }; f | cat' }
printf 'status %s\n' $status
try { $VSH -c 'fn f { printf x }; printf y | f' }
try { $VSH -c 'fn f { sleep 1 }; f &' }
printf 'status %s\n' $status
# A builtin's name cannot be a function's.
try { $VSH -c 'fn cd { }' }
printf 'status %s\n' $status
# return takes a status from 0 to 255.
try { $VSH -c 'fn f { return 256 }; f' }
printf 'status %s\n' $status
try { $VSH -c 'fn f { return x }; f' }
# Calls nest no deeper than 1000.
try { $VSH -c 'fn f { f }; f' }
printf 'status %s\n' $status
# A local cannot be exported.
try { $VSH -c 'fn f { let x = 1; export x = 2 }; f' }
# A function that returns a status other than 0, unhandled, stops the script.
fn fails { return 4 }
fails
printf 'not reached\n'
