.extern printf

.global main

.section .rodata
    message: .asciz "This is from a loop and counter is: %i\n"

.text

main:
    stp  x29, x30, [sp, #16]!
    mov  x29, sp
    sub  sp, sp, #0x10
    // counter .word [x29, #-4]

    mov  w0, #5
    str  w0, [x29, #-4] // counter
loopStart:
    ldr  w0, [x29, #-4] // counter
    add  w0, w0, #1
    str  w0, [x29, #-4] // counter

    adrp x0, message
    add  x0, x0, :lo12: message
    ldr  w1, [x29, #-4] // counter
    bl   printf

    ldr  w0, [x29, #-4] // counter
    cmp  w0, #5
    b.lt loopStart

loopEnd:
    mov  w0, #0
    mov  sp, x29
    ldp  x29, x30, [sp], #16
    ret

// assembly instructions
// as -o lesson19.o lesson19.asm
// gcc -o lesson19 lesson19.o