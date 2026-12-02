        default rel
        extern ExitProcess
        extern printf

        section .data
fmt:
        db "%s: %d", 10 , 0
msg_0:
        db "0==0", 0, 0
msg_1:
        db "1==0", 0, 0
msg_2:
        db "0==1", 0, 0
msg_3:
        db "1==1", 0, 0

        section .text
        global main
_cmp:
        sub rsp, 40
        cmp al, bl
        setz al
        lea rcx, [fmt]
        mov rdx, rdi
        movzx r8d, al
        call printf
        xor eax, eax
        add rsp, 40
        ret
main:
        sub rsp, 40
; 0==0
        mov al, 0
        mov bl, 0
        lea rdi, [msg_0]
        call _cmp

; 1==0
        mov al, 1
        mov bl, 0
        lea rdi, [msg_1]
        call _cmp

; 0==1
        mov al, 0
        mov bl, 1
        lea rdi, [msg_2]
        call _cmp

; 1==1
        mov al, 1
        mov bl, 1
        lea rdi, [msg_3]
        call _cmp

        xor ecx, ecx
        call ExitProcess
        add rsp, 40
