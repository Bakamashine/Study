        default rel

        extern printf
        extern ExitProcess

        section .data
fmt_logic:
        db "Boolean logic:", 10, 0
fmt_math:
        db "Boolean math:", 10, 0
fmt_val:
        db "%s: %d", 10, 0

msg_0:
        db "0&&0", 0, 0
msg_1:
        db "1&&0", 0, 0
msg_2:
        db "0&&1", 0, 0
msg_3:
        db "1&&1", 0, 0
_msg_0:
        db "0x00&0x00", 0, 0
_msg_1:
        db "0xC&0x22", 0, 0
_msg_2:
        db "0x9C&0x116", 0, 0

        section .text
        global main

conj:
        sub rsp, 40
        movzx eax, al
        movzx ebx, bx
        and eax, ebx
        mov r8d, eax
        mov rdx, rsi
        lea rcx, [fmt_val]
        xor eax, eax
        call printf
        add rsp, 40
        ret

_cmp:
        sub rsp, 40
        and al, bl
        mov rdx, rsi
        lea rcx, [fmt_val]
        movzx r8d, al
        xor eax, eax
        call printf
        add rsp, 40
        ret
main:
        sub rsp, 40
; Boolean logic
        lea rcx, [fmt_logic]
        xor eax, eax
        call printf

; 0&&0
        mov al, 0x00
        mov bl, 0x00
        lea rsi, [msg_0]
        call _cmp

; 1&&0
        mov al, 1
        mov bl, 0
        lea rsi, [msg_1]
        call _cmp

; 0&&1
        mov al, 0
        mov bl, 1
        lea rsi, [msg_2]
        call _cmp

; 1&&1
        mov al, 1
        mov bl, 1
        lea rsi, [msg_3]
        call _cmp

; Boolean math

; 0xC = 12
; 0x22= 34

; 001100 -> 12
; 100010 -> 34
; ------
; 000000  -> 0

        mov al, 0xC
        mov bl, 0x22
        lea rsi, [_msg_1]
        call conj

; 0x9C = 156
; 0x116 = 278

; 010011100 -> 156
; 100010110 -> 278
; ---------
; 000010100 -> 20
        mov al, 0x9C
        mov bx, 0x116
        lea rsi, [_msg_2]
        call conj

        xor ecx, ecx
        call ExitProcess
        add rsp, 40
