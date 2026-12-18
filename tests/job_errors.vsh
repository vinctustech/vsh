# The job commands' errors. Without job control `fg` and `bg` have no terminal to give a job.
try { $VSH -c 'fg' }
printf 'status %s\n' $status
try { $VSH -c 'bg' }
try { $VSH -c 'fg %2' }
try { $VSH -c 'wait %1' }
try { $VSH -c 'fg %-' }
try { $VSH -c 'fg %x' }
printf 'status %s\n' $status
try { $VSH -c 'fg 1' }
try { $VSH -c 'jobs x' }
try { $VSH -c 'fg %1 %2' }
try { $VSH -c 'sleep 0.1 & fg' }
printf 'status %s\n' $status
try { $VSH -c 'sleep 0.1 & bg %1' }
# A builtin, an assignment and a chain cannot run in the background.
try { $VSH -c 'cd / &' }
printf 'status %s\n' $status
try { $VSH -c 'let x = 1 &' }
try { $VSH -c 'true && true &' }
try { $VSH -c 'true &> f' }
try { $VSH -c '& true' }
try { $VSH -c 'sleep 0.1 & & true' }
printf 'status %s\n' $status
# A job command cannot be a stage of a pipeline either.
try { $VSH -c 'jobs | cat' }
printf 'status %s\n' $status
