# A leading unquoted ~, alone or before '/', is $HOME; anywhere else it is a '~'.
printf '<%s>\n' ~ ~/x a~b x/~ '~' "~/x" \~
mkdir sub
touch sub/file
printf '<%s>\n' ~/sub/*
let h = ~/sub
printf '<%s>\n' $h
cd ~/sub
pwd
cd ~
pwd
# Its value is not a pattern.
let HOME = "$HOME/sub/*"
mkdir 'sub/*'
cd ~
pwd
# Without HOME, or for another user, it is an error.
try { $VSH -c 'unset HOME; printf "%s\n" ~/x' }
printf 'status %s\n' $status
try { $VSH -c 'let HOME = ""; printf "%s\n" ~' }
try { $VSH -c 'printf "%s\n" ~root' }
printf 'status %s\n' $status
