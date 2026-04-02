ORG 0
BITS 16 ; real mode

_start:
    jmp short start
    nop

    times 33 db 0 ; fill with 33 bytes of nulls


start:
    jmp 0x7c0:step2 ; set Code Segment to 0x7c0

step2:
    cli ; clear interrupts
    mov ax, 0x7c0 ; set data segment to expected boot location
    mov ds, ax
    mov es, ax
    mov ax, 0x00
    mov ss, ax ; set stack segment register to zero
    mov sp, 0x7c00 ; 


    sti ; enables interrupts

    mov si, message ; move the address of the label message into the si register
    call print
    jmp $ ; jump to itself


print:
    mov bx, 0
.loop:
    lodsb   ; it will load into the AL register the char the SI register is pointing to, increments SI register and points to the next char
    cmp al, 0
    je .done ; if AL = 0, jump to .done
    call print_char
    jmp .loop
.done:
    ret

print_char:
    mov ah, 0eh ; command to print a char into the screen
    int 0x10 ; call bios interrupt
    ret

message: db 'Hello World!', 0

times 510-($ - $$) db 0 ; fill at least 510 bytes of data 
dw 0xAA55 ; add boot signature