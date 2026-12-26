IS_CRT equ 1
include CRT.INC
public memcpy
public strlen
public fputs
public stdin
public stdout
public stderr
public atoi
public itoa_s

_IOBUFSIZE equ 512

_IOREAD    equ 01h
_IOWRT     equ 02h

; I can make it more authentic later if I really care

.data
    _iob      FILE <0, _IOREAD>
              FILE <1, _IOWRT>
              FILE <2, _IOWRT>

    stdin     dw offset _iob
    stdout    dw offset _iob + size FILE
    stderr    dw offset _iob + (2 * size FILE)

.data?; .bss
    _iobuffer db _IOBUFSIZE dup (?)

; watcall
; pass AX, DX, BX, CX, then RTL
; pointer pass DX:AX, CX:BX
; return AX
; pointer return DX:AX
; preserve SI, DI, BP, SP, DS, SS (and DF)

.code
    cld

    mov es, word ptr ds:[2Ch]; environment segment
    xor di, di
findEnvEnd:
    ; find the double null
    cmp word ptr es:[di], 0; word pointer will find two
    je foundEnvEnd
    inc di
    jmp findEnvEnd
foundEnvEnd:
    add di, 4; skip both nulls and the count word
    mov bp, di; remember where the path starts

    ; strlen too long to save me, just do it manual
    xor al, al
    mov cx, 0FFFFh
    repne scasb
    not cx
    mov dx, cx
    dec dx; countLoopEnd adds the null back with argc
    mov cx, 1; argc preleoaded for argv[0]

    mov si, 81h; command tail
    mov bl, byte ptr [80h]; length of command tail
    xor bh, bh; quoteMode
    mov ah, 0; inside an argument check

;    xor cx, cx; argc
;    xor dx, dx; total bytes needed (chars + nulls)

countLoop:
    ; loop until we've read every byte
    cmp bl, 0
    je countLoopEnd

    mov al, [si]
    inc si
    dec bl

    ; if quote, set quote mode
    cmp al, 22h; "
    jne countLoopNotQuoteCount
    xor bh, 1; toggle quote mode
    cmp ah, 0; already in argument?
    jne countLoop
    inc cx; a quote can start an argument. Just ask reddit
    mov ah, 1
    jmp countLoop

countLoopNotQuoteCount:
    ; if we are not in quote mode, check white space 
    cmp bh, 0
    jne countLoopInsideQuotesCount
    ; if we are on a white space, skip the character
    cmp al, 20h; literal space
    je countLoopWhitespaceFound
    cmp al, 09h; tab
    je countLoopWhitespaceFound

    cmp ah, 0; Am I currently inside an argument?
    jne countLoopInsideQuotesCount
    inc cx; new argument detected, add to count
    mov ah, 1; I am inside an argument

countLoopInsideQuotesCount:
    inc dx;
    jmp countLoop

countLoopWhitespaceFound:
    mov ah, 0; I am not inside an argument
    jmp countLoop

countLoopEnd:
    ; add one null terminator per argument
    add dx, cx

; calculate and allocate stack space
    mov ax, dx; get the total bytes
    add ax, cx; add the number of pointers twice (words are two bytes)
    add ax, cx;
    add ax, 4; add NULL pointer and argc itself
    
    ; make stack aligned by rounding up and masking with 11111111 11111110
    add ax, 1
    and ax, 0FFFEh          ; keep stack word-aligned
    ; allocate
    sub sp, ax



; prepare to copy
    mov di, sp; point di at the start of the argv string arena
    mov si, bp; program path offset
    mov bp, sp; get the top of the stack
    add bp, dx; scroll it back to the start of argv[]
    ; idiom: mov es, ss
    mov ax, ss
    mov es, ax

    mov ss:[bp], di; argv[0]
    add bp, 2
    push ds; preserve (we've already allocated copy space)
    mov ds, word ptr ds:[2Ch]; environment segment
copyName:
    ; idiom: copy DS:[SI] -> ES:[DI]
    lodsb
    stosb
    ; if al == 0, break
    cmp al, 0
    jne copyName
    pop ds; restore

    mov si, 81h;command tail
    mov bl, byte ptr [80h]; command tail count
    xor bh, bh; quote mode
    mov cx, 1; current argc (not zero because prog name)
    mov ah, 1; 1 means next non space starts an argument

copyLoop:
    ; while count != 0
    cmp bl, 0
    je copyLoopEnd

    ; get character, scroll pointer, decrease count
    mov al, [si]
    inc si
    dec bl

    ; if we are at a double quote, toggle quote mode and restart loop
    cmp al, 22h; double quote
    jne copyLoopIfQuoteSkip
    xor bh, 1
    cmp ah, 1; new arg? must be a pirate
    jne copyLoop
    mov ss:[bp], di; stor pointer in argv
    add bp, 2
    inc cx
    mov ah, 0
    jmp copyLoop

copyLoopIfQuoteSkip:
    ; if we are not in quoteMode, terminate on whitespace
    cmp bh, 0
    jne copyLoopWriteChar

    cmp al, 20h; space
    je copyLoopTerminateArgument
    cmp al, 09h; tab
    je copyLoopTerminateArgument

    ; if this is the start of an argument, record argv
    cmp ah, 1
    jne copyLoopWriteChar
    
    mov ss:[bp], di; store pointer into argv
    add bp, 2; scroll stack pointer by pointer size (word)
    inc cx; increase argc
    mov ah, 0; clear new arg flag

copyLoopWriteChar:
    stosb; copy AL to ES:DI
    jmp copyLoop

copyLoopTerminateArgument:
    ; if we are inside an argument, store null terminator
    cmp ah, 1
    je copyLoop

    mov al, 0
    stosb
    mov ah, 1; next non-space starts an argument
    jmp copyLoop

copyLoopEnd:
    ; if the last argument isn't terminated yet, store null term
    cmp ah, 1
    je dontWriteNull
    mov al, 0
    stosb

dontWriteNull:
    ; write the argv final terminator
    mov word ptr ss:[bp], 0

    ; bp currently points just after the last argv pointer
    ; We need to find the start of the argv array again then push it to the stack
    mov ax, sp
    add ax, dx; dx is byte count of the stack
    mov dx, ax; argv
    mov ax, cx; argc

    ; prepare the data segment for main
    mov bx, @data
    mov ds, bx

    call main

    mov ah, 4Ch
    ; al has the return code from main
    int 21h

; dest DX:AX
; src  CX:BX
; n    word ptr [bp+12] (preservation of register count)
memcpy proc
    push bp
    push di
    push si
    push es
    push ds
    mov bp, sp

    ; 16 bit movsb == DS:SI -> ES:DI
    mov ds, cx
    mov si, bx
    mov es, dx
    mov di, ax
    mov cx, word ptr [bp+12]; n
    rep movsb

    mov sp, bp
    pop ds
    pop es
    pop si
    pop di
    pop bp
    ret
memcpy endp

; str DX:AX
strlen proc
    push di
    push es

    mov di, ax
    mov es, dx
    mov al, 0
    mov cx, 0FFFFh
    repne scasb; scan ES:DI
    not cx
    dec cx

    mov ax, cx

    pop es
    pop di
    ret
strlen endp

; str DX:AX
; fd  bx
fputs proc
    push bp
    push ds
    mov bp, sp
    sub sp, 6
    ; strseg word ptr [bp-2]
    ; str    word ptr [bp-4]
    ; fd     word ptr [bp-6]

    mov word ptr [bp-2], dx; strseg
    mov word ptr [bp-4], ax; str
    mov word ptr [bp-6], bx; fd

    call strlen

    mov cx, ax
    mov ah, 40h ; print DS:DX to the file handle
    mov bx, word ptr [bp-6]; fd
    mov bx, word ptr [bx]
    mov dx, word ptr [bp-4]; str
    mov ds, word ptr [bp-2]; strseg
    int 21h
    jnc fputsSuccess
    mov ax, -1

fputsSuccess:
    mov sp, bp
    pop ds
    pop bp
    ret
fputs endp

; str DX:AX
atoi proc
    push ds
    push di

    mov ds, dx

    mov di, ax
    xor ax, ax
    mov bx, 10
atoiLoop:
    cmp byte ptr [di], 0
    je atoiLoopEnd

    xor dx, dx
    mul bx
    mov ch, 00h
    mov cl, byte ptr [di]
    sub cl, "0"
    add ax, cx
    inc di
    jmp atoiLoop

atoiLoopEnd:
    pop di
    pop ds
    ret
atoi endp

; value bx
; str   dx:ax
; n     cx
itoa_s proc
    push bp
    push si
    push di
    push ds
    mov bp, sp
    sub sp, 6
    ; value  word ptr [bp-2]
    ; str    word ptr [bp-4]
    ; n      word ptr [bp-6]
    mov word ptr [bp-2], bx; value
    mov word ptr [bp-4], ax; str
    mov word ptr [bp-6], cx; n

    mov di, word ptr [bp-4]; str
    mov si, word ptr [bp-6]; n

    mov ds, dx

    ; Return immediately if buffer size n <= 1 (no space for digits + null terminator)
    cmp si, 0
    jle itoa_sExit

    cmp si, 1
    je itoa_sLoopTwoEnd

    mov ax, word ptr [bp-2]; value
    mov cx, 0
    mov bx, 10

    ; if value is 0, handle this special case
    cmp ax, 0
    jne itoa_sLoopOne
    xor dx, dx
    push dx
    inc cx
    jmp itoa_sLoopOneEnd

itoa_sLoopOne:
    cmp ax, 0
    je itoa_sLoopOneEnd

    xor dx, dx
    div bx 
    push dx
    inc cx

    jmp itoa_sLoopOne

itoa_sLoopOneEnd:
    dec si; n

itoa_sLoopTwo:
    cmp cx, 0
    jle itoa_sLoopTwoEnd
    pop ax
    dec cx

    ; if we are out of space, we still need to clear the stack
    cmp si, 0; n
    jle itoa_sLoopTwo

    add al, "0"
    mov byte ptr [di], al; str
    inc di
    dec si
    jmp itoa_sLoopTwo

itoa_sLoopTwoEnd:
    mov byte ptr [di], 0

itoa_sExit:
    mov sp, bp
    pop ds
    pop di
    pop si
    pop bp
    ret
itoa_s endp

end