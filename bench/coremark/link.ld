OUTPUT_ARCH("riscv")
ENTRY(_start)

MEMORY {
    ram (rwx) : ORIGIN = 0x80000000, LENGTH = 0x10000000   /* 256 MB at 0x80000000 */
}

SECTIONS {
    .text.init : { *(.text.init) } > ram
    .text      : { *(.text) *(.text.*) } > ram

    . = ALIGN(0x1000);
    .rodata : { *(.rodata) *(.rodata.*) *(.srodata) *(.srodata.*) } > ram

    . = ALIGN(0x1000);
    .data : { *(.data) *(.data.*) *(.sdata) *(.sdata.*) } > ram

    .bss : {
        __bss_start = .;
        *(.sbss) *(.sbss.*) *(.bss) *(.bss.*) *(COMMON)
        . = ALIGN(16);
        __bss_end = .;
    } > ram

    . = ALIGN(0x1000);
    .tohost : {
        tohost = .;
        LONG(0);
        . = . + 0x100;
    } > ram

    . = ALIGN(16);
    __stack_bottom = .;
    . = . + 0x40000;    /* 256 KB stack */
    __stack_top = .;

    _end = .;
    ASSERT(_end <= ORIGIN(ram) + LENGTH(ram), "image exceeds RAM")
}
