# In a script `&` starts a job without job control: no number is printed, `jobs` lists the job, and
# `wait` waits for it.
sh -c 'sleep 0.2; printf "background done\n"' &
printf 'status %s\n' $status
jobs
wait
printf 'after wait\n'
jobs
sh -c 'exit 3' &
try { wait %1 }
printf 'status %s\n' $status
# `&` separates two commands as `;` does.
sleep 0.1 & printf 'separated\n'
wait
# A finished job is listed as done once, then forgotten; `wait` for no job is no error.
sh -c 'exit 0' &
sh -c 'exit 5' &
sh -c 'kill -9 $$' &
sleep 0.5
jobs
jobs
wait
printf 'status %s\n' $status
