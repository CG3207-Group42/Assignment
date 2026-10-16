
# ============================================================
# NEXYS 4 DDR: RV32M HARDWARE DEMO
#
# Inputs:
#   DIP[7:0]   = operand A
#   DIP[15:8]  = operand B
#
# Buttons (assumed active-high):
#   btnL (PB[0]) = MUL
#   btnC (PB[1]) = DIV  (signed 8-bit operands)
#   btnR (PB[2]) = DIVU (unsigned 8-bit operands)
#
# Outputs:
#   LEDs at 0xFFFF0060
#   7-segment display at 0xFFFF0080
#
# MMIO:
#   DIP switches: 0xFFFF0064
#   Push buttons: 0xFFFF0068
#
# No pseudoinstructions.
# ============================================================

.text
.globl main

main:
    # x20 = MMIO base address 0xFFFF0000
    lui   x20, 0xFFFF0

# ------------------------------------------------------------
# Poll for a button press
# ------------------------------------------------------------
poll_buttons:
    lw    x6, 0x68(x20)
    andi  x7, x6, 7
    beq   x7, x0, poll_buttons

    # btnR = MUL, btnC = DIV, btnL = DIVU
    andi  x7, x6, 1
    bne   x7, x0, do_mul

    andi  x7, x6, 2
    bne   x7, x0, do_div

    andi  x7, x6, 4
    bne   x7, x0, do_divu

    jal   x0, poll_buttons

# ------------------------------------------------------------
# Read and extract the two 8-bit operands
# ------------------------------------------------------------
read_operands:
    lw    x5, 0x64(x20)       # Read all DIP switches

    andi  x10, x5, 255        # x10 = operand A (DIP[7:0])

    srli  x11, x5, 8
    andi  x11, x11, 255      # x11 = operand B (DIP[15:8])

    jalr  x0, 0(x1)           # Return to selected operation

# ------------------------------------------------------------
# MUL: signed or unsigned low 32-bit product
# ------------------------------------------------------------
do_mul:
    jal   x1, read_operands
    mul   x14, x10, x11
    jal   x0, display_result

# ------------------------------------------------------------
# DIV: interpret each input byte as signed 8-bit
# ------------------------------------------------------------
do_div:
    jal   x1, read_operands

    # Sign-extend operand A from 8 bits to 32 bits
    slli  x10, x10, 24
    srai  x10, x10, 24

    # Sign-extend operand B from 8 bits to 32 bits
    slli  x11, x11, 24
    srai  x11, x11, 24

    # Avoid division by zero if the switches are set to zero.
    beq   x11, x0, divide_by_zero

    div   x14, x10, x11
    jal   x0, display_result

# ------------------------------------------------------------
# DIVU: interpret both input bytes as unsigned
# ------------------------------------------------------------
do_divu:
    jal   x1, read_operands

    # Avoid division by zero if the switches are set to zero.
    beq   x11, x0, divide_by_zero

    divu  x14, x10, x11
    jal   x0, display_result

# ------------------------------------------------------------
# Defensive handling for a zero divisor
# Result follows RISC-V division-by-zero semantics.
# ------------------------------------------------------------
divide_by_zero:
    addi  x14, x0, -1         # Result = 0xFFFFFFFF
    jal   x0, display_result

# ------------------------------------------------------------
# Display the result
# ------------------------------------------------------------
display_result:
    sw    x14, 0x60(x20)      # LEDs: low 16 bits physically visible
    sw    x14, 0x80(x20)      # Seven-segment display

# ------------------------------------------------------------
# Wait until all three buttons are released
# Prevent repeated execution while a button is held.
# ------------------------------------------------------------
wait_release:
    lw    x6, 0x68(x20)
    andi  x7, x6, 7
    bne   x7, x0, wait_release

    jal   x0, poll_buttons
