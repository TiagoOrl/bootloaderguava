
all:
	nasm -f bin ./boot.asm -o ./boot.bin
	# this appends the text in the second sector of boot.bin (the end of the binary file)
	dd if=./msg.txt >> ./boot.bin	

	# fill the second sector with 512 bytes
	dd if=/dev/zero bs=512 count=1 >> ./boot.bin 
cl:
	rm ./boot.bin