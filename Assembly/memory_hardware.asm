# ============================================================
# NEXYS A7 / NEXYS 4 DDR: MEMORY-INSTRUCTION HARDWARE DEMO
#
# Assemble in RARS, RV32, Default memory configuration:
#   .text = 0x00400000; DMEM = 0x10010000.
# No pseudoinstructions, stack, syscalls, or initialized data.
# 113 instructions, padded with nops to 128 words in the supplied image.
# Uses one word of the project's on-chip DMEM, not external DDR.
# Requires the processor's forwarding, stalls, and branch flushes.
#
# Deployment:
#   A preassembled, 128-word image is supplied as AA_IROM_MEMORY.mem.
#   Copy it to the AA_IROM.mem actually used by the Vivado project.
#   Keep AA_DMEM.mem: the scratch word is initialized by this program.
#   Rerun synthesis, implementation and bitstream generation; program
#   the board and press BTND (reset). Leave BTNU (pause) released.
#   Default IROM_DEPTH_BITS = 9 (512 bytes / 128 words) is sufficient.
#   After editing: assemble, then Dump Memory > .text > Hexadecimal
#   Text in RARS and save to the project's AA_IROM.mem.
#
# MMIO from Wrapper.v:
#   0xFFFF0060 = LED[7:0]; 0xFFFF0064 = SW[15:0]
#   0xFFFF0080 = eight-digit hexadecimal seven-segment display
# LED[8] and LED[15:9] are clock/PC debug outputs in TOP_Nexys.vhd.
#
# At reset: seven directed self-tests run automatically.
# On failure: LED[7:0] = test number, display = BAD0000N; reset to retry.
#   N=1: sw/lw, 2: lb, 3: lbu, 4: lh, 5: lhu, 6: sb, 7: sh.
# On success: enter the continuously updating interactive demo.
#   LED[7] = 1 (self-tests passed), LED[2:0] = selected operation.
#
# Switches:
#   SW[15:13] = operation: 0 lb, 1 lbu, 2 lh, 3 lhu,
#                         4 sb, 5 sh, 6 lw, 7 sw.
#   SW[9:8]   = byte lane 0..3; halfwords use SW[9] (offset 0 or 2).
#   SW[7:0]   = byte B for store demos. sh repeats B twice;
#               sw repeats B four times. SW[12:10] are unused.
# Every iteration first restores the word 0x80FF7F01, so stores
# visibly change only their selected bytes. Loads use that word.
# Display shows the full 32-bit loaded result or store readback.
#
# Example switch settings (hex) and display:
#   0300 -> FFFFFF80 (lb, lane 3)    2300 -> 00000080 (lbu, lane 3)
#   4200 -> FFFF80FF (lh, upper)     6200 -> 000080FF (lhu, upper)
#   81AA -> 80FFAA01 (sb, lane 1)    A2AA -> AAAA7F01 (sh, upper)
#   C000 -> 80FF7F01 (lw)           E05A -> 5A5A5A5A (sw)
# ============================================================

.text
.globl main
main:
    lui   x20, 0xFFFF0          # MMIO base
    lui   x21, 0x10010          # Scratch word at DMEM base
    lui   x24, 0x80FF8
    addi  x24, x24, -255        # Baseline word = 0x80FF7F01
    sw    x0, 0x60(x20)
    sw    x0, 0x80(x20)

    # 1: word store/load, including an immediate store-to-load dependency.
    addi  x31, x0, 1
    sw    x24, 0(x21)
    lw    x6, 0(x21)
    bne   x6, x24, fail

    # 2: signed bytes, negative and positive.
    addi  x31, x0, 2
    lb    x6, 3(x21)
    addi  x7, x0, -128
    bne   x6, x7, fail
    lb    x6, 1(x21)
    addi  x7, x0, 127
    bne   x6, x7, fail

    # 3: unsigned bytes with bit 7 set must have zero upper bits.
    addi  x31, x0, 3
    lbu   x6, 3(x21)
    addi  x7, x0, 128
    bne   x6, x7, fail
    lbu   x6, 2(x21)
    addi  x7, x0, 255
    bne   x6, x7, fail

    # 4: signed halfwords from both aligned halves.
    addi  x31, x0, 4
    lh    x6, 2(x21)
    lui   x7, 0xFFFF8
    addi  x7, x7, 255           # Expected 0xFFFF80FF
    bne   x6, x7, fail
    lh    x6, 0(x21)
    lui   x7, 8
    addi  x7, x7, -255          # Expected 0x00007F01
    bne   x6, x7, fail

    # 5: unsigned halfwords from both aligned halves.
    addi  x31, x0, 5
    lhu   x6, 2(x21)
    lui   x7, 8
    addi  x7, x7, 255           # Expected 0x000080FF
    bne   x6, x7, fail
    lhu   x6, 0(x21)
    lui   x7, 8
    addi  x7, x7, -255
    bne   x6, x7, fail

    # 6: sb stores only the low byte and preserves its three neighbors.
    addi  x31, x0, 6
    addi  x5, x0, -91           # 0xFFFFFFA5; only A5 should be stored
    sb    x5, 1(x21)
    lw    x6, 0(x21)
    lui   x7, 0x80FFA
    addi  x7, x7, 0x501        # Expected 0x80FFA501
    bne   x6, x7, fail

    # 7: sh stores only the low halfword and preserves the other half.
    addi  x31, x0, 7
    lui   x5, 0x1234B
    addi  x5, x5, -1075         # 0x1234ABCD; only ABCD should be stored
    sh    x5, 2(x21)
    lw    x6, 0(x21)
    lui   x7, 0xABCDA
    addi  x7, x7, 0x501        # Expected 0xABCDA501
    bne   x6, x7, fail

demo:
    lw    x5, 0x64(x20)        # Sample all switches once per iteration
    srli  x6, x5, 13           # Operation 0..7
    srli  x7, x5, 8
    andi  x7, x7, 3
    add   x22, x21, x7         # Byte address
    andi  x7, x7, 2
    add   x23, x21, x7         # Aligned halfword address
    andi  x8, x5, 255          # Store byte B
    sw    x24, 0(x21)          # Restore baseline before each demo

    beq   x6, x0, demo_lb
    addi  x7, x0, 1
    beq   x6, x7, demo_lbu
    addi  x7, x0, 2
    beq   x6, x7, demo_lh
    addi  x7, x0, 3
    beq   x6, x7, demo_lhu
    addi  x7, x0, 4
    beq   x6, x7, demo_sb
    addi  x7, x0, 5
    beq   x6, x7, demo_sh
    addi  x7, x0, 6
    beq   x6, x7, demo_lw
    jal   x0, demo_sw

demo_lb:
    lb    x10, 0(x22)
    jal   x0, display
demo_lbu:
    lbu   x10, 0(x22)
    jal   x0, display
demo_lh:
    lh    x10, 0(x23)
    jal   x0, display
demo_lhu:
    lhu   x10, 0(x23)
    jal   x0, display
demo_sb:
    sb    x8, 0(x22)
    lw    x10, 0(x21)
    jal   x0, display
demo_sh:
    slli  x9, x8, 8
    or    x9, x9, x8           # Halfword = 0xBBBB
    sh    x9, 0(x23)
    lw    x10, 0(x21)
    jal   x0, display
demo_lw:
    lw    x10, 0(x21)
    jal   x0, display
demo_sw:
    slli  x9, x8, 8
    or    x9, x9, x8
    slli  x10, x9, 16
    or    x9, x9, x10          # Word = 0xBBBBBBBB
    sw    x9, 0(x21)
    lw    x10, 0(x21)
display:
    sw    x10, 0x80(x20)
    ori   x7, x6, 0x80         # Pass flag plus operation number
    sw    x7, 0x60(x20)
    jal   x0, demo

fail:
    lui   x7, 0xBAD00
    or    x7, x7, x31
    sw    x7, 0x80(x20)
    sw    x31, 0x60(x20)
halt:
    beq   x0, x0, halt
