    default rel
    section .data

default_impl:
    db 'Default implication', 10, 0
reverse_impl:
    db 'Reverse implication', 10, 0

false_reverse_impl
    db 'False reverse implication', 10, 0

    section .text
    global main
main:
    sub rsi, 40
    add rsi, 40
