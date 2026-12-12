.model compact
.stack; default 1024

.code
    sub sp, 16
    mov byte ptr es:[bp-1], "A"
;   mov byte ptr ss:[bp-1], "A"
    mov bx, bp
    dec bx

    mov ah, 02h; print a single character to the console
    mov dl, byte ptr [bx]
    int 21h

    mov ah, 02h; print a single character to the console
    mov dl, byte ptr ss:[bx]
    int 21h

    add sp, 16
    mov ax, 4C00h
    int 21h

end