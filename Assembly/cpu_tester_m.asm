# ============================================================
# RV32M TEST PROGRAM: MUL, DIV, DIVU
#
# Assemble with RARS using RV32IM.
#
# Data memory base: 0x10010000
# Results are stored at offsets 0 through 28.
#
# No pseudoinstructions are used.
# Divisors are always nonzero.
# ============================================================

.text
.globl main

main:
    # --------------------------------------------------------
    # Test 1: MUL - positive operands
    # 7 * 6 = 42
    # Expected x3 = 0x0000002A
    # --------------------------------------------------------
    addi x1, x0, 7
    addi x2, x0, 6
    mul  x3, x1, x2

    # --------------------------------------------------------
    # Test 2: MUL - negative operand
    # -7 * 6 = -42
    # Expected x4 = 0xFFFFFFD6
    # --------------------------------------------------------
    addi x5, x0, -7
    mul  x4, x5, x2

    # --------------------------------------------------------
    # Test 3: DIV - negative dividend
    # -43 / 6 = -7 (truncate toward zero)
    # Expected x9 = 0xFFFFFFF9
    # --------------------------------------------------------
    addi x10, x0, -43
    addi x11, x0, 6
    div  x9, x10, x11

    # --------------------------------------------------------
    # Test 4: DIV - negative divisor
    # 43 / -6 = -7
    # Expected x12 = 0xFFFFFFF9
    # --------------------------------------------------------
    addi x13, x0, 43
    addi x14, x0, -6
    div  x12, x13, x14

    # --------------------------------------------------------
    # Test 5: DIVU - unsigned interpretation
    # 0xFFFFFFF4 / 3 = 1431655761
    # Expected x15 = 0x55555551
    # --------------------------------------------------------
    addi x16, x0, -12
    addi x17, x0, 3
    divu x15, x16, x17

    # --------------------------------------------------------
    # Test 6: Signed overflow
    # INT_MIN / -1 = INT_MIN (RV32M)
    # Expected x24 = 0x80000000
    # --------------------------------------------------------
    lui  x22, 0x80000
    addi x19, x0, -1
    div  x24, x22, x19

    # --------------------------------------------------------
    # Store results to data memory for easy inspection
    # --------------------------------------------------------
    lui  x20, 0x10010

    sw   x3,  0(x20)
    sw   x4,  4(x20)
    sw   x9,  8(x20)
    sw   x12, 12(x20)
    sw   x15, 16(x20)
    sw   x24, 20(x20)

	# --------------------------------------------------------
    # For 100MHz clock, this should take 2900ns
    # --------------------------------------------------------

done:
    jal  x0, done