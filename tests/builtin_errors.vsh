# Misused builtins and assignments are errors; each case runs in its own vsh.
try { $VSH -c 'let status = 1' }
printf 'status %s\n' $status
try { $VSH -c 'unset status' }
try { $VSH -c 'unset nothing_here' }
printf 'status %s\n' $status
try { $VSH -c 'unset' }
try { $VSH -c 'cd a b' }
try { $VSH -c 'pwd extra' }
try { $VSH -c 'exit 1 2' }
try { $VSH -c 'exit x' }
try { $VSH -c "''" }
printf 'status %s\n' $status
try { $VSH -c 'let x = $y' }
printf 'status %s\n' $status
try { $VSH -c 'export HOME = /nowhere; cd' }
printf 'status %s\n' $status
try { $VSH -c 'unset HOME; cd' }
