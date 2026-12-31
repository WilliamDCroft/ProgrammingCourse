extern ExitProcess    : proc
extern WriteFile      : proc
extern GetStdHandle   : proc
extern GetCommandLineA: proc
extern main           : proc

; write a byte unless we're only counting (r8 = 0)
mainCRTStartup_EMIT macro value
    local mainCRTStartup_EMITSkip
    cmp r8, 0; argv
    je mainCRTStartup_EMITSkip
    mov byte ptr [r9], value; stringArena
    inc r9; stringArena
mainCRTStartup_EMITSkip:
ENDM

; write all literal backslashes
mainCRTStartup_FLUSH macro
    local mainCRTStartup_EMITDoLoop, mainCRTStartup_EMITEnd
mainCRTStartup_EMITDoLoop:
    cmp rdi, 0; backslashes
    je mainCRTStartup_EMITEnd
    mainCRTStartup_EMIT 5Ch; backslash
    dec rdi; backslashes
    jmp mainCRTStartup_EMITDoLoop
mainCRTStartup_EMITEnd:
ENDM



.data
    message       db "Hello world!", 0Ah
    messageLength equ $ - message

.data?
    iobuffer db 4096 dup (?)

.code

mainCRTStartup proc
    sub rsp, 28h; shadow space for call and align after jump

    mov rax, gs:[60h]; Pointer to the PEB
    mov rax, [rax + 20h]; Pointer to the ProcessParameters
    movzx r12d, word ptr [rax+70h]; CommandLine UNICODE_STRING, specifically the length
    shr r12d, 1; divide by two to get the real number of chars
    mov rsi, [rax+78h] ; CommandLine.Buffer

    ; get argc
    ; pass 1: count only
    mov rcx, rsi; command line buffer
    mov rdx, r12; number of words (characters)
    xor r8d, r8d; Count Only Mode
    xor r9d, r9d; NULL in Count Only Mode
    call mainCRTStartupParse
    mov r13, rax; argc

    ; reserve (argc+1) pointers + (n+1) string bytes
    ; lea trick, use for pointer math without a dereference
    ; windows doesn't commit the full stack, so we need to do it in chunks
    lea rax, [r13 * 8 + 8]; argc * pointerSize + pointerSize
    lea rax, [rax + r12 + 1 + 15 + 20h]; number of words (characters)
    and rax, -16
mainCRTStartupProbe:
    cmp rax, 1000h
    jb mainCRTStartupProbeEnd
    sub rsp, 1000h
    cmp byte ptr [rsp], 0; read the byte so windows commits the stack into real memory
    sub rax, 1000h
    jmp mainCRTStartupProbe
mainCRTStartupProbeEnd:
    sub rsp, rax
    cmp byte ptr [rsp], 0; read the byte so windows commits the stack into real memory
    lea rbx, [rsp + 20h]

    ; copy bytes
    mov rcx, rsi; command line buffer
    mov rdx, r12; nuber of words (characters)
    mov r8, rbx; argv location
    lea r9, [rbx + r13 * 8 + 8]; copy location for copying to the stack. 
    call mainCRTStartupParse

    mov rcx, r13                    ; argc
    mov rdx, rbx                    ; argv
    call main

    mov ecx, eax
    call ExitProcess
mainCRTStartup endp


; commandLineBuffer rcx
; numberOfWords     rdx
; argv              r8 (NULL = count only mode)
; stringArena       r9
;
; returns argc in rax
mainCRTStartupParse PROC
    push rbx
    push rsi
    push rdi
    push r12
    ; index          r10
    ; argc           r11
    ; quoteMode      ebx
    ; currentlyInArg esi
    ; backslashes    rdi
    ; isOdd          r12d

    xor r10d, r10d; index
    xor ebx, ebx; quoteMode
    mov r11d, 1; argc (the program name is always included)
    cmp r8, 0
    je mainCRTStartupParseProgramName
    mov [r8], r9                    ; argv[0], stringArena

mainCRTStartupParseProgramName:
    ; program name never follows backslash rules (no need)
    cmp r10, rdx; index, numberOfWords
    jae mainCRTStartupParseProgramNameEnd
    ; scroll and test character
    movzx eax, word ptr [rcx + r10 * 2]; commandLineBuffer + index * wordSize
    inc r10; index
    cmp ax, 22h; "
    jne mainCRTStartupParseProgramNameNotAQuoteSkip
    xor ebx, 1; quoteMode (engage)
    jmp mainCRTStartupParseProgramName
mainCRTStartupParseProgramNameNotAQuoteSkip:
    ; if we are in quote mode, white space doesn't matter
    cmp ebx, 0; quoteMode
    jne mainCRTStartupParseProgramNameWriteChar
    cmp ax, 20h; space
    je mainCRTStartupParseProgramNameEnd
    cmp ax, 9h; tab
    je mainCRTStartupParseProgramNameEnd
mainCRTStartupParseProgramNameWriteChar:
    mainCRTStartup_EMIT al
    jmp mainCRTStartupParseProgramName
mainCRTStartupParseProgramNameEnd:
    mainCRTStartup_EMIT 0; terminate argv[0]
    xor ebx, ebx; quoteMode
    xor esi, esi; currentlyInArg
    xor edi, edi; backSlashes

mainCRTStartupParseArgsLoop:
    cmp r10, rdx; index, numberOfWords
    jae mainCRTStartupParseArgsLoopEnd
    movzx eax, word ptr [rcx + r10 * 2]; ; commandLineBuffer + index * wordSize
    inc r10; index

    ; ; if we are in quote mode, white space doesn't matter
    cmp ebx, 0; quoteMode
    jne mainCRTStartupParseArgsLoopWhiteSpaceSkip
    cmp ax, 20h; space
    je mainCRTStartupParseArgsLoopWhiteSeparator
    cmp ax, 9h; tab
    je mainCRTStartupParseArgsLoopWhiteSeparator

mainCRTStartupParseArgsLoopWhiteSpaceSkip:
    cmp esi, 0; ; currentlyInArg
    jne mainCRTStartupParseArgsLoopCheckSlashes
    mov esi, 1; currentlyInArg (engage)
    cmp r8, 0; r8 (NULL = count only mode)
    je mainCRTStartupParseArgsLoopCountOnlySkip
    mov [r8 + r11 * 8], r9; [argv + argc * pointerSize], stringArena
mainCRTStartupParseArgsLoopCountOnlySkip:
    inc r11; argc

mainCRTStartupParseArgsLoopCheckSlashes:
    cmp ax, 5Ch; backslash
    jne mainCRTStartupParseArgsLoopNotASlashSkip
    inc rdi; backslashes
    jmp mainCRTStartupParseArgsLoop

mainCRTStartupParseArgsLoopNotASlashSkip:
    cmp ax, 22h; "
    jne mainCRTStartupParseArgsLoopRealBackSlash
    mov r12d, edi; isOdd, backslashes
    and r12d, 1; was the count odd?
    shr rdi, 1; divide backslashes by 2
    mainCRTStartup_FLUSH; print backslashes
    cmp r12d, 0
    jne mainCRTStartupParseArgsLoopLiteralQuote
    cmp ebx, 0; quoteMode
    je mainCRTStartupParseArgsLoopToggleQuoteMode
    cmp r10, rdx; index, numberOfWords
    jae mainCRTStartupParseArgsLoopToggleQuoteMode
    cmp word ptr [rcx + r10 * 2], 22h; [commandLineBuffer + index * wordSize], "
    jne mainCRTStartupParseArgsLoopToggleQuoteMode
    inc r10; index
mainCRTStartupParseArgsLoopLiteralQuote:
    mainCRTStartup_EMIT 22h; "
    jmp mainCRTStartupParseArgsLoop
mainCRTStartupParseArgsLoopToggleQuoteMode:
    xor ebx, 1; quoteMode (xor 1 will toggle)
    jmp mainCRTStartupParseArgsLoop

mainCRTStartupParseArgsLoopRealBackSlash:
    ; all backslashes at this point are literal, so print them
    mainCRTStartup_FLUSH
    mainCRTStartup_EMIT al
    jmp mainCRTStartupParseArgsLoop

mainCRTStartupParseArgsLoopWhiteSeparator:
    cmp esi, 0; currentlyInArg
    je mainCRTStartupParseArgsLoop
    mainCRTStartup_FLUSH
    mainCRTStartup_EMIT 0
    xor esi, esi; currentlyInArg
    jmp mainCRTStartupParseArgsLoop

mainCRTStartupParseArgsLoopEnd:
    cmp esi, 0; currentlyInArg
    je mainCRTStartupParseArgsTerminateArgv
    mainCRTStartup_FLUSH
    mainCRTStartup_EMIT 0
mainCRTStartupParseArgsTerminateArgv:
    cmp r8, 0; argv
    je mainCRTStartupParseArgsEnd
    mov qword ptr [r8 + r11 * 8], 0; [argv + argc * pointerSize], NULL TERMINATOR
mainCRTStartupParseArgsEnd:
    mov rax, r11; return argc
    pop r12
    pop rdi
    pop rsi
    pop rbx
    ret
mainCRTStartupParse ENDP


memcpy proc
    ; Leaf function, no invocation or shadow space needed
    ; preserve registers only, no frame needed
    push rdi
    push rsi
    
    mov rax, rcx

    mov rdi, rcx
    mov rsi, rdx
    mov rcx, r8
    rep movsb

    pop rsi
    pop rdi
    ret
memcpy endp

strlen proc
    ; Leaf function, no invocation or shadow space needed
    ; preserve registers only, no frame needed
    push rdi

    mov rdi, rcx
    mov al, 0
    mov rcx, 0FFFFFFFFFFFFFFFFh
    repne scasb
    not rcx
    dec rcx

    mov rax, rcx

    pop rdi
    ret
strlen endp

; str rcx
puts proc
    push rbp
    mov rbp, rsp
    sub rsp, 40h
    ; stringLength  dword ptr [rbp - 4]
    ; str           qword ptr [rbp - 12]
    ; nBytesWritten dword ptr [rbp - 16]
    mov qword ptr [rbp - 12], rcx; str

    call strlen
    mov dword ptr [rbp - 4], eax; stringLength

    lea rcx, iobuffer
    mov rdx, qword ptr [rbp - 12]; str
    mov r8, rax
    call memcpy

    mov eax, dword ptr [rbp - 4]; stringLength
    lea rdx, iobuffer
    mov byte ptr [rdx + rax], 10

    mov rcx, -11
    call GetStdHandle

    mov rcx, rax
    lea rdx, iobuffer
    mov r8d, dword ptr [rbp - 4]; stringLength
    inc r8d
    lea r9, [rbp - 16]; nBytesWritten
    mov qword ptr [rsp + 32], 0; LPOVERLAPPED
    call WriteFile

    mov eax, dword ptr [rbp - 16]; nBytesWritten

    mov rsp, rbp
    pop rbp
    ret
puts endp

; str rcx
atoi proc
    ; Leaf function, no invocation or shadow space needed
    ; preserve registers only, no frame needed
    push rbx
    push rdi

    mov rdi, rcx

    mov eax, 0
    mov ebx, 10
atoiLoop:
    cmp byte ptr [rdi], 0
    je atoiLoopEnd

    xor edx, edx
    mul ebx
    movzx ecx, byte ptr [rdi]
    sub cl, '0'
    add eax, ecx

    inc rdi

    jmp atoiLoop

atoiLoopEnd:
    pop rdi
    pop rbx
    ret
atoi endp

; value ecx
; str   rdx
; n     r8
secure_itoa proc
    push rbp
    mov rbp, rsp
    sub rsp, 40h
    ; value dword ptr [rbp - 4]
    ; str   qword ptr [rbp - 12]
    ; n     qword ptr [rbp - 20]
    push rbx
    push rdi
    push rsi

    mov dword ptr [rbp - 4], ecx; value
    mov qword ptr [rbp - 12], rdx; str
    mov qword ptr [rbp - 20], r8; n

    mov rdi, qword ptr [rbp - 12]; str
    mov esi, dword ptr [rbp - 20]; n

    ; Return immediately if buffer size n <= 1 (no space for digits + null terminator)
    cmp esi, 0
    jle secItoaExit

    cmp esi, 1
    je secItoaLoopTwoEnd

    mov eax, dword ptr [rbp - 4]; value
    mov rcx, 0
    mov ebx, 10

    ; if value is 0, handle this special case
    cmp eax, 0
    jne secItoaLoopOne
    push 0000000000000000h
    inc rcx
    jmp secItoaLoopOneEnd

secItoaLoopOne:
    cmp eax, 0
    je secItoaLoopOneEnd

    xor rdx, rdx
    div ebx
    push rdx
    inc rcx

    jmp secItoaLoopOne

secItoaLoopOneEnd:
    dec esi; n

secItoaLoopTwo:
    cmp rcx, 0
    jle secItoaLoopTwoEnd
    pop rax
    dec rcx

    cmp esi, 0; n
    jle secItoaLoopTwo

    add al, '0'
    mov byte ptr [rdi], al; str
    inc rdi
    dec esi
    jmp secItoaLoopTwo

secItoaLoopTwoEnd:
    mov byte ptr [rdi], 0

secItoaExit:
    pop rsi
    pop rdi
    pop rbx
    mov rsp, rbp
    pop rbp

    ret
secure_itoa endp

end