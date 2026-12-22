#ifndef _RVMODEL_MACROS_H
#define _RVMODEL_MACROS_H

#define CLINT_BASE_ADDRESS 0x02000000

#define RVMODEL_DATA_SECTION \
        .pushsection .tohost,"aw",@progbits;                \
        .balign 8; .global tohost; tohost: .dword 0;         \
        .balign 8; .global fromhost; fromhost: .dword 0;     \
        .popsection

#define STANDARD_SM_SUPPORTED

/* Empty boot — ACT's default RVTEST_BOOT_TO_MMODE handles all CSR init + trap prolog */
#define RVMODEL_BOOT

#define RVMODEL_HALT_PASS \
  li x1, 1 ; \
  la t0, tohost ; \
  1: sw x1, 0(t0) ; \
     sw x0, 4(t0) ; \
     j 1b ;

#define RVMODEL_HALT_FAIL \
  li x1, 3 ; \
  la t0, tohost ; \
  1: sw x1, 0(t0) ; \
     sw x0, 4(t0) ; \
     j 1b ;

#define RVMODEL_IO_WRITE_STR(_R1, _R2, _R3, _STR_PTR)

#define RVMODEL_ACCESS_FAULT_ADDRESS 0x10000000
#define RVMODEL_MTIMECMP_ADDRESS  0x02004000
#define RVMODEL_MTIME_ADDRESS     0x0200BFF8
#define RVMODEL_INTERRUPT_LATENCY 20
#define RVMODEL_TIMER_INT_SOON_DELAY 5000
#define RVMODEL_MSIP_ADDRESS (CLINT_BASE_ADDRESS + 0x0)

#endif
