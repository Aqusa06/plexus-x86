

; Print one character in a specified colour
; Input:
; AL = character
; BL = colour attribute

print_colored_char:
    push ax
    push bx
    push cx

    mov ah, 0x09
    mov bh, 0x00
    mov cx, 1
    int 0x10

    ; Advance cursor by one character
    mov ah, 0x03
    mov bh, 0x00
    int 0x10

    inc dl
    mov ah, 0x02
    int 0x10

    pop cx
    pop bx
    pop ax
    ret


; Print a complete string in a colour
; SI = string address
; BL = colour

print_colored_string:
    push ax
    push bx
    push si

.next:
    lodsb
    cmp al, 0
    je .done

    call print_colored_char
    jmp .next

.done:
    pop si
    pop bx
    pop ax
    ret