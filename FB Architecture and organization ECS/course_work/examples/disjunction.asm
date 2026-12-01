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
        db "0||0", 0, 0
msg_1:
        db "0||1", 0, 0
msg_2:
        db "1||0", 0, 0
msg_3:
        db "1||1", 0, 0
_msg_0:
        db "0x00|0x00", 0, 0
_msg_1:
        db "0x01|0x02", 0, 0
_msg_2:
        db "0x22|0x10", 0, 0
        section .text
        global main

disj:
        sub rsp, 40
        or al, bl
        movzx r8d, al
        mov rdx, rsi
        lea rcx, [fmt_val]
        xor eax, eax
        call printf
        add rsp, 40

        ret

_cmp:
        sub rsp, 40
        or al, bl
; ; if previous expression is false,
; ; then the 'al' reg will contain zero (or 1, if it is true)
        setnz al

        movzx r8d, al
        mov rdx, rsi
        lea rcx, [fmt_val]
        xor eax, eax
        call printf
        add rsp, 40
        ret
main:
        sub rsp, 40

; ; Boolean logic
        lea rcx, [fmt_logic]
        xor eax, eax
        call printf

; ; 0||0
        mov al, 0
        mov bl, 0
        lea rsi, [msg_0]
        call _cmp

; ; 0||1

; ; 000
; ; 001
; ; ---
; ; 001 -> true
        mov al, 0
        mov bl, 1
        lea rsi, [msg_1]
        call _cmp

; ; 1||0
        mov al, 1
        mov bl, 0
        lea rsi, [msg_2]
        call _cmp

; ; 1||1
        mov al, 1
        mov bl, 0
        lea rsi, [msg_3]
        call _cmp

; ; Boolean math
        lea rcx, [fmt_math]
        xor eax, eax
        call printf

; ; 0 || 0      -> 0+0=0
        mov al, 0x00
        mov bl, 0x00
        lea rsi, [_msg_0]
        call disj

; ; 0x01 || 0x02  -> 2+3=5

; ;  001 -> 1
; ;  010 -> 2
; ;  ---
; ;  011 -> 3
        mov al, 0x01
        mov bl, 0x02
        lea rsi, [_msg_1]
        call disj

; ; 0x22 || 0x10 -> 16+34=50

; ; 010000   // -> 16
; ; 100010   // -> 34
; ; ------
; ; 110010   // -> 50
        mov al, 0x22
        mov bl, 0x10
        lea rsi, [_msg_2]
        call disj

        xor eax, eax
        xor ecx, ecx                   ; exit code 0
        call ExitProcess
        add rsp, 40
