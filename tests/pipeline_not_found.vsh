# Every stage is looked up before the first starts, so nothing runs.
printf 'not printed\n' | no-such-stage | cat
