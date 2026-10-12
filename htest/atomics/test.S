# Self-checking program for picorv32a: every atomic instruction, the register overlaps a compiler
# emits (rd = rs2), lr/sc success and its three ways to fail, an AMO whose write the bus refuses once,
# and last a misaligned AMO, which must trap. The result goes to 0x1000_0000: 1 for pass, otherwise
# the number of the failing check times two plus one.
#
# 0x1000_0004  write: the bus refuses the next exclusive write once (as if another master had
#              written the word in between). Meaningful with LOCAL_RESERVATION = 0 only
# 0x1000_0008  read: how many exclusive writes the bus has refused

#define CHECK(n, reg, value) li gp, n; li t6, value; bne reg, t6, fail
#define MEM(n, value) lw t5, 0(s0); CHECK(n, t5, value)

.section .text
.global _start
_start:
    la s0, word
    li s1, 0x10000000

    # amoswap, rd and rs2 apart
    li t0, 0x11111111
    sw t0, 0(s0)
    li a1, 0x22222222
    amoswap.w a0, a1, (s0)
    CHECK(1, a0, 0x11111111)
    MEM(2, 0x22222222)

    # amoswap with rd = rs2, what GCC emits for an atomic exchange
    li a0, 0x33333333
    amoswap.w a0, a0, (s0)
    CHECK(3, a0, 0x22222222)
    MEM(4, 0x33333333)

    # amoswap with rd = rs1
    mv a2, s0
    li a1, 0x44444444
    amoswap.w a2, a1, (a2)
    CHECK(5, a2, 0x33333333)
    MEM(6, 0x44444444)

    li a1, 0x01010101
    amoadd.w a0, a1, (s0)
    CHECK(7, a0, 0x44444444)
    MEM(8, 0x45454545)

    li a1, 0x0f0f0f0f
    amoxor.w a0, a1, (s0)
    MEM(9, 0x4a4a4a4a)
    amoand.w a0, a1, (s0)
    MEM(10, 0x0a0a0a0a)
    li a1, 0xf0000000
    amoor.w a0, a1, (s0)
    MEM(11, 0xfa0a0a0a)

    # signed and unsigned minimum and maximum of 0xfa0a0a0a (negative) and 5
    li a1, 5
    amomin.w a0, a1, (s0)
    MEM(12, 0xfa0a0a0a)
    amomax.w a0, a1, (s0)
    MEM(13, 5)
    li a1, 0x80000000
    amomaxu.w a0, a1, (s0)
    MEM(14, 0x80000000)
    li a1, 7
    amominu.w a0, a1, (s0)
    CHECK(15, a0, 0x80000000)
    MEM(16, 7)

    # lr/sc: success
    lr.w a0, (s0)
    CHECK(17, a0, 7)
    li a1, 8
    sc.w a2, a1, (s0)
    CHECK(18, a2, 0)
    MEM(19, 8)
    # a second sc without a new lr fails and leaves memory alone
    li a1, 9
    sc.w a2, a1, (s0)
    CHECK(20, a2, 1)
    MEM(21, 8)
    # sc to another word than the one reserved fails
    lr.w a0, (s0)
    addi a3, s0, 4
    sc.w a2, a1, (a3)
    CHECK(22, a2, 1)
    lw t5, 4(s0)
    CHECK(23, t5, 0)
    # sc with rd = rs2
    lr.w a0, (s0)
    li a2, 10
    sc.w a2, a2, (s0)
    CHECK(24, a2, 0)
    MEM(25, 10)

    # the bus refuses the write of the next AMO once: it must start over and still add exactly once
    lw s2, 8(s1)
    sw zero, 4(s1)
    li a1, 5
    amoadd.w a0, a1, (s0)
    lw t0, 8(s1)
    sub t0, t0, s2
    lw t1, 12(s1)
    bnez t1, 1f
    # with a local reservation the bus refuses nothing
    li t1, 0
    j 2f
1:  li t1, 1
2:  li gp, 26
    bne t0, t1, fail
    CHECK(27, a0, 10)
    MEM(28, 15)

    li t0, 1
    sw t0, 0(s1)
    # a misaligned address is not an atomic access: the core traps
    addi a2, s0, 1
    amoadd.w a0, a1, (a2)
3:  j 3b

fail:
    slli gp, gp, 1
    ori gp, gp, 1
    sw gp, 0(s1)
4:  j 4b

.section .data
.balign 4
word: .word 0, 0
