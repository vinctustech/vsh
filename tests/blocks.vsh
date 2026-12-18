# A block, `{ ... }`, groups commands; it holds a whole script and runs in the shell itself.
{ printf 'a\n'; printf 'b\n' }
{
    printf 'c\n' # a comment
    printf 'd\n'
}
false || { printf 'after false\n'; printf 'grouped\n' }
true && { printf 'after true\n' } && printf 'chained\n'
{ }
printf 'empty block, status %s\n' $status
# What a block sets is the shell's.
{ let inner = set; cd / }
printf '%s %s\n' $inner (pwd)
# A brace is a word of its own; quoted, it is text.
printf '%s\n' '{' "}" \{x\}
