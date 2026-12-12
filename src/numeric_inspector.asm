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

main:
mov rbp, rsp   ; for SASM debugging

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

; addition
mov rax, r8   ; register -> register
add rax, r9
mov [sum_result], rax

; subtraction
mov rax, r8
sub rax, r9
mov [difference_result], rax

; signed multiplication
mov rax, r8
imul rax, r9
mov [product_result], rax

; unsigned division
mov rax, r8
xor edx, edx   ; clear high half of dividend
div r9         ; RAX = quotient, RDX = remainder
mov [quotient_result], rax
mov [remainder_result], rdx

; signed addition
mov rax, [signed_number]
add rax, [second_number]
mov [signed_result], rax

  
  xor eax, eax   ; return 0
  ret