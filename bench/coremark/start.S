    .section .text.init, "ax"
    .globl _start
_start:
    /* Stack pointer */
    la      sp, __stack_top

    /* Zero BSS */
    la      t0, __bss_start
    la      t1, __bss_end
1:
    bgeu    t0, t1, 2f
    sd      zero, 0(t0)
    addi    t0, t0, 8
    j       1b
2:
    /* main(0, NULL) — CoreMark uses volatile seeds, ignores args */
    li      a0, 0
    li      a1, 0
    call    main

    /* main returned — halt the sim via tohost store */
    la      t0, tohost
    li      t1, 1
    sd      t1, 0(t0)
3:
    j       3b
