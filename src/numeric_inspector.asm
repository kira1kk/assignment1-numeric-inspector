default rel
MULTIPLIER equ 3

section .data
  byte_value      db 0x2A         ; 1 byte
  word_value      dw 0x1234       ; 2 bytes
  dword_value     dd 0x12345678   ; 4 bytes
  qword_value     dq 0x1122334455667788   ; 8 bytes  
  first_number    dq 125
  second_number   dq 8
  signed_number   dq -37

section .bss
stored_byte         resb 1
stored_word         resw 1
stored_dword        resd 1
stored_qword        resq 1
sum_result          resq 1
difference_result   resq 1
product_result      resq 1
quotient_result     resq 1
remainder_result    resq 1
signed_result       resq 1

section .text
global main

; load: memory -> register
movzx rax, byte [byte_value]   ; zero-extend 8 bits
movzx rbx, word [word_value]   ; zero-extend 16 bits
mov ecx, [dword_value]         ; also clears upper half of RCX
mov rdx, [qword_value]
mov r8, [first_number]
mov r9, [second_number]

; store: register -> memory
mov [stored_byte], al
mov [stored_word], bx
mov [stored_dword], ecx
mov [stored_qword], rdx

main:
  mov rbp, rsp
  xor eax, eax
  ret