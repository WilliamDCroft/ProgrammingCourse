include CRT.INC

.data
    messageOne db "Hello world!"
    newline    db 0Ah, 0Dh, 00h
    messageTwo db "this is news"
               db 0Ah, 0Dh, 00h
    numberAsString db "456", 00h

.data?
    buffer db 6 dup (?)

.code 

; argc ax
; argv dx
main proc
    push bp
    mov bp, sp
    sub sp, 6
    ; argc word ptr [bp-2]
    ; argv word ptr [bp-4]
    ; i    word ptr [bp-6]

    mov word ptr [bp-2], ax; argc
    mov word ptr [bp-4], dx; argv

    mov ax, offset numberAsString
    mov dx, ds
    call atoi
    cmp ax, 456
    jne theEnd

    mov ax, offset messageOne
    mov dx, ds
    call strlen

    push ax
    mov ax, offset messageOne
    mov dx, ds
    mov bx, offset messageTwo
    mov cx, ds
    call memcpy
    add sp, 2

    mov bx, 65123
    mov ax, offset buffer
    mov dx, ds
    mov cx, 6
    call itoa_s

    mov ax, offset buffer
    mov dx, ds
    mov bx, stdout 
    call fputs

    mov ax, offset newline
    mov dx, ds
    mov bx, stdout 
    call fputs  

    mov ax, offset messageOne
    mov dx, ds
    mov bx, stdout 
    call fputs

;   for (int i = 0; i < argc; i++) {
;       fputs(argv[i], stdout);
;   }
    mov word ptr [bp-6], 0; i
forLoopOne:
    mov ax, word ptr [bp-2]; argc
    cmp word ptr [bp-6], ax; i
    jge theEnd

    mov bx, word ptr [bp-4]; argv
    mov ax, word ptr [bp-6]; I
    shl ax, 1; i * 2 as pointers are word size
    add bx, ax
    mov ax, word ptr ss:[bx]
    mov dx, ss
    mov bx, stdout
    call fputs

    mov ax, offset newline
    mov dx, ds
    mov bx, stdout 
    call fputs  

    inc word ptr [bp-6]; i
    jmp forLoopOne

theEnd:
    mov ax, 0
    mov sp, bp
    pop bp
    ret
main endp

end