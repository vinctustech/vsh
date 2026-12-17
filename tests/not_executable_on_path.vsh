# A file found on $PATH that is not executable is refused as such, not as missing.
sh -c 'mkdir bin; printf "x\n" > bin/tool'
export PATH = "$HOME/bin:$PATH"
tool
