# Small SoC

A small 32-bit single-cycle CPU SoC written in Verilog, with a UVM-style
SystemVerilog testbench and Vivado-style schematic generation flow.

## Design

Modules:

| File                     | Module            | Function                              |
| ------------------------ | ----------------- | ------------------------------------- |
| `cpu.v`                  | `cpu`             | Top level (instantiates all blocks)   |
| `program_counter.v`      | `program_counter` | PC, increments by 4, async reset      |
| `instruction_rom.v`      | `instruction_rom` | 8-word instruction memory             |
| `instruction_decoder.v`  | `instruction_decoder` | Extracts opcode / rd / rs1 / rs2  |
| `control_unit.v`         | `control_unit`    | Decodes control + ALU op signals      |
| `register_file.v`        | `register_file`   | 256 x 32-bit register file            |
| `alu.v`                  | `alu`             | Add / Sub / Mul / Div                 |
| `data_memory.v`          | `data_memory`     | 256 x 32-bit data memory              |
| `prog.hex`               | -                 | Program memory hex file (template)    |

### Instruction encoding

`| opcode[7:0] | rd[7:0] | rs1[7:0] | rs2[7:0] |`

| Opcode | Mnemonic | Control                                    |
| ------ | -------- | ------------------------------------------ |
| `0x01` | LOAD     | mem_read, reg_write                        |
| `0x02` | STORE    | mem_write                                  |
| `0x03` | ADD      | alu_op=0001, reg_write                     |
| `0x04` | SUB      | alu_op=0010, reg_write                     |
| `0x05` | MUL      | alu_op=0011, reg_write                     |
| `0x06` | DIV      | alu_op=0100, reg_write                     |
| `0x07` | BRANCH   | branch (tied off at top level)             |
| other  | NOP      | -                                          |

Program stored in `instruction_rom.v`:

| PC   | Instruction | Meaning             |
| ---- | ----------- | ------------------- |
| 0x00 | `01010200`  | LOAD R1, [0x200]    |
| 0x04 | `01020204`  | LOAD R2, [0x204]    |
| 0x08 | `03030102`  | ADD  R3, R1, R2     |
| 0x0C | `05030304`  | MUL  R3, R3, R4     |
| 0x10 | `06050302`  | DIV  R5, R3, R2     |
| 0x14 | `02050308`  | STORE R5, [0x208]   |
| 0x18 | `07000010`  | BRANCH 0x10         |
| 0x1C | `00000000`  | NOP                 |

Data memory init: `memory[128]=90`, `memory[129]=20`, `memory[130]=0`
(addresses 0x200 / 0x204 / 0x208).

## Schematic generation (Vivado-style)

Requires `yosys` and `netlistsvg`.

```sh
# Hierarchical RTL schematic
yosys -s rtl_schematic.ys
netlistsvg cpu_rtl.json -o cpu_rtl.svg

# Flattened (operator-level) schematic
yosys -s synth_schematic.ys
netlistsvg cpu_synth_rtl.json -o cpu_synth_schematic.svg

# Optional: white background
sed -i 's|<svg |<svg style="background:#ffffff" |' cpu_rtl.svg cpu_synth_schematic.svg
```

Note: `cpu.v` exposes `pc`, `alu_result`, and `mem_data` as top-level outputs
so the design is observable and OpenLane has pins to place/route.

## Testbench

UVM-style class-based SystemVerilog TB under `tb/`:

| File                     | Role                                      |
| ------------------------ | ----------------------------------------- |
| `cpu_interface.sv`       | Interface (bus signals)                   |
| `cpu_transaction.sv`     | Transaction class                         |
| `cpu_generator.sv`       | Generates reset stimulus                  |
| `cpu_driver.sv`          | Drives signals onto the interface         |
| `cpu_monitor.sv`         | Samples signals after each clock edge     |
| `cpu_scoreboard.sv`      | Golden model + comparison (PASS/FAIL)     |
| `cpu_assertions.sv`      | SVA assertions (pc, reset, control, RAM)  |
| `cpu_environment.sv`     | Connects generator/driver/monitor/scoreboard |
| `cpu_tb.sv`              | Top testbench                             |
| `Makefile`               | Build + run via Verilator                 |

Build and run (uses Verilator 5.050):

```sh
cd tb
make all        # build + run
make build      # compile only
make run      # run the built binary (/tmp/opencode/small_soc_tb/Vcpu_tb)
make clean
```

Running the testbench also writes `tb/cpu_tb.vcd`, which can be viewed in
GTKWave, WaveDrom, etc.:

```sh
cd tb
gtkwave cpu_tb.vcd
```

Note: if you launch from a terminal inside the VS Code snap, its
snap-set `GTK_*` environment variables crash system GTKWave
(`symbol lookup error: .../snap/core20/.../libpthread.so.0`). Unset them first:

```sh
unset GTK_PATH GTK_EXE_PREFIX GTK_IM_MODULE_FILE GIO_MODULE_DIR GSETTINGS_SCHEMA_DIR XDG_DATA_DIRS
gtkwave cpu_tb.vcd
```

The build directory is redirected to `/tmp/opencode/small_soc_tb` because the
project path contains a space, which GNU Make cannot handle (`obj_dir` under a
spaced path fails). Expected output ends with:

```
[SCB] Result : PASS=177  FAIL=0  SKIP=44
[SCB] TEST PASSED
```
