ENTRY(_start)
MEMORY { SRAM (rwx) : ORIGIN = 0x80000000, LENGTH = 256K }
SECTIONS {
  .text : { *(.text.init) *(.text*) } > SRAM
  .rodata : { *(.rodata*) } > SRAM
  .data : { *(.data*) } > SRAM
  .bss : { *(.bss*) *(COMMON) } > SRAM
  _stack_top = ORIGIN(SRAM) + LENGTH(SRAM);
}
