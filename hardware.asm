


cpu_command:
    push ax
    push bx
    push cx
    push dx
    push si

    mov si, cpu_message
    call print_string
    call print_newline

    xor eax, eax
    cpuid

    ; CPUID vendor string: EBX, EDX, ECX
    mov [cpu_vendor], ebx
    mov [cpu_vendor + 4], edx
    mov [cpu_vendor + 8], ecx
    mov byte [cpu_vendor + 12], 0

    mov si, cpu_vendor
    call print_string
    call print_newline

    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret


;
mem_command:
    push ax
    push si

    mov si, mem_message
    call print_string

    int 0x12             ; AX = memory size in KB
    call print_decimal

    mov si, kb_message
    call print_string
    call print_newline

    pop si
    pop ax
    ret





; ==========================================
; DISK COMMAND - Coloured BIOS Diagnostics
; ==========================================

disk_command:
    push ax
    push bx
    push cx
    push dx
    push si

    ; Display checking message
    mov si, disk_message
    mov bl, 0x0E          ; Yellow
    call print_colored_string
    call print_newline

    ; Check actual boot drive
    mov ah, 0x08
    mov dl, [boot_drive_stage2]
    int 0x13

    jc .disk_error

    ; Success message
    mov si, disk_found
    mov bl, 0x0A          ; Green
    call print_colored_string
    call print_newline
    jmp .disk_done

.disk_error:
    ; Error message
    mov si, disk_not_found
    mov bl, 0x0C          ; Red
    call print_colored_string
    call print_newline

.disk_done:
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret



reboot_command:
    mov si, reboot_message
    call print_string
    call print_newline

    int 0x19

    cli
.halt:
    hlt
    jmp .halt





cpu_message:
    db 'CPU Vendor: ', 0

cpu_vendor:
    times 13 db 0

mem_message:
    db 'Conventional Memory: ', 0

kb_message:
    db ' KB', 0

disk_message:
    db 'Checking BIOS Hard Disk...', 0

disk_found:
    db 'Hard Disk Detected!', 0

disk_not_found:
    db 'Hard Disk Not Detected!', 0

reboot_message:
    db 'Restarting ToyOS...', 0

boot_drive_stage2:
    db 0