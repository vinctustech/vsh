# cd changes the directory, with $HOME where no directory is given; pwd prints it.
pwd
sh -c 'mkdir -p sub/deeper'
cd sub
pwd
cd deeper
pwd
sh -c pwd
printf '%s\n' $PWD
cd ..
pwd
cd
pwd
cd sub
pwd > ../where
cd ..
cat where
cd nosuch
printf 'not reached\n'
