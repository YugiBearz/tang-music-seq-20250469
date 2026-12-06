IVERILOG ?= iverilog
VVP      ?= vvp
VERILATOR ?= verilator
GW_SH    ?= gw_sh
PROG_CLI ?= openFPGALoader

SRCS = src/sync2ff.v src/debounce.v src/tone_gen.v src/melody_seq.v src/tang_music_top.v

.PHONY: sim lint fpga prog flash clean

sim:
	$(IVERILOG) -g2012 -Wall -o sim_music src/tone_gen.v src/melody_seq.v tb/tb_music.v
	$(VVP) sim_music

lint:
	$(VERILATOR) --lint-only -Wall $(SRCS)

fpga:
	cd fpga && QT_QPA_PLATFORM=offscreen $(GW_SH) run_gowin.tcl

prog:
	$(PROG_CLI) -b tangprimer25k fpga/impl/pnr/tang_music_top.fs

flash:
	$(PROG_CLI) -b tangprimer25k -f fpga/impl/pnr/tang_music_top.fs

clean:
	rm -f sim_music *.vcd
	rm -rf fpga/impl
