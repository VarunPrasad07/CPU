module cpu(

    input  wire        clk,
    input  wire        rst_n,

    output wire [31:0] pc,
    output wire [31:0] alu_result,
    output wire [31:0] mem_data

);

//--------------------------------------------------
// Internal Wires
//--------------------------------------------------

wire [31:0] instruction;

wire [7:0] opcode;
wire [7:0] rd;
wire [7:0] rs1;
wire [7:0] rs2;

wire [3:0] alu_op;

wire reg_write;
wire mem_read;
wire mem_write;
wire branch;

wire [31:0] read_data1;
wire [31:0] read_data2;

//--------------------------------------------------
// Program Counter
//--------------------------------------------------

program_counter PC(

    .clk(clk),
    .rst_n(rst_n),

    .branch_taken(1'b0),
    .branch_target(32'd0),

    .pc(pc)

);

//--------------------------------------------------
// Instruction ROM
//--------------------------------------------------

instruction_rom ROM(

    .pc(pc),

    .instruction(instruction)

);

//--------------------------------------------------
// Decoder
//--------------------------------------------------

instruction_decoder DEC(

    .instruction(instruction),

    .opcode(opcode),
    .rd(rd),
    .rs1(rs1),
    .rs2(rs2)

);

//--------------------------------------------------
// Control Unit
//--------------------------------------------------

control_unit CU(

    .opcode(opcode),

    .alu_op(alu_op),

    .reg_write(reg_write),

    .mem_read(mem_read),

    .mem_write(mem_write),

    .branch(branch)

);

//--------------------------------------------------
// Register File
//--------------------------------------------------

register_file RF(

    .clk(clk),

    .reg_write(reg_write),

    .rs1(rs1),

    .rs2(rs2),

    .rd(rd),

    .write_data(alu_result),

    .read_data1(read_data1),

    .read_data2(read_data2)

);

//--------------------------------------------------
// ALU
//--------------------------------------------------

alu ALU(

    .A(read_data1),

    .B(read_data2),

    .alu_op(alu_op),

    .result(alu_result)

);

//--------------------------------------------------
// Data Memory
//--------------------------------------------------

data_memory RAM(

    .clk(clk),

    .mem_read(mem_read),

    .mem_write(mem_write),

    .address(alu_result),

    .write_data(read_data2),

    .read_data(mem_data)

);

endmodule