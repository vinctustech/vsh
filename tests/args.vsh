# The arguments after a script's file, or after the text of -c, are the list $@args.
printf 'for x in $@args { printf "<%%s>\\n" $x }\n' > show.vsh
$VSH show.vsh a 'b c' ''
$VSH show.vsh
$VSH -c 'printf "<%s>\n" $@args' -c x
try { $VSH -c 'printf "%s\n" $args' x }
printf 'status %s\n' $status
# This script was given none.
printf '<%s>\n' start $@args end
