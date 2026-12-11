.model tiny
.stack; default 1024
.data
    message db "Hello world!"
            db 0Ah, 0Dh
            db "$"

.code
    ; get the data segment address set in the DS register
    mov ax, @data
    mov ds, ax

    mov ah, 09h; print string to console
    lea dx, message
    int 21h; call DOS kernel

    mov ah, 4Ch; terminate program
    mov al, 00h; no errors
    int 21h
end

; assembly instructions
; use BAT file with MASM for 8086