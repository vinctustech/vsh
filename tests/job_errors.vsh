# The job commands' errors. Without job control `fg` and `bg` have no terminal to give a job.
$VSH -c 'fg'
printf 'status %s\n' $status
$VSH -c 'bg'
$VSH -c 'fg %2'
$VSH -c 'wait %1'
$VSH -c 'fg %-'
$VSH -c 'fg %x'
printf 'status %s\n' $status
$VSH -c 'fg 1'
$VSH -c 'jobs x'
$VSH -c 'fg %1 %2'
$VSH -c 'sleep 0.1 & fg'
printf 'status %s\n' $status
$VSH -c 'sleep 0.1 & bg %1'
# A builtin, an assignment and a chain cannot run in the background.
$VSH -c 'cd / &'
printf 'status %s\n' $status
$VSH -c 'let x = 1 &'
$VSH -c 'true && true &'
$VSH -c 'true &> f'
$VSH -c '& true'
$VSH -c 'sleep 0.1 & & true'
printf 'status %s\n' $status
# A job command cannot be a stage of a pipeline either.
$VSH -c 'jobs | cat'
printf 'status %s\n' $status
