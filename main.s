/*
 ┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓
 ┃                       PicoRiscV | Main Setup + Demo                        ┃
 ┣━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┫
 ┃                              Roberto Hernández                             ┃
 ┃                                    2026                                    ┃
 ┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛
                                                                              */

.global _start
.global main


# ────────────────────────────────────────────────────────────────────────────
#                            RP2350 Metadata Blocks
# ────────────────────────────────────────────────────────────────────────────
/*
  In order to get the raspberry pi board to boot up into the RISC-V core, we
  need to provide an image metadata block. Essentially in the pico bin
  architecture, there are several blocks which form a linked list. Within
  each block there can be specific items which tell the bootloader different
  things...
 */
.section .metadata, "a"
    .balign 256         # Blocks must be 256 byte aligned
    .word  0xFFFFDED3   # Magic Header
    # ── Item 1: IMAGE_DEF ───────────────────────────────────────────────────
    .byte  0x42         # size_flag = 0; item_type = PICOBIN_BLOCK_ITEM_1BS_IMAGE_TYPE
    .byte  0x01         # Block size (1 word)
    .hword 0x1101       # image_type_flags:
                        # [0:3]   IMAGE_TYPE_EXE
                        # [4:5]   EXE_SECURITY_UNSPECIFIED
                        # [8:10]  EXE_CPU_RISCV
                        # [12-14] EXE_CHIP_RP2350
                        # [15]    EXE TBYB (not set)
    # ── Item 2: ENTRY_POINT ─────────────────────────────────────────────────
    .byte  0x44         # size_flag = 0, item_type = PICOBIN_BLOCK_ITEM_1BS_ENTRY_POINT
    .byte  0x04         # Block size (3 words)
    .hword 0x0000       # Padding
    .word  _start       # Initial PC
    .word  _stack_start # Initial SP
    .word  _stack_limit # SP limit address
    # ── Item 3: LAST_ITEM ───────────────────────────────────────────────────
    .byte  0xFF         # size_flag = 1; item_type = BLOCK_ITEM_LAST
    .hword 0x0005       # Item 1 + Item 2 = 1 + 4 words
    .byte  0x00         # Padding
    # ────────────────────────────────────────────────────────────────────────
    .word  0x00000000   # Link Address (only one block, link to self)
    .word  0xAB123579   # Magic Footer

.data
    counter: .byte, 0

.section .rodata
# ────────────────────────────────────────────────────────────────────────────
# 7 Segment Display Lookup Table
# ────────────────────────────────────────────────────────────────────────────
# Encodes signal values for 0, 1, 2, ... , F hexadecimal values.
# Signals are 0bGFEDCBA
SS_lookup_table:
    .byte 0b00111111  # 0
    .byte 0b00000110  # 1
    .byte 0b01011011  # 2
    .byte 0b01001111  # 3
    .byte 0b01100110  # 4
    .byte 0b01101101  # 5
    .byte 0b01111101  # 6
    .byte 0b00000111  # 7
    .byte 0b01111111  # 8
    .byte 0b01101111  # 9
    .byte 0b01110111  # A
    .byte 0b01111100  # B
    .byte 0b00111001  # C
    .byte 0b01011110  # D
    .byte 0b01111001  # E
    .byte 0b01110001  # F

.text

# ────────────────────────────────────────────────────────────────────────────
# IO BANK
# ────────────────────────────────────────────────────────────────────────────
.equ IO_BANK0_BASE, 0x40028000  # Base address for the user bank IO registers

# ── Status Registers ────────────────────────────────────────────────────────
.equ GPIO2_STATUS,   0x010
.equ GPIO3_STATUS,   0x018
.equ GPIO4_STATUS,   0x020
.equ GPIO5_STATUS,   0x028
.equ GPIO6_STATUS,   0x030
.equ GPIO7_STATUS,   0x038
.equ GPIO8_STATUS,   0x040
.equ GPIO9_STATUS,   0x048
.equ GPIO10_STATUS,  0x050
.equ GPIO11_STATUS,  0x058
.equ GPIO12_STATUS,  0x060

# ── Control Registers ───────────────────────────────────────────────────────
.equ GPIO2_CTRL,     0x014
.equ GPIO3_CTRL,     0x01C
.equ GPIO4_CTRL,     0x024
.equ GPIO5_CTRL,     0x02C
.equ GPIO6_CTRL,     0x034
.equ GPIO7_CTRL,     0x03C
.equ GPIO8_CTRL,     0x044
.equ GPIO9_CTRL,     0x04C
.equ GPIO10_CTRL,    0x054
.equ GPIO11_CTRL,    0x05C
.equ GPIO12_CTRL,    0x064

.equ PROC0_INTE0,  0x248  # Interrupt Enable for proc0
.equ INTR0,        0x230  # Raw Interrupts for GPIO 0-7

# ────────────────────────────────────────────────────────────────────────────
# Sincle-Cycle Input/Output
# ────────────────────────────────────────────────────────────────────────────
.equ SIO_BASE,     0xD0000000  # Base address for the SIO
.equ GPIO_OUT,     0x010       # Offset for GPIO output value
.equ GPIO_OUT_SET, 0x018       # Offset for output value set register
.equ GPIO_OUT_CLR, 0x020       # Offset for output value clear register
.equ GPIO_OUT_XOR, 0x028       # Offset for atomic XOR register
.equ GPIO_OE_SET,  0x038       # Offset for atomic output enable set

# ────────────────────────────────────────────────────────────────────────────
# Pad Control
# ────────────────────────────────────────────────────────────────────────────
.equ PAD_BASE,   0x40038000
.equ PAD_GPIO2,  0x0C
.equ PAD_GPIO3,  0x10
.equ PAD_GPIO4,  0x14
.equ PAD_GPIO5,  0x18
.equ PAD_GPIO6,  0x1C
.equ PAD_GPIO7,  0x20
.equ PAD_GPIO8,  0x24
.equ PAD_GPIO9,  0x28
.equ PAD_GPIO10, 0x2C
.equ PAD_GPIO11, 0x30
.equ PAD_GPIO12, 0x34


# ────────────────────────────────────────────────────────────────────────────
# Control & Status Registers
# ────────────────────────────────────────────────────────────────────────────
.equ MEIEA_OFFSET, 0xBE0  # Machine External Interrupt Enable Array
.equ MEIPA_OFFSET, 0xBE1  # Machine External Interrupt Pending Array


.balign 64
_trap_vec_table:
    j _exception_handler

    .org _trap_vec_table + (4 * 3)
    j _soft_handler

    .org _trap_vec_table + (4 * 7)
    j _timer_handler

    .org _trap_vec_table + (4 * 11)
    j _external_handler

_exception_handler:
    j _start

_soft_handler:
    j _soft_handler  # Not implemented

_timer_handler:
    j _timer_handler  # Not Implemented

_external_handler:
    addi sp, sp, -16
    sw s1, 0(sp)
    sw s2, 4(sp)
    # ── Stack ───────────────────────────────────────────────────────────────

    li s1, SIO_BASE
    li s2, (1 << 3) # Pin 3

    sw s2, GPIO_OUT_XOR(s1) # Toggle LED

    li s1, (1 << 19)  # GPIO4 EDGE HIGH interrupt pending bitmask
    li s2, IO_BANK0_BASE
    sw s1, INTR0(s2)  # Clear inturrupt pending bit

    lw x0, INTR0(s2)  # Read back to ensure interrupt is fully cleared

    # ── Restore Stack ───────────────────────────────────────────────────────
    lw s2, 4(sp)
    lw s1, 0(sp)
    addi sp, sp, 16

    mret


_start:

    la sp, _stack_start

    # ────────────────────────────────────────────────────────────────────────
    # Interrupt Setup
    # ────────────────────────────────────────────────────────────────────────
    la t0, _trap_vec_table
    csrw mtvec, t0         # Write our trap handler address into mtvec
    csrrsi x0, mtvec, 0x1  # Set mtvec to VECTORED mode

    li t0, (1 << 11)  # External Interrupt Enable
    csrw mie, t0      # Enable external interrupts

    li t0, (1 << 3)   # MIE interrupt enable
    csrw mstatus, t0  # Enable interrupts in general

    li t0, 0x00200001  # We need to enable IO_IRQ_BANK0 interrupts from
                       # Hazard3's internal interrupt controller.
                       # Annoyingly, they've set up the register to be windowed.
                       # IO_IRQ_BANK0 corresponds to bit 21, so we need to set:
                       #   WINDOW: 0020 (5)
                       #   INDEX:  0001 (bit range 16:31)
    csrw MEIEA_OFFSET, t0

    # ────────────────────────────────────────────────────────────────────────
    # GPIO Setup
    # ────────────────────────────────────────────────────────────────────────
    li t1, IO_BANK0_BASE
    li t2, SIO_BASE
    li t3, PAD_BASE

    # ── Pin 2 ───────────────────────────────────────────────────────────────
    li t0, 0x05  # FUNCSEL value to enable SIO
    sw t0, GPIO2_CTRL(t1)

    li t0, (1 << 2)  # 4 → 100 or pin 2
    sw t0, GPIO_OE_SET(t2)   # Set pin 2 as an output
    sw t0, GPIO_OUT_SET(t2)  # Write HIGH to pin 2

    lw t0, PAD_GPIO2(t3)  # Get current value in GPIO2 Pad register
    andi t0, t0, ~0x100   # Clear pad isolation
    ori t0, t0, 0x30      # Set drive strength to 12 mA
    sw t0, PAD_GPIO2(t3)  # Save pad value

    # ── Pin 3 ──────────────────────────────────────────────────────────────
    li t0, 0x05  # FUNCSEL value to enable SIO
    sw t0, GPIO3_CTRL(t1)

    li t0, (1 << 3)          # Pin 3
    sw t0, GPIO_OE_SET(t2)   # Set pin 3 as an output
    sw t0, GPIO_OUT_SET(t2)  # Write HIGH to pin 3

    lw t0, PAD_GPIO3(t3)  # Get current value in GPIO3 Pad register
    andi t0, t0, ~0x100   # Clear pad isolation
    sw t0, PAD_GPIO3(t3)  # Save pad value

    # ── Pin 4 ───────────────────────────────────────────────────────────────
    li t0, 0x05  # FUNCSEL value to enable SIO
    sw t0, GPIO4_CTRL(t1)

    lw t0, PAD_GPIO4(t3)  # Get current value in GPIO3 Pad register
    andi t0, t0, ~0x100   # Clear pad isolation
    ori t0, t0, (1 << 6)  # Set IE: Input Enable
    sw t0, PAD_GPIO4(t3)  # Save pad value

    li t0, (1 << 19)  # GIPO4_EDGE_HIGH
    sw t0, PROC0_INTE0(t1)

    # ── 7-Segment Display Pins ──────────────────────────────────────────────
    #     ┌─ 5 ─┐       │  The module I'm using is annoyingly common-anode
    #    10     6       │  so all of these LEDs are turned on by setting the
    #     ├─ 11─┤       │  pin LOW. I'm going to invert them.
    #     9     7       │
    #     └─ 8 ─┘ o 12  │
    # ────────────────────────────────────────────────────────────────────────
    # Enable SIO for all 7-Seg Pins
    li t0, 0x00001005 # OUTOVER [13:12]=0x1 → Invert Signal;
                      # FUNCSEL [4:0]=0x5 → SIO
    sw t0, GPIO5_CTRL(t1)
    sw t0, GPIO6_CTRL(t1)
    sw t0, GPIO7_CTRL(t1)
    sw t0, GPIO8_CTRL(t1)
    sw t0, GPIO9_CTRL(t1)
    sw t0, GPIO10_CTRL(t1)
    sw t0, GPIO11_CTRL(t1)
    sw t0, GPIO12_CTRL(t1)

    # Enable output for all 7-Seg Pins
    li t0, 0x1FE0  # Bitmask for pins 5-12
    sw t0, GPIO_OE_SET(t2)

    # Connect Pads
    li t3, PAD_BASE + 0x3000  # Atomic bitmask clear on write address
    li t0, (1 << 8) | (1 << 2)  # Bit 8 (Isolation latches) and Bit 2 (pulldown)
    sw t0, PAD_GPIO5(t3)
    sw t0, PAD_GPIO6(t3)
    sw t0, PAD_GPIO7(t3)
    sw t0, PAD_GPIO8(t3)
    sw t0, PAD_GPIO9(t3)
    sw t0, PAD_GPIO10(t3)
    sw t0, PAD_GPIO11(t3)
    sw t0, PAD_GPIO12(t3)

    # Clear all GPIO outputs
    sw zero, GPIO_OUT(t2)

    j main

# ────────────────────────────────────────────────────────────────────────────
# 7 Segment output helper
# ────────────────────────────────────────────────────────────────────────────
# a0: Hexadecimal character to display
#
# This helper routine will
display_7seg:
    addi sp, sp, -16
    sw s1, 0(sp)
    sw t1, 4(sp)
    sw a0, 8(sp)
    # ── Stack Init ──────────────────────────────────────────────────────────

    # Sanitize a0: Prevent out of bounds fetch
    andi a0, a0, 0xF

    # Get current GPIO Pin Values
    li t1, SIO_BASE
    lw t1, GPIO_OUT(t1)  # Get current output value
    li s1, ~0b111111100000 # Bitmask for relevant signals
    and t1, t1, s1  # Clear relevant signals

    # Get signal values from lookup table
    la s1, SS_lookup_table
    add s1, s1, a0  # LUT Address + Value to lookup = Signal value address
    lbu s1, 0(s1)  # Contains signal values for pins

    # Set Corresponding GPIO Pin Values
    slli s1, s1, 5  # Pin 5 maps to the first pin used for the 7seg display
    or s1, s1, t1  # Apply pin values to GPIO 31...0 output set

    li t1, SIO_BASE
    sw s1, GPIO_OUT(t1)  # Store final Values

    # ── Stack Restore ───────────────────────────────────────────────────────
    lw a0, 8(sp)
    lw t1, 4(sp)
    lw s1, 0(sp)
    addi sp, sp, 16
    ret

main:
    li t0, 4
    li t3, 0x300000

    loop:
        addi t3, t3, -1
        bgtz t3, loop
        sw t0, GPIO_OUT_XOR(t2)
        li t3, 0x100000

        la t4, counter
        lbu t5, 0(t4)
        addi a0, t5, 1
        sb a0, 0(t4)
        jal display_7seg

        j loop
