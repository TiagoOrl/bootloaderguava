rm ./boot.bin
make
qemu-system-x86_64 -hda ./boot.bin