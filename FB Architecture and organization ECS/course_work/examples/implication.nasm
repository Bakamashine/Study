; implication.nasm
        default rel

        extern printf
        extern ExitProcess
        section .data

str_0:
        db '0, 0: %d', 10, 0
str_1:
        db '0, 1: %d', 10, 0
str_2:
        db '1, 0: %d', 10, 0
str_3:
        db '1, 1: %d', 10, 0

def_impl_str:
        db 'Default implication', 10, 0

rev_impl_str:
        db 'Reverse implication', 10, 0

false_def_impl_str:
        db 'False default implication', 10, 0
false_rev_impl_str:
        db 'False reverse implication', 10, 0

        section .text
        global main

print_title:
        sub rsp, 40

        call printf
        add rsp, 40
        ret
print_result:
        sub rsp, 40

        mov rcx, rdi
        movzx rdx, al
        call printf

        add rsp, 40
        ret

false_def_impl:
        sub rsp, 40
        test al, al
        setz al
; call false_print_result
        or al, bl
        setnz al
        test al, al
        setz al
        call print_result
        add rsp, 40
        ret

false_rev_impl:
        sub rsp, 40
        test bl, bl
        setz bl
; call false_print_result
        or bl, al
        setz al
        call print_result
        add rsp, 40
        ret

def_impl:
        sub rsp, 40
        test al, al
        setz al
        or al, bl
        setnz al
        call print_result
        add rsp, 40
        ret
rev_impl:
        sub rsp, 40
        test bl, bl
        setz bl
        or al, bl
        setnz al
        call print_result

        add rsp, 40
        ret
main:
        sub rsp, 40

; Default implication
        lea rcx, [def_impl_str]
        call print_title

; !0 || 0
        mov al, 0
        mov bl, 0
        lea rdi, [str_0]
        call def_impl

; !0 || 1
        mov al, 0
        mov bl, 1
        lea rdi, [str_1]
        call def_impl

; !1 || 0
        mov al, 1
        mov bl, 0
        lea rdi, [str_2]
        call def_impl

; !1 || 1
        mov al, 1
        mov bl, 1
        lea rdi, [str_3]
        call def_impl

; Reverse implication
        lea rcx, [rev_impl_str]
        call print_title

; 0 || !0
        mov al, 0
        mov bl, 0
        lea rcx, [str_0]
        call rev_impl

; 0 || !1
        mov al, 0
        mov bl, 1
        lea rcx, [str_1]
        call rev_impl

; 1 || !0
        mov al, 1
        mov bl, 0
        lea rcx, [str_2]
        call rev_impl

; 1 || !1
        mov al, 1
        mov bl, 1
        lea rcx, [str_3]
        call rev_impl

; False default implication
        lea rcx, [false_def_impl_str]
        call print_title

; !(!0 || 0)
        mov al, 0
        mov bl, 0
        lea rcx, [str_0]
        call false_def_impl

; !(!0 || 1)
        mov al, 0
        mov bl, 1
        lea rcx, [str_1]
        call false_def_impl

; !(!1 || 0)
        mov al, 1
        mov bl, 0
        lea rcx, [str_2]
        call false_def_impl

; !(!1 || 1)
        mov al, 1
        mov bl, 1
        lea rcx, [str_3]
        call false_def_impl

; False reverse implication
        lea rcx, [false_rev_impl_str]
        call print_title

; !(0 || !0)
        mov al, 0
        mov bl, 0
        lea rcx, [str_0]
        call false_rev_impl

; !(0 || !1)
        mov al, 0
        mov bl, 1
        lea rcx, [str_1]
        call false_rev_impl

; !(1 || !0)
        mov al, 1
        mov bl, 0
        lea rcx, [str_2]
        call false_rev_impl

; !(1 || !1)
        mov al, 1
        mov bl, 1
        lea rcx, [str_3]
        call false_rev_impl

        xor ecx, ecx
        call ExitProcess
        add rsp, 40

