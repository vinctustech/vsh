# Quotes and escapes. Every word is exactly one argument.
let x = "a  b"
let empty = ''
printf '[%s]\n' 'single $x \ "kept"'
printf '[%s]\n' "double $x ${x}c"
printf '[%s]\n' $x
printf '[%s]\n' "$x"
printf '[%s]\n' ''
printf '[%s]\n' ""
printf '[%s]\n' $empty
printf '[%s]\n' "$empty"
printf '%s|' '' '' x ''
printf '\n'
printf '[%s]\n' a\ b
printf '[%s]\n' \$x \' \" \\ \# \* \~ \(
printf '[%s]\n' "\$x \" \\ \n \a"
printf '[%s]\n' one'two'"three"$x\ four
printf '[%s]\n' "line
break"
printf '[%s]\n' "joined \
here"
printf '[%s]\n' '*' "?" '[a]' '~' '(x)' '{y}' '&' '|' ';' '<' '>' '2>&1'
