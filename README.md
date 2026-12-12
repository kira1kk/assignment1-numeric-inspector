# ASSIGNMENT 1

## A. Project Overview
This assignment was to write a small x86-64 assembly program in NASM syntax that declares numeric data of different sizes, moves it between memory and registers, performs integer arithmetic, and stores the results. The program is assembled and debugged in SASM on Linux.

The Numeric Data Inspector shows how numbers are represented and processed at a low level. By pausing the program in the SASM debugger, we can inspect how each value appears in registers and memory after each instruction.

Implemented functionality:
- Declares 1-, 2-, 4- and 8-byte integers, plus signed and unsigned operands.
- Loads values from memory into registers and stores them back into reserved memory.
- Performs addition, subtraction, signed multiplication and unsigned division (quotient and remainder).
- Performs an addition with a negative number (-37 + 8).

## B. Environment and Program Structure

### Development environment
Virtualization: UTM virtual machine
Guest OS: Linux 
IDE: SASM 3.15
Assembler: NASM, x64 mode, version 3.01
Source file: `numeric_inspector.asm` 

### Program sections
`default rel`: Makes memory references RIP-relative by default.
`MULTIPLIER equ 3`: An assembly-time constant. It occupies no memory. It is defined but not used by the current code; the multiplication is 125 × 8. 
`section .data`: Initialized variables, whose values are stored in the executable. 
`section .bss`: Uninitialized space reserved for copies and results. It is zero-filled when the program is loaded and takes almost no space in the file.
`section .text`: The executable instructions. 

### Entry point
`global main` makes the label `main` visible to the linker. SASM links the program with the C runtime, which performs start-up work and then calls `main`. The first instruction, `mov rbp, rsp`, is there so that SASM can debug correctly. The program ends with `xor eax, eax` (return value 0) and `ret`.

### Registers and memory
Registers are small, very fast storage locations inside the CPU. Memory is much larger and holds the program's variables. Square brackets mean "the contents at this address": `mov r8, [first_number]` reads the value stored at `first_number`.

RAX: Main working register: arithmetic, dividend, quotient, return value 
RBX: Holds the loaded word 
RCX (ECX): Holds the loaded doubleword 
RDX: Holds the loaded quadword; later the upper half of the dividend and then the remainder 
R8, R9: Hold the operands 125 and 8 
RBP, RSP: Frame and stack pointers 

AL, AX, EAX and RAX are the lower 8, 16, 32 and all 64 bits of the same register. RBX and RCX have similar sub-registers.

## C. Data Representation

### Data types and sizes

| Variable | Directive | Size | Value |
|---|---|---|---|
| `byte_value` | `db` | 1 byte | 0x2A |
| `word_value` | `dw` | 2 bytes | 0x1234 |
| `dword_value` | `dd` | 4 bytes | 0x12345678 |
| `qword_value` | `dq` | 8 bytes | 0x1122334455667788 |
| `first_number` | `dq` | 8 bytes | 125 |
| `second_number` | `dq` | 8 bytes | 8 |
| `signed_number` | `dq` | 8 bytes | -37 |

In `.bss`, `resb`, `resw`, `resd` and `resq` reserve 1, 2, 4 and 8 bytes per element.

### Binary and hexadecimal representation

| Decimal | Hexadecimal | Binary |
|---|---|---|
| 42 | 0x2A | `00101010` |
| 4660 | 0x1234 | `00010010 00110100` |
| 305419896 | 0x12345678 | `00010010 00110100 01010110 01111000` |
| 1234605616436508552 | 0x1122334455667788 | `00010001 00100010 00110011 01000100 01010101 01100110 01110111 10001000` |
| 125 | 0x7D | `01111101` (low byte) |
| 8 | 0x08 | `00001000` (low byte) |
| -37 | 0xFFFFFFFFFFFFFFDB | 56 ones, then `11011011` |

One hexadecimal digit represents exactly four bits, so two digits represent one byte.

### Signed integers (two's complement)
x86-64 stores signed integers in two's complement. The most significant bit indicates the sign (1 means negative). To obtain -37:

| Step | Low 8 bits |
|---|---|
| +37 (0x25) | `00100101` |
| Invert all bits | `11011010` |
| Add 1 | `11011011` (0xDB) |

Extended to 64 bits, the upper bits are all ones: `0xFFFFFFFFFFFFFFDB`. The same `add` instruction works for signed and unsigned numbers. Therefore -37 + 8 gives `0xFFFFFFFFFFFFFFE3`, which is -29 when read as signed.

### Little-endian representation of `qword_value`
x86-64 stores the least significant byte at the lowest address.

| Address offset | +0 | +1 | +2 | +3 | +4 | +5 | +6 | +7 |
|---|---|---|---|---|---|---|---|---|
| Byte | 88 | 77 | 66 | 55 | 44 | 33 | 22 | 11 |

When the eight bytes are loaded with `mov rdx, [qword_value]`, the register shows the value in normal order: `0x1122334455667788`.

## D. Implementation and Results

### Data transfer instructions

| Instruction | Transfer | Explanation |
|---|---|---|
| `movzx rax, byte [byte_value]` | memory to register | Loads 8 bits and fills the upper 56 bits with zeros |
| `movzx rbx, word [word_value]` | memory to register | Loads 16 bits with zero extension |
| `mov ecx, [dword_value]` | memory to register | Loads 32 bits; writing ECX automatically clears the upper half of RCX |
| `mov rdx, [qword_value]` | memory to register | Loads 64 bits |
| `mov [stored_byte], al` (also `bx`, `ecx`, `rdx`) | register to memory | The register size determines how many bytes are written |
| `mov rax, r8` | register to register | Copies an operand so that R8 is preserved |

### Arithmetic instructions

| Operation | Instructions | Explanation |
|---|---|---|
| Addition | `add rax, r9` | RAX = 125 + 8 |
| Subtraction | `sub rax, r9` | RAX = 125 - 8 |
| Signed multiplication | `imul rax, r9` | RAX = RAX × R9, keeping the low 64 bits |
| Unsigned division | `xor edx, edx` then `div r9` | Divides the 128-bit value RDX:RAX by R9. RDX must be cleared first. The quotient goes to RAX and the remainder to RDX |
| Signed addition | `add rax, [second_number]` | Adds a memory operand to -37 |

### Expected and actual results

| Result | Operation | Expected | Actual | Hexadecimal |
|---|---|---|---|---|
| `stored_byte` | copy | 0x2A | 0x2A | 0x2A |
| `stored_word` | copy | 0x1234 | 0x1234 | 0x1234 |
| `stored_dword` | copy | 0x12345678 | 0x12345678 | 0x12345678 |
| `stored_qword` | copy | 0x1122334455667788 | 0x1122334455667788 | 0x1122334455667788 |
| `sum_result` | 125 + 8 | 133 | 133 | 0x85 |
| `difference_result` | 125 - 8 | 117 | 117 | 0x75 |
| `product_result` | 125 × 8 | 1000 | 1000 | 0x3E8 |
| `quotient_result` | 125 ÷ 8 | 15 | 15 | 0x0F |
| `remainder_result` | 125 mod 8 | 5 | 5 | 0x05 |
| `signed_result` | -37 + 8 | -29 | -29 | 0xFFFFFFFFFFFFFFE3 |

Check of the division: 15 × 8 + 5 = 125.

### Screenshots
![Loaded registers](docs/screenshots/01_loaded.png)
![Loaded registers 2](docs/screenshots/01_loaded_2.png)

![Division](docs/screenshots/02_division.png)
![Division 2](docs/screenshots/02_division_2.png)

![Stored values](docs/screenshots/03_stored.png)
![Stored values 2](docs/screenshots/03_stored_2.png)

![Results](docs/screenshots/04_results.png)
![Results](docs/screenshots/03_results_2.png)

![Little-endian](docs/screenshots/05_little_endian.png)
![Little-endian 2](docs/screenshots/05_little_endian_2.png)

## E. Instructions to Assemble and Run

**Requirements:** Linux x86-64 (here running in UTM), SASM, NASM and GCC.

1. Open SASM.
2. Go to **Settings → Settings → Build**, select **NASM** as the assembler and **x64** as the mode.
3. Choose **File → Open** and select `numeric_inspector.asm`.
4. Build with **Build → Build**.
5. Run with **Build → Run**. No text output is expected.
6. To inspect values, click beside a line number to set a breakpoint, then start debugging.
7. Enable **Debug → Show registers** and **Debug → Show memory**.
8. In the memory window, add each variable name and choose its size (byte, word, dword or qword) and format (decimal or hexadecimal).
9. Use **Step** to execute one instruction at a time, or **Continue** to reach the next breakpoint.

Check the final registers before `xor eax, eax` executes, because that instruction sets RAX to 0.


## F. Reflection

Through this assignment I learned that assembly programming requires every step to be stated explicitly. A single line in a high-level language, such as `sum = a + b`, becomes separate instructions that load values into registers, add them and store the result in memory. Memory holds the variables, registers hold the values currently being processed, and instructions define how data moves between them and how it changes. Operand size also matters: AL, BX, ECX and RDX write different numbers of bytes, and `movzx` is needed to fill a large register correctly from a small value.

The main challenges were understanding little-endian byte order, two's complement representation of negative numbers, and the implicit use of RDX and RAX by `div`. Forgetting to clear RDX before unsigned division can produce a wrong quotient or crash the program with a divide error. Unlike high-level languages, which manage types, variables and much of the error checking for the programmer, assembly gives direct control over the processor but leaves these responsibilities to the programmer. Using the SASM debugger to watch registers and memory made these ideas much clearer.
