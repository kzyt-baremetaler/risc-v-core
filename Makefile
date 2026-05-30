all:	tb_riscv.vcd
tb_riscv.vcd:	a.out
	vvp a.out
a.out:	risc-v-core.sv test.v
	iverilog -g2005-sv -I . test.v
