        default rel
        extern printf
        extern ExitProcess
        section .data

fmt:
        db "%s: %d", 10, 0
msg_0:
        db "~0", 0, 0
msg_1:
        db "~1", 0, 0
_msg_0:
        db "~16", 0, 0
_msg_1:
        db "~20", 0, 0
        section .text
        global main

_cmp:
        sub rsp, 40
        test al, al
        setz al
        lea rcx, [fmt]
        mov rdx, rdi
        movzx r8d, al
        call printf
        xor eax, eax
        add rsp, 40
        ret
reverse:
        sub rsp, 40
        not al

        lea rcx, [fmt]
        mov rdx, rdi
        movsx r8d, al
        call printf
        xor eax, eax

        add rsp, 40
        ret
main:
        sub rsp, 40

; ~0
        mov al, 0
        lea rdi, [msg_0]
        call _cmp

; ~1
        mov al, 1
        lea rdi, [msg_1]
        call _cmp

; ~16
        mov al, 16
        lea rdi, [_msg_0]
        call reverse

; ~20
        mov al, 20
        lea rdi, [_msg_1]
        call reverse

        xor ecx, ecx
        call ExitProcess
        add rsp, 40
