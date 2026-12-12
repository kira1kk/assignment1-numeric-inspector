default rel
MULTIPLIER equ 3

section .data
byte_value db 0x2A
word_value dw 0x1234
dword_value dd 0x12345678
qword_value dq 0x1122334455667788
first_number dq 125
second_number dq 8
signed_number dq -37

section .bss
stored_byte resb 1
stored_word resw 1
stored_dword resd 1
stored_qword resq 1
sum_result resq 1
difference_result resq 1
product_result resq 1
quotient_result resq 1
remainder_result resq 1
signed_result resq 1

section .text
global main

main:
mov rbp, rsp
xor eax, eax
ret