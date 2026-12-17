# Words are separated by blanks; a comment runs to the end of its line.
printf '[%s]\n' one   two	three   # a tab separates too
printf '[%s]\n' a#b
printf '[%s]\n' \
    continued
printf '[%s]\n' a=b x,y -flag --long=value ] ! @ %
