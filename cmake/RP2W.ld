/* ┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓
   ┃                    PicoRiscV | Minimal Linker Script                   ┃
   ┣━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┫
   ┃                            Roberto Hernández                           ┃
   ┃                                  2026                                  ┃
   ┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛ */

/* This will where our instructions will begin executing. */
ENTRY(_start)

MEMORY {
    /* On the Raspberry Pi Pico 2W there's 4M of FLASH but it's not on the
       MCU itself which I think is interesting.                               */
    FLASH  (rx)  : ORIGIN = 0x10000000, LENGTH = 4M
    SRAM   (rwx) : ORIGIN = 0x20000000, LENGTH = 520K
}

SECTIONS {
    /* The metadata block is where we're putting our block to select the
       RISC-V cores.                                                     */
    .metadata : {KEEP(*(.metadata*))} > FLASH
    .text : {*(.text*)} > FLASH
    .rodata : {*(.rodata*)} > FLASH
    .data : {*(.data*)} > SRAM AT > FLASH
    .bss : {
        *(.bss*)
        . = ALIGN(16);
        _stack_limit = .;
    } > SRAM

    /* The stack is going to grow from higher addresses to lower ones. Here
       we're defining the starting address of the stack so we can
       you know...use the stack. We also need to align to 16 bytes without
       overflowing, which is why we are doing the & ~0xF bitmask            */
    _stack_start = ABSOLUTE((ORIGIN(SRAM) + LENGTH(SRAM)) & ~0xF);

}