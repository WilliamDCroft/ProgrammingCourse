%pragma macho build_version macos,14,0

default rel

extern _fputs
extern _fgets
extern _atoi
extern ___stdinp
extern ___stdoutp

global _main

segment .data
   openingMessage db "1 being the worst and 5 being the best, what kinda day are you having?", 10
                  db "$> ", 0
   messageOne     db "Worst day.", 10, 0
   messageTwo     db "Bad day.", 10, 0
   messageThree   db "The day is okay.", 10, 0
   messageFour    db "Nice day.", 10, 0
   messageFive    db "Best day.", 10, 0
   messageSix     db "Invalid numer.", 10, 0

segment .text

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

   mov eax, dword [rbp - 260]; option
   mov ecx, 1
   cmp eax, ecx
   jne ifChainTwo

   lea rdi, [messageOne]
   mov rsi, [___stdoutp wrt ..gotpcrel]
   mov rsi, [rsi]
   call _fputs
   jmp ifChainEnd

ifChainTwo:
   mov eax, dword [rbp - 260]; option
   mov ecx, 2
   cmp eax, ecx
   jne ifChainThree

   lea rdi, [messageTwo]
   mov rsi, [___stdoutp wrt ..gotpcrel]
   mov rsi, [rsi]
   call _fputs
   jmp ifChainEnd

ifChainThree:
   mov eax, dword [rbp - 260]; option
   mov ecx, 3
   cmp eax, ecx
   jne ifChainFour

   lea rdi, [messageThree]
   mov rsi, [___stdoutp wrt ..gotpcrel]
   mov rsi, [rsi]
   call _fputs
   jmp ifChainEnd

ifChainFour:
   mov eax, dword [rbp - 260]; option
   mov ecx, 4
   cmp eax, ecx
   jne ifChainFive


   lea rdi, [messageFour]
   mov rsi, [___stdoutp wrt ..gotpcrel]
   mov rsi, [rsi]
   call _fputs
   jmp ifChainEnd

ifChainFive:
   mov eax, dword [rbp - 260]; option
   mov ecx, 5
   cmp eax, ecx
   jne ifChainSix


   lea rdi, [messageFive]
   mov rsi, [___stdoutp wrt ..gotpcrel]
   mov rsi, [rsi]
   call _fputs
   jmp ifChainEnd

ifChainSix:
   lea rdi, [messageSix]
   mov rsi, [___stdoutp wrt ..gotpcrel]
   mov rsi, [rsi]
   call _fputs


ifChainEnd:
   xor eax, eax
   mov rsp, rbp
   pop rbp
   ret

; assembly instructions
; nasm -f macho64 lesson20.asm
; clang -o lesson20 lesson20.o