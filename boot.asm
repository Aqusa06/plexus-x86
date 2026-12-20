
bits 16
org 0x7C00

start:
    cli

    ; Initialize segments and stack
    xor ax, ax
    mov ds, ax
    mov es, ax
    mov ss, ax
    mov sp, 0x7C00

    sti

    ; Save BIOS boot drive
    mov [boot_drive], dl

    ; BIOS disk read configuration
    mov ah, 0x02        ; Function: read sectors
    mov al, 4          ; Read 2 sectors
    mov ch, 0           ; Cylinder 0
    mov cl, 2           ; Start at sector 2
    mov dh, 0           ; Head 0
    mov dl, [boot_drive]

    ; Destination: 0000:7E00
    mov bx, 0x7E00

    ; Read Stage 2 from disk
    int 0x13

    ; Check disk read result
     jc disk_error

    ; Transfer execution to Stage 2
    mov dl, [boot_drive]
    jmp 0x0000:0x7E00

disk_error:
    mov si, error_message

.print_error:
    lodsb
    cmp al, 0
    je .halt

    mov ah, 0x0E
    int 0x10
    jmp .print_error

.halt:
    cli
    hlt
    jmp .halt

boot_drive:
    db 0

error_message:
    db 'Stage 2 disk read failed!', 0

times 510-($-$$) db 0
dw 0xAA55
