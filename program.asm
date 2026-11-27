# ------------------------------------------------------------
# Easier RISC-V branch/JAL pipeline test
#
# Tests:
#   add, addi, or
#   lw, sw
#   bne, beq
#   jal
#
# Expected final:
#   x1  = 0x0000002c   # return address from jal
#   x5  = 0
#   x6  = 6
#   x7  = 1
#   x8  = 6
#   x9  = 7
#   x10 = 5
#   x11 = 11           # unchanged, FAIL must not execute
#   x12 = 5
#   DMem[0] = 6
#   DMem[1] = 5
# ------------------------------------------------------------

    addi x5,  x0, 3        # x5 = loop counter = 3
    addi x6,  x0, 0        # x6 = sum = 0
    addi x7,  x0, 1        # x7 = 1

LOOP:
    add  x6,  x6, x5       # x6 = x6 + x5
                            # final x6 = 3 + 2 + 1 = 6

    addi x5,  x5, -1       # x5--
                            # branch below uses x5 immediately

    bne  x5,  x0, LOOP     # taken twice, not taken once
                            # tests forwarding into branch + branch flush

    sw   x6,  0(x0)        # Mem[0] = 6
                            # tests store-data forwarding

    lw   x8,  0(x0)        # x8 = 6

    add  x9,  x8, x7       # x9 = 7
                            # load-use stall required

    beq  x9,  x7, FAIL     # not taken, since 7 != 1

    jal  x1,  SKIP         # x1 = PC + 4
                            # wrong-path instructions below must be flushed

    addi x10, x0, 99       # wrong path, must be flushed
    add  x10, x10, x10     # wrong path, must be flushed

SKIP:
    addi x10, x0, 5        # x10 = 5

    beq  x10, x10, DONE    # taken
                            # following instruction must be flushed

    addi x11, x0, 123      # wrong path / FAIL-like marker

DONE:
    or   x12, x10, x7      # x12 = 5 | 1 = 5

    sw   x12, 4(x0)        # Mem[4] = 5

FAIL:
    # Program should not reach FAIL through the earlier beq.
    # x11 should remain its initial value, 11.