TEST ?= uart_full_duplex_test

.PHONY: build run clean

build:
	vcs -full64 -sverilog -ntb_opts uvm-1.2 -timescale=1ns/1ps -f filelist.f -l compile.log

run:
	./simv +UVM_TESTNAME=$(TEST) +UVM_VERBOSITY=UVM_MEDIUM -l sim.log

clean:
	rm -rf simv* csrc* *.log *.vpd ucli.key DVEfiles
