default rel

extern printf
extern ExitProcess

section .data
    fmt     db  "Logic results: \n", 10, 0      ; 10 = LF
    fmt_val db "%d\n", 2, 0

section .text
    global main
main:
    sub     rsp, 40         ; shadow space (32) + 8 alignment

    lea     rcx, [fmt]      ; 1st arg: format string
    xor     eax, eax        ; AL=0: variadic call, no vector args
    call    printf
    mov     al, 5
    mov     bl, 3
    or      al, bl
    movzx   rdx, al

    lea     rcx, [fmt_val]
    xor     eax, eax
    call    printf

    xor     eax, eax
    xor     ecx, ecx        ; exit code 0
    call    ExitProcess