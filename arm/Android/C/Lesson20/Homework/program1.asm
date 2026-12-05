.extern fputs
.extern fgets
.extern atoi
.extern stdin
.extern stdout

.global main

.section .rodata
    switchTableOne:
                    .dword matchZero  - switchTableOne
                    .dword matchOne   - switchTableOne
                    .dword matchTwo   - switchTableOne
                    .dword matchThree - switchTableOne
                    .dword matchNone  - switchTableOne
    openingMessage: .ascii "Welcome to the menu.\n"
                    .ascii "Press 1 for the current weather.\n"
                    .ascii "Press 2 for appointment reminders.\n"
                    .ascii "Press 3 for a positive message.\n"
                    .ascii "Press 4 to hear a fact about beetles.\n"
                    .ascii "Type anything else to exit.\n"
                    .asciz "$> "
    messageOne:     .asciz "The weather is tornado levels of scary!\n\n"
    messageTwo:     .asciz "You have a doctors appointment on the 17th.\n\n"
    messageThree:   .asciz "You are a good person. Have a pleasent day.\n\n"
    messageFour:    .ascii "And how many times would you like to hear this fact?\n"
                    .asciz "$> "
    messageFive:    .asciz "Beatles have wings!!!\n"
    newLine:        .asciz "\n"

.text

main:
    stp  x29, x30, [sp, #-16]!
    mov  x29, sp
    sub  sp, sp, #0x110
    // szOption .byte [x29, #-256]
    // option   .word [x29, #-260]
    // i        .word [x29, #-264]

forEverLoop:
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

    // switch logic time
    sub  x0, x29, #260 // option
    ldr  w0, [x0]
    sub  w0, w0, #1
    cmp  w0, #0
    b.lt switchTableOneSetInvalid
    cmp  w0, #3
    b.gt switchTableOneSetInvalid
    b    switchTableOneChooser

switchTableOneSetInvalid:
    mov  w0, #4

switchTableOneChooser:
    mov  w1, #8
    mul  w0, w0, w1
    uxtw x0, w0

    adrp x1, switchTableOne
    add  x1, x1, :lo12:switchTableOne
    ldr  x2, [x1, x0]
    add  x1, x1, x2
    br   x1

matchZero:
    adrp x0, messageOne
    add  x0, x0, :lo12:messageOne
    adrp x1, :got:stdout
    ldr  x1, [x1, :got_lo12:stdout]
    ldr  x1, [x1]
    bl   fputs
    b    switchOneEnd

matchOne:
    adrp x0, messageTwo
    add  x0, x0, :lo12:messageTwo
    adrp x1, :got:stdout
    ldr  x1, [x1, :got_lo12:stdout]
    ldr  x1, [x1]
    bl   fputs
    b    switchOneEnd

matchTwo:
    adrp x0, messageThree
    add  x0, x0, :lo12:messageThree
    adrp x1, :got:stdout
    ldr  x1, [x1, :got_lo12:stdout]
    ldr  x1, [x1]
    bl   fputs
    b    switchOneEnd

matchThree:
    adrp x0, messageFour
    add  x0, x0, :lo12:messageFour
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

    mov  w0, #0
    sub  x1, x29, #264
    str  w0, [x1]
forLoopOne:
    sub  x0, x29, #264 // i
    ldr  w0, [x0]
    sub  x1, x29, #260 // option
    ldr  w1, [x1]
    cmp  w0, w1
    b.ge forLoopOneEnd

    adrp x0, messageFive
    add  x0, x0, :lo12:messageFive
    adrp x1, :got:stdout
    ldr  x1, [x1, :got_lo12:stdout]
    ldr  x1, [x1]
    bl   fputs

    sub  x0, x29, #264 // i
    ldr  w1, [x0]
    add  w1, w1, #1
    str  w1, [x0]
    b    forLoopOne

forLoopOneEnd:
    adrp x0, newLine
    add  x0, x0, :lo12:newLine
    adrp x1, :got:stdout
    ldr  x1, [x1, :got_lo12:stdout]
    ldr  x1, [x1]
    bl   fputs
    b    switchOneEnd

matchNone:
    b    foreverLoopExit
switchOneEnd:
    b    forEverLoop

foreverLoopExit:
    mov  w0, #0
    mov  sp, x29
    ldp  x29, x30, [sp], #16
    ret

// assembly instruction
// as -o program1.o program1.asm
// gcc -o program1 program1.o