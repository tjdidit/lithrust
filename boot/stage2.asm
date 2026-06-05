BITS 16
ORG 0x7E00

s2:
    ; Print sector info before attempting load
    mov ah, 0x0E
    mov al, 'L'         ; 'L' = about to Load
    int 0x10

    mov ah, 0x02
    mov al, 32
    mov ch, 0
    mov cl, 6
    mov dh, 0
    mov dl, 0x80
    mov bx, 0x1000
    mov es, bx
    xor bx, bx
    int 0x13
    jc disk_error

    mov ah, 0x0E
    mov al, 'D'         ; 'D' = Done loading
    int 0x10
    
    ; Restore ES
    xor bx, bx
    mov es, bx

    jmp setup_gdt

disk_error:
    ; AH contains the BIOS error code after failed Int 13h
    ; Print it as two hex digits
    push ax             ; save error code

    mov ah, 0x0E
    mov al, 'K'         ; 'K' marker so we know it's kernel load
    int 0x10

    pop ax              ; restore, AH = error code
    mov al, ah          ; move error code to AL

    ; print high nibble
    push ax
    shr al, 4
    call print_hex_nibble
    pop ax

    ; print low nibble
    and al, 0x0F
    call print_hex_nibble

    jmp $

print_hex_nibble:
    cmp al, 9
    jle .digit
    add al, 'A' - 10
    jmp .print
.digit:
    add al, '0'
.print:
    push ax
    mov ah, 0x0E
    int 0x10
    pop ax
    ret

gdt_start:
    dq 0

    dw 0xFFFF
    dw 0x0000
    db 0x00
    db 10011010b
    db 11001111b
    db 0x00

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

CODE_SEG equ 0x08
DATA_SEG equ 0x10

setup_gdt:
    cli
    lgdt [gdt_descriptor]

    mov eax, cr0
    or eax, 1
    mov cr0, eax

    jmp CODE_SEG:protected_mode_entry

BITS 32

VGA_BASE equ 0xB8000
COLS     equ 80
ROWS     equ 25
WHITE    equ 0x0F

clear_screen:
    mov edi, VGA_BASE
    mov ecx, COLS * ROWS
    mov ax, (WHITE << 8) | ' '
    rep stosw
    ret

print_string:
    mov edi, VGA_BASE
    shl edx, 1
    add edi, edx
.loop:
    lodsb
    test al, al
    jz .done
    mov ah, WHITE
    mov [edi], ax
    add edi, 2
    jmp .loop
.done:
    ret

; copy kernel from 0x10000 to 0x100000
copy_kernel:
    mov esi, 0x10000    ; source: where we loaded it in real mode
    mov edi, 0x100000   ; destination: 1MB mark
    mov ecx, 0x4000     ; copy 16KB (32 sectors worth), in dwords = 0x4000
    rep movsd
    ret

protected_mode_entry:
    mov ax, DATA_SEG
    mov ds, ax
    mov es, ax
    mov fs, ax
    mov gs, ax
    mov ss, ax
    mov esp, 0x90000

    call clear_screen

    mov esi, msg_boot
    mov edx, 0
    call print_string

    call copy_kernel

    mov esi, msg_jump
    mov edx, COLS
    call print_string

    call 0x100000

    mov esi, msg_halt
    mov edx, COLS * 2
    call print_string
    jmp $

msg_boot: db 'Loading kernel...', 0
msg_jump: db 'Jumping to kernel!', 0
msg_halt: db 'Kernel returned!',  0

times 2048-($-$$) db 0