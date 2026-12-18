# PMP security demo for Shakti C-Class.
# M-mode configures PMP with 4KB deny-region at 0x80010000 + 4GB allow-rest.
# Drops to U-mode. U-mode tries to write to protected region -> mcause=0x7.
# M-mode trap handler catches it and halts with PASS.

    .section .text.init, "ax"
    .globl _start
_start:
    la      sp, __stack_top
    li      s0, 0x80100
    slli    s0, s0, 12

    la      t0, log_pos
    sd      zero, 0(t0)

    la      t0, m_trap_handler
    csrw    mtvec, t0

    # PMP entry 0: NAPOT 4KB at 0x80010000, no RWX, unlocked
    li      t0, 0x200041FF
    csrw    pmpaddr0, t0
    # PMP entry 1: NAPOT 4GB at 0x0 (covers all 32-bit space), allow RWX
    li      t0, 0x1FFFFFFF
    csrw    pmpaddr1, t0
    # pmpcfg0: byte0 = 0x18 (entry0 deny), byte1 = 0x1F (entry1 allow)
    li      t0, 0x1F18
    csrw    pmpcfg0, t0

    # M-mode write to protected region: allowed (L=0, M-mode bypasses PMP)
    li      t1, 0x80010000
    li      t2, 0xDEADBEEF
    sd      t2, 0(t1)

    la      a0, s_m_ok
    call    puts

    # Drop to U-mode
    csrwi   mstatus, 0
    la      t0, u_code
    csrw    mepc, t0
    mret

u_code:
    li      t1, 0x80010000
    li      t2, 0xCAFEBABE
    sd      t2, 0(t1)
    la      a0, s_no_trap
    call    puts
    j       halt_fail

m_trap_handler:
    csrr    t0, mcause
    li      t1, 7
    bne     t0, t1, bad_trap
    la      a0, s_caught
    call    puts
    j       halt_pass

bad_trap:
    la      a0, s_bad_trap
    call    puts
    j       halt_fail

halt_pass:
    la      t0, tohost
    li      t1, 1
    sd      t1, 0(t0)
1:  j       1b

halt_fail:
    la      t0, tohost
    li      t1, 3
    sd      t1, 0(t0)
2:  j       2b

puts:
    la      t1, log_pos
    ld      t2, 0(t1)
ploop:
    lbu     t3, 0(a0)
    beqz    t3, pdone
    add     t4, s0, t2
    sb      t3, 0(t4)
    addi    t2, t2, 1
    addi    a0, a0, 1
    j       ploop
pdone:
    sd      t2, 0(t1)
    ret

    .section .rodata
s_m_ok:     .asciz "M_MODE_SETUP_OK\n"
s_caught:   .asciz "PMP_VIOLATION_CAUGHT\n"
s_no_trap:  .asciz "PMP_FAILED_NO_TRAP\n"
s_bad_trap: .asciz "PMP_UNEXPECTED_TRAP\n"

    .section .bss
    .align 8
log_pos: .space 8
