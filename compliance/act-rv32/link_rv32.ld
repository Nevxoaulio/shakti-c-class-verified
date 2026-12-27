ENTRY(_start)
MEMORY { SRAM (rwx) : ORIGIN = 0x80000000, LENGTH = 256K }
SECTIONS {
  .text : { *(.text.init) *(.text*) } > SRAM
  .data : { *(.data*) } > SRAM
  .bss  : { *(.bss*) *(COMMON) } > SRAM
  . = ALIGN(16);
  tohost   = 0x80001000;
  fromhost = 0x80001040;
}
