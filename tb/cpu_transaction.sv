class cpu_transaction;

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

    function string psprint();
        psprint = $sformatf(
            "rst_n=%b pc=%h instr=%h opcode=%h rd=%h rs1=%h rs2=%h alu_op=%b rw=%b mr=%b mw=%b br=%b d1=%h d2=%h alu=%h mem=%h",
            rst_n, pc, instruction, opcode, rd, rs1, rs2,
            alu_op, reg_write, mem_read, mem_write, branch,
            read_data1, read_data2, alu_result, mem_data);
    endfunction

endclass
