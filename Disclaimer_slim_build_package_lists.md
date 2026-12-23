# Slim build Package Disclaimer

## Why this disclaimer

When we perform the installers they install every dependency they need for
1. compiling (to be thrown away in the slim build)
2. running the simulator (to be kept in the slim build)

But since in the slim build we do non run the installers again, we need to install all the dependencies by ourserves.

To do this I used the orignal "fat" image and I run ldd in combination with dpkg to find all the apt packages actually used by the simulator.

## The commands I used

For the gem5 executable:

```bash
ldd tools/gem5/build/RISCV/gem5.opt 2>/dev/null |  # find the dependencies of the executable
cut -d ' ' -f 1 |            # take only the dependency names
xargs dpkg -S 2>/dev/null |  # take the package names, dpkg does not read from |, so I used xargs to pass them
grep -v -e -dev |            # remove the -dev packages, they are only needed for compiling
grep -v diversion |          # remove the diversion lines, they are not packages
cut -d : -f 1 |              # take only the package names
sort -u                      # remove duplicates
```

For the toolchain executables:

```bash
ldd $(find tools/riscv-toolchain -type f) 2>/dev/null |  # find the dependencies of every executable
cut -d ' ' -f 1 |            # take only the dependency names
xargs dpkg -S 2>/dev/null |  # take the package names, dpkg does not read from |, so I used xargs to pass them
grep -v -e -dev |            # remove the -dev packages, they are only needed for compiling
grep -v diversion |          # remove the diversion lines, they are not packages
cut -d : -f 1 |              # take only the package names
sort -u                      # remove duplicates
```

Then i manually executed this commands and redirected their output in slim_build_package_lists.txt in combination again with sort -u, in order to install them in the dockerfile via apt

## Additional notes

For this reason I added also a Dockerfile to build the fat image, in order to be able to run the commands above and check the dependencies independently from my work.