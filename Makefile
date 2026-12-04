IVERILOG  ?= iverilog
VVP       ?= vvp
VERILATOR ?= verilator

SRCS = src/sync2ff.v src/debounce.v src/tone_gen.v src/melody_seq.v

.PHONY: sim lint clean

sim:
	$(IVERILOG) -g2012 -Wall -o sim_music src/tone_gen.v src/melody_seq.v tb/tb_music.v
	$(VVP) sim_music

lint:
	$(VERILATOR) --lint-only -Wall -Wno-MULTITOP $(SRCS)

clean:
	rm -f sim_music *.vcd
