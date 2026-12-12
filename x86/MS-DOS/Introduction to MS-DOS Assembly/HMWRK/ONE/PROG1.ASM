.model tiny
.stack; default 1024
.data
    number db 5 dup (?) ; max is 65535 which is 5 digits
           db 0Ah, 0Dh
           db "$"

.code 
    mov ax, @data
    mov ds, ax

    mov ax, 1
    call printNumber

    mov ax, 12
    call printNumber

    mov ax, 123
    call printNumber

    mov ax, 1234
    call printNumber

    mov ax, 12345
    call printNumber

    mov ax, 4C00h
    int 21h

; number ax
printNumber:
    push bp
    ; cdelc BP, SI, DI, DS, SS, SP
    push di
    mov bp, sp

    ; clear number to all zeros since DOS doesn't have page protection
    mov byte ptr [number], 0
    mov byte ptr [number+1], 0
    mov byte ptr [number+2], 0
    mov byte ptr [number+3], 0
    mov byte ptr [number+4], 0

;   get ready to count from 0 and multiply by 10. dx will be offset from number
    xor cx, cx
    mov bx, 10
    xor di, di
itoaLoop:
    ; divide by 10, push remainder to stack, increment count
    xor dx, dx
    div bx
    push dx
    inc cx
    cmp ax, 0
    je itoaPartTwo
    jmp itoaLoop

itoaPartTwo:
    ; keep poping off the stack until cx is 0
    cmp cx, 0
    je itoaEnd
    pop ax
    add al, "0"
    mov byte ptr [number+di], al
    inc di; move to next byte in number
    dec cx; count down
    jmp itoaPartTwo

itoaEnd:
    ; print
    mov ah, 09h
    lea dx, number
    int 21h

    mov sp, bp
    pop di
    pop bp
    ret
end

; assembly instructions
; use BAT file with MASM for 8086