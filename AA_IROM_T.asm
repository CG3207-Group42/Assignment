# ================================================================
# RV32I PROCESSOR TEST PROGRAM
#
# 125 instructions
# Fits in IROM[0:127]
#
# Failure:
#   LEDs = failure code
#
# Success:
#   LEDs = 0xA5XX
#   XX = DIP[7:0]
#
# No pseudoinstructions.
# ================================================================


.eqv MMIO_BASE       0xFFFF0000

.eqv DIP_OFF         0x64
.eqv LED_OFF         0x60


# ================================================================
# MMIO SETUP
# ================================================================

lui     x30, 0xFFFF0
addi    x30, x30, 0x060       # x30 = LED address

addi    x28, x30, 4           # x28 = DIP address
lw      x29, 0(x28)            # read DIP switches

addi    x20, x0, 0x100         # DMEM test address


# ================================================================
# TEST 1 : LUI
# ================================================================

addi    x31, x0, 1

lui     x5, 0xABCDE       # Expected: ABCDE000

# Check upper bits by shifting them into the lower portion
srli    x6, x5, 16        # Expected: 0000ABCD

# Construct expected ABCD using legal immediate operations
lui     x7, 0x0000B       # Expected: 0000B000
addi    x7, x7, -1075     # Expected: 0000ABCD
bne     x6, x7, FAIL

# Check the low 12 bits are zero
slli    x6, x5, 20
bne     x6, x0, FAIL

# ================================================================
# TEST 2 : ADD / ADDI / SUB
# ================================================================

addi    x31, x0, 2

lui     x5, 0x12345
addi    x5, x5, 0x678          # x5 = 0x12345678

lui     x6, 0x11111
addi    x6, x6, 0x111          # x6 = 0x11111111

add     x7, x5, x6
sub     x7, x7, x6

bne     x7, x5, FAIL


# ================================================================
# TEST 3 : AND / ANDI
#
# x20 = 0x100
#
# AND:
#   0x100 & 0x100 = 0x100
#
# ANDI:
#   0x100 & 0x0FF = 0
# ================================================================

addi    x31, x0, 3

and     x7, x20, x20
bne     x7, x20, FAIL

andi    x7, x7, 0x0FF
bne     x7, x0, FAIL


# ================================================================
# TEST 4 : OR / ORI / XORI
#
# OR:
#   0x100 | 0 = 0x100
#
# ORI:
#   0x100 | 1 = 0x101
#
# XORI:
#   0x101 ^ 1 = 0x100
#
# Thus XORI is also dependent on the ORI result.
# ================================================================

addi    x31, x0, 4

or      x7, x20, x0
bne     x7, x20, FAIL

ori     x7, x20, 1
xori    x7, x7, 1

bne     x7, x20, FAIL


# ================================================================
# TEST 5 : SW / LW
# ================================================================

addi    x31, x0, 5

sw      x7, 0(x20)
lw      x21, 0(x20)

bne     x21, x7, FAIL


# ================================================================
# TEST 6 : CONDITIONAL BRANCHES
# ================================================================

addi    x31, x0, 6

# Test values
addi    x25, x0, -1          # x25 = 0xFFFFFFFF = -1
addi    x26, x0, 1           # x26 = +1
addi    x27, x0, -1          # x27 = 0xFFFFFFFF

addi    x8, x0, 0


# ----------------------------
# BEQ: must be taken
# ----------------------------

beq     x20, x20, B1
addi    x8, x8, 1
B1:


# ----------------------------
# BNE: must be taken
# ----------------------------

bne     x20, x26, B2
addi    x8, x8, 1
B2:


# ----------------------------
# BLT: must be taken
# -1 < +1
# ----------------------------

blt     x25, x26, B3
addi    x8, x8, 1
B3:


# ----------------------------
# BGE: must be taken
# +1 >= -1
# ----------------------------

bge     x26, x25, B4
addi    x8, x8, 1
B4:


# ----------------------------
# BLTU: must be taken
# 0x100 < 0xFFFFFFFF
# ----------------------------

bltu    x20, x27, B5
addi    x8, x8, 1
B5:


# ----------------------------
# BGEU: must be taken
# 0xFFFFFFFF >= 0x100
# ----------------------------

bgeu    x27, x20, B6
addi    x8, x8, 1
B6:


# Correct value = 0

addi    x9, x0, 0

bne     x8, x9, FAIL


# ================================================================
# TEST 7 : JAL
#
# auipc x10,0 gives address P.
#
# JAL is 4 bytes later:
#
#     link = P + 8
#
# The failure instructions are skipped if JAL works.
# ================================================================

addi    x31, x0, 7

auipc   x10, 0

jal     x11, J1

# Should never execute
addi    x31, x0, 7
jal     x0, FAIL

J1:

addi    x12, x10, 8

bne     x11, x12, FAIL


# ================================================================
# TEST 8 : JALR
#
# Layout:
#
# P+0   AUIPC
# P+4   ADDI
# P+8   JALR
# P+12  failure guard
# P+16  jump over target
# P+20  target
#
# Target = P + 20
# Link   = P + 12
# ================================================================

addi    x31, x0, 8

auipc   x13, 0

addi    x14, x13, 20

jalr    x16, 0(x14)

# Should never execute
addi    x31, x0, 8
jal     x0, FAIL

J2:

addi    x17, x13, 12

bne     x16, x17, FAIL


# ================================================================
# TEST 9 : AUIPC
#
# x13 = P
# x14 = (P+4) + 0x1000
# ================================================================

addi    x31, x0, 9

auipc   x13, 0
auipc   x14, 1

addi    x15, x13, 4

lui     x16, 1

add     x15, x15, x16

bne     x14, x15, FAIL


# ================================================================
# TEST 10 : SLL / SLLI
#
# 1 << 4 = 16
# 16 << 1 = 32
# ================================================================

addi    x31, x0, 10

addi    x20, x0, 1
addi    x21, x0, 4

sll     x22, x20, x21
slli    x22, x22, 1

addi    x23, x0, 0x20

bne     x22, x23, FAIL


# ================================================================
# TEST 11 : SRL / SRA / SRLI / SRAI
#
# x20 = 0x80000000
#
# Logical:
#   0x80000000 >> 5 = 0x04000000
#
# Arithmetic:
#   0x80000000 >>> 5 = 0xFC000000
#
# This deliberately distinguishes SRL from SRA.
# ================================================================

addi    x31, x0, 11

lui     x20, 0x80000

addi    x21, x0, 5


# SRL

srl     x22, x20, x21

lui     x23, 0x04000

bne     x22, x23, FAIL


# SRA

sra     x22, x20, x21

lui     x23, 0xFC000

bne     x22, x23, FAIL


# SRLI

srli    x22, x20, 5

lui     x23, 0x04000

bne     x22, x23, FAIL


# SRAI

srai    x22, x20, 5

lui     x23, 0xFC000

bne     x22, x23, FAIL


# ================================================================
# TEST 12 : SLT / SLTU / SLTI / SLTIU
#
# x25 = -1
# x26 = +1
#
# SLT:
#   -1 < +1 -> 1
#
# SLTU:
#   0xFFFFFFFF < 1 -> 0
#
# SLTI:
#   -1 < 1 -> 1
#
# SLTIU:
#   0xFFFFFFFF < 1 -> 0
#
# Sum = 2
# ================================================================

addi    x31, x0, 12

slt     x22, x25, x26
sltu    x23, x25, x26

slti    x24, x25, 1
sltiu   x20, x25, 1

add     x22, x22, x23
add     x22, x22, x24
add     x22, x22, x20

addi    x23, x0, 2

bne     x22, x23, FAIL


# ================================================================
# ALL TESTS PASSED
#
# LEDs = 0xA5XX
#
# XX = lower 8 DIP switch bits
# ================================================================

andi    x29, x29, 0x0FF

lui     x28, 0xA5
srli    x28, x28, 4

or      x28, x28, x29

sw      x28, 0(x30)


P:
beq     x0, x0, P


# ================================================================
# FAILURE HANDLER
#
# x31 contains the test number.
# ================================================================

FAIL:

sw      x31, 0(x30)

E:
beq     x0, x0, E