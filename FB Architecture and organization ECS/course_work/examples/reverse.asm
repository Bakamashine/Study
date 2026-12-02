        default rel
        extern printf
        extern ExitProcess
        section .data

fmt:

        section .text
        global main

main:
        sub rsp, 40
        mov al, 0
        test al, al
        setz al
        movzx eax, al

        xor ecx, ecx
        call ExitProcess
        add rsp, 40
