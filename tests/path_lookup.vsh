# Programs are looked up on $PATH, in order, and a name with a '/' is used as it is.
sh -c 'mkdir a b; printf "#!/bin/sh\necho a\n" > a/tool; printf "#!/bin/sh\necho b\n" > b/tool; chmod +x a/tool b/tool'
export PATH = "$HOME/a:$HOME/b:$PATH"
tool
export PATH = "$HOME/b:$HOME/a:$PATH"
tool
./a/tool
let PATH = ""
./b/tool
tool
