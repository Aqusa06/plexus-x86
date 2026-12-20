bits 16
org 0x7E00
  


stage2_start:
    cli

    xor ax, ax
    mov ds, ax
    mov [boot_drive_stage2], dl
    mov es, ax
    mov ss, ax
    mov sp, 0x7C00

    sti

    ; Clear screen
    call clear_screen

    ; Centre title - row 4, column 29
    mov ah, 0x02
    mov bh, 0
    mov dh, 4
    mov dl, 29
    int 0x10

    mov si, plexus_title
    mov bl, 0x0F
    call print_colored_string
    call print_newline

    ; Subtitle
    mov ah, 0x02
    mov bh, 0
    mov dh, 6
    mov dl, 12
    int 0x10

    mov si, plexus_subtitle
    mov bl, 0x08
    call print_colored_string

    ; Boot status 1
mov ah, 0x02
mov bh, 0
mov dh, 10
mov dl, 20
int 0x10

mov si, boot_status_1
mov bl, 0x0A
call print_colored_string


; Boot status 2
mov ah, 0x02
mov bh, 0
mov dh, 11
mov dl, 20
int 0x10

mov si, boot_status_2
mov bl, 0x0A
call print_colored_string


; Boot status 3
mov ah, 0x02
mov bh, 0
mov dh, 12
mov dl, 20
int 0x10

mov si, boot_status_3
mov bl, 0x0A
call print_colored_string

    ; Shell instruction
    mov ah, 0x02
    mov bh, 0
    mov dh, 16
    mov dl, 20
    int 0x10

    mov si, shell_instruction
    mov bl, 0x07
    call print_colored_string
    call print_newline

    ; Start command shell
    call keyboard_inputs

hang:
    jmp hang



     print_string:

     
      print_loop:
        
         mov al, [si]    
         cmp al, 0
         je done  


         mov ah, 0x0E
         int 0x10


         inc si
         jmp print_loop
     

     done:
           ret


        print_newline:
           mov ah, 0x0E


           mov al, 0x0D
           int 0x10

           mov al, 0x0A
           int 0x10

        ret   

        clear_screen:

        mov ah, 0x06
        mov al, 0x00

        mov bh, 0x07
        mov cx, 0x0000
        mov dx, 0x184F

        int 0x10

        ret

        set_cursor:

        mov ah, 0x02
        mov bh, 0
        mov dh, 10
        mov dl, 20

        int 0x10

        ret

        print_hex:

        push bx
        mov bx, ax


        ; first digit 
        mov ax, bx
        shr ax, 12
        and al, 0x0F
        call print_hex_digit

        ; second digit
        mov ax, bx
        shr ax, 8
        and al, 0x0F
        call print_hex_digit
            
      ; third digit
        mov ax, bx
        shr ax, 4
        and al, 0x0F
       call print_hex_digit

       ; fourth digit
        mov ax, bx
        and al, 0x0F
        call print_hex_digit

        pop bx
        ret

        print_hex_digit:

        cmp al, 10
        jl digit_number


        sub al, 10
        add al, 'A'
        jmp print_digit


        digit_number:
         add al, '0'

        print_digit:
        mov ah, 0x0E
        int 0x10
        ret


        print_decimal:
        xor cx, cx 
        mov bx, 10
      
      divide_loop:
       
       xor dx, dx
       div bx


       push dx
       inc cx

       cmp ax, 0
       jne divide_loop

     print_number:

     pop dx

     add dl, '0'
     mov al, dl

     mov ah, 0x0E
     int 0x10

     loop print_number

     ret

    print_keys:
    .loop:
    mov ah, 0x00
    int 0x16          ;AH=SCAN CODE , AL= ASCII

    mov dl, ah

    cmp al, 0x00
    je .lookup
    cmp al, 0x0E           ;arrows on may keyboards
    je .lookup
    cmp al, 0x20            ; esc enter backspace tab
    jb .lookup


    mov ah, 0x0E           ; normal printable character
    int 0x10
    jmp .loop


    .lookup:
    mov si, special_key_table
    
    .find:
    cmp byte [si], 0xFF  ;end of table , unknown key
    je .loop
    cmp [si], dl   ;scan code match
    je .found
    add si, 3      ;each entry 3 bytes dw + db
    jmp .find


    .found:
    mov si, [si + 1]      ;address of the message
    call print_string
    jmp .loop

    special_key_table:
        db 0x01
    dw esc_msg
    db 0x3B
    dw f1_msg
    db 0x3C
    dw f2_msg
    db 0x3D
    dw f3_msg
    db 0x3E
    dw f4_msg
    db 0x48
    dw up_msg
    db 0x4B
    dw left_msg
    db 0x4D
    dw right_msg
    db 0x50
    dw down_msg
    db 0x1C
    dw enter_msg
    db 0x0E
    dw bksp_msg
    db 0x53
    dw del_msg
    db 0xFF                 ; terminator
    dw 0

esc_msg:   db "[ESC]", 0
f1_msg:    db "[F1]", 0
f2_msg:    db "[F2]", 0
f3_msg:    db "[F3]", 0
f4_msg:    db "[F4]", 0
up_msg:    db "[UP]", 0
left_msg:  db "[LEFT]", 0
right_msg: db "[RIGHT]", 0
down_msg:  db "[DOWN]", 0
enter_msg: db "[ENTER]", 0
bksp_msg:  db "[BKSP]", 0
del_msg:   db "[DEL]", 0






keyboard_inputs:


mov si, prompt_text
mov bl, 0x0B
call print_colored_string

mov di, command_buffer
mov cx, 0

.read_key:
mov ah, 0x00
int 0x16

cmp al, 0x0D
je .enter

cmp al, 0
je .read_key

cmp al, 0x08
je .backspace

cmp cx, 31
jae .read_key

mov [di], al
inc di
inc cx

mov ah, 0x0E
int 0x10



jmp .read_key    ;so teh shell keeps accepting char until enter is pressed 
   
.enter:
  mov byte [di], 0
  call print_newline
  call command_lookup
  jmp keyboard_inputs
  

  
 .backspace:

  cmp cx, 0
  je  .read_key     ;nothing to delete


  dec di            ;move back on position
  dec cx            ;reduce  character count
  mov byte[di], 0


  push cx
  push di

  mov ah, 0x0E
  mov al, 0x08   ;move cursor to left
  int 0x10

  mov ah, 0x0E
  mov al, 0x20   ;print a space
  int 0x10

  mov ah, 0x0E
  mov al, 0x08   ;move cursor to left again
  int 0x10 

  pop cx
  pop di

  jmp  .read_key
  


  help_name:
  db 'help', 0

  clear_name:
  db 'clear', 0
   
   about_name:
   db 'about', 0


   cpu_name:  
    db 'cpu', 0

   mem_name:   
    db 'mem', 0

  disk_name:  
   db 'disk', 0

  reboot_name:
   db 'reboot', 0



command_table:
      dw help_name, help_command
      dw clear_name, clear_command   
      dw about_name, about_command
      dw cpu_name, cpu_command
      dw mem_name, mem_command
      dw disk_name, disk_command
      dw reboot_name, reboot_command
      dw pmode_name, pmode_command
      dw 0, 0 



command_lookup:

mov si, command_table

.next_command:
  mov bx, [si] 
  cmp bx, 0  
  je unknown_command

mov bp, [si+2] ; Gets help_command add

mov di, command_buffer

.compare_character:
  mov al, [bx] 
  mov dl, [di]

  cmp al, dl
  jne .not_equal

  cmp al, 0
  je .matched

  inc bx
  inc di
  jmp .compare_character

 .not_equal:
  add si, 4
  jmp .next_command

 .matched:
   call bp
   ret

unknown_message:
 db 'unknown command' , 0

unknown_command:
    mov si, unknown_message
    mov bl, 0x0C
    call print_colored_string
    call print_newline
    ret
 
  .print:
    mov al, [si]
    cmp al, 0
    je .done

    mov ah, 0x0E
    int 0x10

    inc si
    jmp .print

  .done:
    ret   

   help_message:
    db 'help' , 13, 10
    db 'clear', 13, 10
    db 'about' , 0

  help_command:

  mov si, help_message

  .print_help:

   mov al, [si] 
   cmp al, 0
   je .help_done

   mov ah, 0x0E
   int 0x10

   inc si
   jmp .print_help

  .help_done:
    ret  

  clear_command:
      mov ah, 0x06
      mov al, 0       ; clear entire window
      mov bh, 0x07    ; normal text attribute 
      mov ch, 0       ; top row 
      mov cl, 0       ; left column
      mov dh, 24      ; bottom row 
      mov dl, 79      ; right column
      int 0x10


      mov ah, 0x02    ; set cursor position
      mov bh, 0       ; page 0
      mov dx, 0       ; row 0 , column 0 
      int 0x10

      ret  

   


    about_message:

    db 'PLEXUS X86', 13, 10
    db 'Multistage Bare-Metal Bootloader', 13, 10
    db 'Version: 1.0', 13, 10
    db 'Architecture: x86', 13, 10
    db 'Stage 1: BIOS Bootloader', 13, 10
    db 'Stage 2: Disk-Loaded Stage', 13, 10
    db 'Hardware Diagnostics: Supported', 13, 10
    db 'CPU Mode: 16-bit Real / 32-bit Protected', 13, 10
    db 'GDT: Implemented', 13, 10
    db 'Developed using NASM Assembly', 13, 10
    db 'Purpose: Operating System Internals', 0


       

    about_command:

    mov si, about_message
    
    .print_about:

    mov al, [si]
    cmp al, 0
    je .about_done

    mov ah, 0x0E
    int 0x10

    inc si
    jmp .print_about

    .about_done:
    ret

    ; Protected Mode command

pmode_command:
    call enter_protected_mode
    ret

pmode_name:
    db 'pmode', 0









command_buffer:
     times 32 db 0

     msg1 db "HELLO",0
     msg2 db "WORLD",0
     msg3 db "SCREEN CLEARED",0
    
     stage2_test:
    db 'STAGE 2 LOADED SUCCESSFULLY!', 0


    prompt_text:
    db 'PLEXUS> ', 0



plexus_title:
    db 'PLEXUS X86', 0

plexus_subtitle:
    db 'MULTISTAGE BARE-METAL BOOTLOADER', 0

boot_status_1:
    db '[ OK ] Stage 1 bootloader executed', 0

boot_status_2:
    db '[ OK ] Stage 2 loaded from disk', 0

boot_status_3:
    db '[ OK ] Command interpreter initialized', 0

shell_instruction:
    db 'Type help to view available commands.', 0



    %include "hardware.asm"
    %include "ui.asm"
    %include "protected.asm"


