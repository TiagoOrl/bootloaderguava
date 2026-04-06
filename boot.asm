ORG 0
BITS 16 ; real mode

_start:
    jmp short start
    nop

    times 33 db 0 ; fill with 33 bytes of nulls


start:
    jmp 0x7c0:step2 ; set Code Segment to 0x7c0

; AH = 02h
; AL = number of sectors to read (must be nonzero)
; CH = low eight bits of cylinder number
; CL = sector number 1-63 (bits 0-5)
; high two bits of cylinder (bits 6-7, hard disk only)
; DH = head number
; DL = drive number (bit 7 set for hard disk)
; ES:BX -> data buffer

; Return:
; CF set on error
; if AH = 11h (corrected ECC error), AL = burst length
; CF clear if successful
; AH = status (see #00234)
; AL = number of sectors transferred (only valid if CF set for some
; BIOSes)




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


    mov ah, 2   ; read disk sector command
    mov al, 1   ; number of sectors to read
    mov ch, 0   ; cylinder number
    mov cl, 2   ; sector number
    mov dh, 0   ; head number
    mov bx, buffer  ; set bx reg to the buffer label
    int 0x13    ; call interrupt read disk sector

    jc error_disk

    ; load buffer label address into register and print the message loaded by read disk sector
    mov si, buffer
    call print

    jmp $ ; jump to itself

error_disk:
    mov si, error_msg
    call print

    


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

message: db 'Hello World!', 0Ah, 0

error_msg: db 'Failed to load sector'


times 510-($ - $$) db 0 ; fill at least 510 bytes of data 
dw 0xAA55 ; add boot signature


buffer: