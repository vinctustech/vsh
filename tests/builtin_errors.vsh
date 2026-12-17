# Misused builtins and assignments are errors; each case runs in its own vsh.
$VSH -c 'let status = 1'
printf 'status %s\n' $status
$VSH -c 'unset status'
$VSH -c 'unset nothing_here'
printf 'status %s\n' $status
$VSH -c 'unset'
$VSH -c 'cd a b'
$VSH -c 'pwd extra'
$VSH -c 'exit 1 2'
$VSH -c 'exit x'
$VSH -c "''"
printf 'status %s\n' $status
$VSH -c 'let x = $y'
printf 'status %s\n' $status
$VSH -c 'export HOME = /nowhere; cd'
printf 'status %s\n' $status
$VSH -c 'unset HOME; cd'
