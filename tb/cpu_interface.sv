interface cpu_interface(input logic clk);

    logic rst_n;

    logic [31:0] pc;
    logic [31:0] instruction;

    logic [7:0] opcode;
    logic [7:0] rd;
    logic [7:0] rs1;
    logic [7:0] rs2;

    logic [3:0] alu_op;

    logic reg_write;
    logic mem_read;
    logic mem_write;
    logic branch;

    logic [31:0] read_data1;
    logic [31:0] read_data2;

    logic [31:0] alu_result;

    logic [31:0] mem_data;

endinterface
