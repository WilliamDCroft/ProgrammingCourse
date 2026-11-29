%pragma macho build_version macos,14,0

default rel

extern _fputs
extern _fgets
extern _atoi
extern ___stdinp
extern ___stdoutp

global _main

segment .data
   align 8
   switchTableOne dq matchZero, matchOne, matchTwo, matchThree, matchNone
   openingMessage db "Welcome to the menu.", 10
                  db "Press 1 for the current weather.", 10
                  db "Press 2 for appointment reminders.", 10
                  db "Press 3 for a positive message.", 10
                  db "Press 4 to hear a fact about beetles.", 10
                  db "Type anything else to exit.", 10
                  db "$> ", 0
   messageOne     db "The weather is tornado levels of scary!", 10, 10, 0
   messageTwo     db "You have a doctors appointment on the 17th.", 10, 10, 0
   messageThree   db "You are a good person. Have a pleasent day.", 10, 10, 0
   messageFour    db "And how many times would you like to hear this fact?", 10
                  db "$> ", 0
   messageFive    db "Beatles have wings!!!", 10, 0
   newLine        db 10, 0

segment .text

_main:
   push rbp
   mov rbp, rsp
   sub rsp, 110h
  ; szOption byte ptr [rbp - 256]
  ; option   dword ptr [rbp - 260]
  ; i        dword ptr [rbp - 264]

forEverLoop:
   lea rdi, [openingMessage]
   mov rsi, [___stdoutp wrt ..gotpcrel]
   mov rsi, [rsi]
   call _fputs

   lea rdi, dword [rbp - 256]; szOption
   mov rsi, 256
   mov rdx, [___stdinp wrt ..gotpcrel]
   mov rdx, [rdx]
   call _fgets

   lea rdi, dword [rbp - 256]; szOption
   call _atoi
   mov dword [rbp - 260], eax; option

  ; switch logic time
   mov eax, dword [rbp - 260]; option
   dec eax
   cmp eax, 0
   jl switchTableOneSetInvalid
   cmp eax, 4
   jg switchTableOneSetInvalid
   jmp switchTableOneChooser

switchTableOneSetInvalid:
   mov eax, 4

switchTableOneChooser:
   xor edx, edx
   mov ecx, 8
   mul ecx

   lea rcx, [switchTableOne]
   add rax, rcx
   jmp qword [rax]

matchZero:
   lea rdi, [messageOne]
   mov rsi, [___stdoutp wrt ..gotpcrel]
   mov  rsi, [rsi]
   call _fputs
   jmp switchOneEnd

matchOne:
   lea rdi, [messageTwo]
   mov rsi, [___stdoutp wrt ..gotpcrel]
   mov rsi, [rsi]
   call _fputs
   jmp switchOneEnd

matchTwo:
   lea rdi, [messageThree]
   mov rsi, [___stdoutp wrt ..gotpcrel]
   mov rsi, [rsi]
   call _fputs
   jmp switchOneEnd

matchThree:
   lea rdi, [messageFour]
   mov rsi, [___stdoutp wrt ..gotpcrel]
   mov rsi, [rsi]
   call _fputs

   lea rdi, dword [rbp - 256]; szOption
   mov rsi, 256
   mov rdx, [___stdinp wrt ..gotpcrel]
   mov rdx, [rdx]
   call _fgets

   lea rdi, dword [rbp - 256]; szOption
   call _atoi
   mov dword [rbp - 260], eax; option

   mov dword [rbp - 264], 0; i
forLoopOne:
   mov eax, dword [rbp - 264]; i
   mov ecx, dword [rbp - 260]; option
   cmp eax, ecx
   jge forLoopOneEnd
   lea rdi, [messageFive]
   mov rsi, [___stdoutp wrt ..gotpcrel]
   mov rsi, [rsi]
   call _fputs
   inc dword [rbp - 264]; i
   jmp forLoopOne

forLoopOneEnd:
   lea rdi, [newLine]
   mov rsi, [___stdoutp wrt ..gotpcrel]
   mov rsi, [rsi]
   call _fputs
   jmp switchOneEnd

matchNone:
   jmp foreverLoopExit
switchOneEnd:
   jmp forEverLoop

foreverLoopExit:
   xor eax, eax
   mov rsp, rbp
   pop rbp
   ret

; assembly instruction
; nasm -f macho64 program1.asm
; clang -o program1 program1.o