.extern fputs
.extern fgets
.extern atoi
.extern stdin
.extern stdout

.global main

.section .rodata
    openingMessage: .ascii "1 being the worst and 5 being the best, what kinda day are you having?\n"
                    .asciz "$> "
    messageOne:     .asciz "Worst day.\n"
    messageTwo:     .asciz "Bad day.\n"
    messageThree:   .asciz "The day is okay.\n"
    messageFour:    .asciz "Nice day.\n"
    messageFive:    .asciz "Best day.\n"
    messageSix:     .asciz "Invalid number.\n"

.text

main:
    stp  x29, x30, [sp, #-16]!
    mov  x29, sp
    sub  sp,  sp, #0x110
    // szOption .byte [x29, #-256]
    // option   .word [x29, #-260]

    adrp x0, openingMessage
    add  x0, x0, :lo12:openingMessage
    adrp x1, :got:stdout
    ldr  x1, [x1, :got_lo12:stdout]
    ldr  x1, [x1]
    bl   fputs

    sub  x0, x29, #256 // szOption
    mov  x1, #256
    adrp x2, :got:stdin
    ldr  x2, [x2, :got_lo12:stdin]
    ldr  x2, [x2]
    bl   fgets

    sub  x0, x29, #256 // szOption
    bl   atoi
    sub  x1, x29, #260 // option
    str  w0, [x1]

    sub  x0, x29, #260 // option
    ldr  w0, [x0]
    cmp  w0, 1
    b.ne ifChainTwo

    adrp x0, messageOne
    add  x0, x0, :lo12:messageOne
    adrp x1, :got:stdout
    ldr  x1, [x1, :got_lo12:stdout]
    ldr  x1, [x1]
    bl   fputs
    b    ifChainEnd

ifChainTwo:
    sub  x0, x29, #260 // option
    ldr  w0, [x0]
    cmp  w0, 2
    b.ne ifChainThree

    adrp x0, messageTwo
    add  x0, x0, :lo12:messageTwo
    adrp x1, :got:stdout
    ldr  x1, [x1, :got_lo12:stdout]
    ldr  x1, [x1]
    bl   fputs
    b    ifChainEnd

ifChainThree:
    sub  x0, x29, #260 // option
    ldr  w0, [x0]
    cmp  w0, 3
    b.ne ifChainFour

    adrp x0, messageThree
    add  x0, x0, :lo12:messageThree
    adrp x1, :got:stdout
    ldr  x1, [x1, :got_lo12:stdout]
    ldr  x1, [x1]
    bl   fputs
    b    ifChainEnd

ifChainFour:
    sub  x0, x29, #260 // option
    ldr  w0, [x0]
    cmp  w0, 4
    b.ne ifChainFive

    adrp x0, messageFour
    add  x0, x0, :lo12:messageFour
    adrp x1, :got:stdout
    ldr  x1, [x1, :got_lo12:stdout]
    ldr  x1, [x1]
    bl   fputs
    b    ifChainEnd

ifChainFive:
    sub  x0, x29, #260 // option
    ldr  w0, [x0]
    cmp  w0, 5
    b.ne ifChainSix

    adrp x0, messageFive
    add  x0, x0, :lo12:messageFive
    adrp x1, :got:stdout
    ldr  x1, [x1, :got_lo12:stdout]
    ldr  x1, [x1]
    bl   fputs
    b    ifChainEnd

ifChainSix:
    adrp x0, messageSix
    add  x0, x0, :lo12:messageSix
    adrp x1, :got:stdout
    ldr  x1, [x1, :got_lo12:stdout]
    ldr  x1, [x1]
    bl   fputs

ifChainEnd:
    mov  w0, #0
    mov  sp, x29
    ldp  x29, x30, [sp], #16
    ret

// assembly instructions
// as -o lesson20.o lesson20.asm
// gcc -o lesson20 lesson20.o