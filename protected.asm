
bits 16

; ==========================================
; TOYOS - 32-BIT PROTECTED MODE
; ==========================================

; ---------- GLOBAL DESCRIPTOR TABLE ----------

gdt_start:

gdt_null:
    dq 0

gdt_code:
    dw 0xFFFF
    dw 0x0000
    db 0x00
    db 10011010b
    db 11001111b
    db 0x00

gdt_data:
    dw 0xFFFF
    dw 0x0000
    db 0x00
    db 10010010b
    db 11001111b
    db 0x00

gdt_end:

gdt_descriptor:
    dw gdt_end - gdt_start - 1
    dd gdt_start

CODE_SEG equ gdt_code - gdt_start
DATA_SEG equ gdt_data - gdt_start


; ---------- ENTER PROTECTED MODE ----------

enter_protected_mode:

    cli

    lgdt [gdt_descriptor]

    mov eax, cr0
    or eax, 1
    mov cr0, eax

    jmp CODE_SEG:protected_mode_start


; ---------- 32-BIT MODE ----------

bits 32

protected_mode_start:

    mov ax, DATA_SEG
    mov ds, ax
    mov es, ax
    mov fs, ax
    mov gs, ax
    mov ss, ax

    mov esp, 0x90000

    ; Display PROTECTED MODE on VGA text memory
    ; Display PROTECTED MODE in the centre of the screen

mov esi, protected_message
mov edi, 0xB87C2
mov ah, 0x0A

.print:
    lodsb
    cmp al, 0
    je .halt

    mov [edi], ax
    add edi, 2
    jmp .print
    
.halt:
    cli
    hlt
    jmp .halt

protected_message:
    db 'PROTECTED MODE', 0