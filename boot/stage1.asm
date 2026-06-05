BITS 16
ORG 0x7C00

start:
    cli
    xor ax, ax
    mov ds, ax
    mov es, ax
    mov ss, ax
    mov sp, 0x7C00
    sti

    mov ax, 0x2401
    int 0x15

load_stage2:
    mov ah, 0x02
    mov al, 4           ; just 4 sectors = 2KB, stage2 only
    mov ch, 0
    mov cl, 2
    mov dh, 0
    mov dl, 0x80
    mov bx, 0x7E00
    int 0x13
    jc disk_error

    jmp 0x7E00

disk_error:
    mov ah, 0x0E
    mov al, 'E'
    int 0x10
    jmp $

times 510-($-$$) db 0
dw 0xAA55