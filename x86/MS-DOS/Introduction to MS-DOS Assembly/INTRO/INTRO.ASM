.model tiny
.stack; default 1024

.data
    message db "Hello world!"
            db 0Ah, 0Dh
            db "$"

.code
    ; get the address of the data segment and set into the DS register
    mov ax, @data
    mov ds, ax

    mov ah, 09h; print $ terminated string to console
    lea dx, message
    int 21h; call DOS kernel

    mov ah, 4Ch; terminate the program
    mov al, 00h; no errors (error code)
    int 21h

end