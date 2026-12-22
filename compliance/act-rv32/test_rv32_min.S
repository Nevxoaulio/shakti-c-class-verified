.section .text.init
.globl _start
_start:
    la t0, tohost
    li t1, 1
    sw t1, 0(t0)
1:  j 1b
