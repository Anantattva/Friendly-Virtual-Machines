	.attribute	4, 16
	.attribute	5, "rv32i2p1"
	.file	"add_test.c"
	.text
	.globl	add_test                        # -- Begin function add_test
	.p2align	2
	.type	add_test,@function
add_test:                               # @add_test
# %bb.0:
	addi	sp, sp, -32
	sw	ra, 28(sp)                      # 4-byte Folded Spill
	sw	s0, 24(sp)                      # 4-byte Folded Spill
	addi	s0, sp, 32
	sw	a0, -12(s0)
	sw	a1, -16(s0)
	lw	a0, -12(s0)
	lw	a1, -16(s0)
	add	a0, a0, a1
	sw	a0, -20(s0)
	lw	a0, -20(s0)
	addi	a0, a0, -5
	sw	a0, -24(s0)
	#APP
	ebreak
	#NO_APP
	lw	a0, -24(s0)
	lw	ra, 28(sp)                      # 4-byte Folded Reload
	lw	s0, 24(sp)                      # 4-byte Folded Reload
	addi	sp, sp, 32
	ret
.Lfunc_end0:
	.size	add_test, .Lfunc_end0-add_test
                                        # -- End function
	.ident	"clang version 21.1.8"
	.section	".note.GNU-stack","",@progbits
	.addrsig
