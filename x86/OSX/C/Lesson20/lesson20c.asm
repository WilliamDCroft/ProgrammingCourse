%pragma macho build_version macos,14,0

default rel

extern _fputs
extern _fgets
extern _atoi
extern ___stdinp
extern ___stdoutp

global _main

segment .data
   align 8 ; when referecing labels from a data segment table, make sure it falls
          ; on an 8 byte boundary. Similar to the stack 16 byte boundary.
   switchTableOne dq matchZero, matchOne, matchTwo, matchThree, matchFour, matchNone
   openingMessage db "1 being the worst and 5 being the best, what kinda day are you having?", 10
                  db "$> ", 0
   messageOne     db "Worst day.", 10, 0
   messageTwo     db "Bad day.", 10, 0
   messageThree   db "The day is okay.", 10, 0
   messageFour    db "Nice day.", 10, 0
   messageFive    db "Best day.", 10, 0
   messageSix     db "Invalid numer.", 10, 0

section .text

_main:
   push rbp
   mov rbp, rsp
   sub rsp, 110h
  ; szOption byte [rbp - 256]
  ; option   dword [rbp - 260]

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
   mov eax, 5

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
   mov rsi, [rsi]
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
   jmp switchOneEnd

matchFour:
   lea rdi, [messageFive]
   mov rsi, [___stdoutp wrt ..gotpcrel]
   mov rsi, [rsi]
   call _fputs
   jmp switchOneEnd

matchNone:
   lea rdi, [messageSix]
   mov rsi, [___stdoutp wrt ..gotpcrel]
   mov rsi, [rsi]
   call _fputs

switchOneEnd:
   xor eax, eax
   mov rsp, rbp
   pop rbp
   ret

; assembly instructions
; nasm -f macho64 lesson20c.asm
; clang -o lesson20c lesson20c.o