VERILATOR ?= verilator

BUILD_DIR = /tmp/opencode/small_soc_tb

RTL_FILES = \
	../alu.v \
	../control_unit.v \
	../instruction_decoder.v \
	../program_counter.v \
	../reg_file.v \
	../data_memory.v \
	../instruction_rom.v \
	../cpu.v

TB_FILES = \
	cpu_interface.sv \
	cpu_transaction.sv \
	cpu_generator.sv \
	cpu_driver.sv \
	cpu_monitor.sv \
	cpu_scoreboard.sv \
	cpu_assertions.sv \
	cpu_environment.sv \
	cpu_tb.sv

all: build run

build:
	$(VERILATOR) --binary --timing --assert --trace \
		--timescale '1ns/1ps' \
		--x-initial 0 --x-assign 0 \
		-Wno-fatal -Wno-lint \
		--Mdir $(BUILD_DIR) \
		--top-module cpu_tb $(RTL_FILES) $(TB_FILES)

run:
	$(BUILD_DIR)/Vcpu_tb

clean:
	rm -rf obj_dir $(BUILD_DIR)

.PHONY: all build run clean
