
all:
	nasm -f bin ./boot.asm -o ./boot.bin

cl:
	rm ./boot.bin