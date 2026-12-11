.model compact
.stack; default 1024
.data
.code
    sub sp, 16
    mov byte ptr [bp-1], "A"
;   mov byte ptr ss:[bp-1], "A"    The line above is really this
    mov bx, bp
    dec bx

    ; broken because [bx] is really ds:[bx]
    mov ah, 02h; print character to console
    mov dl, byte ptr [bx]
    int 21h

    ; working because now we are far pointing
    mov ah, 02h; print character to console
    mov dl, byte ptr ss:[bx]
    int 21h

    mov ax, 4C00h; ah=4C al=00
    int 21h
end

; assembly instructions
; use BAT file with MASM for 8086