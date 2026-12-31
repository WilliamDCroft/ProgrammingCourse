extern ExitProcess : proc
extern WriteFile   : proc
extern GetStdHandle: proc
extern puts        : proc

.data
    message       db "Hello world!", 0Ah
    messageLength equ $ - message
.code

; argc ecx
; argv rdx
main proc
    push rbx
    push rsi
    push rdi
    sub rsp, 20h

    mov esi, ecx; argc
    mov rdi, rdx; argv
    xor ebx, ebx; i
mainLoop:
    cmp ebx, esi
    jge mainLoopEnd
    mov rcx, [rdi + rbx * 8]; argv[i]
    call puts
    inc ebx
    jmp mainLoop
mainLoopEnd:
    xor eax, eax

    add rsp, 20h
    pop rdi
    pop rsi
    pop rbx
    ret
main endp

end