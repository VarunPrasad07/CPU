class cpu_scoreboard;

    mailbox #(cpu_transaction) mon2scb;

    int pass_cnt = 0;
    int fail_cnt = 0;
    int skip_cnt = 0;

    logic [31:0] rom [0:255];
    logic [31:0] rf  [0:255];
    logic [31:0] mem [0:255];
    bit          written [0:255];

    logic [31:0] last_pc = 0;
    cpu_transaction prev_t = null;

    function new();
        rom[0] = 32'h01010200;
        rom[1] = 32'h01020204;
        rom[2] = 32'h03030102;
        rom[3] = 32'h05030304;
        rom[4] = 32'h06050302;
        rom[5] = 32'h02050308;
        rom[6] = 32'h07000010;
        rom[7] = 32'h00000000;

        mem[128] = 32'd90;
        mem[129] = 32'd20;
        mem[130] = 32'd0;
    endfunction

    task run();
        cpu_transaction t;

        forever begin
            mon2scb.get(t);

            if (t.rst_n == 1'b0) begin
                apply_prev_writes();
                cmp(32'h0, t.pc, "pc(reset)");
                last_pc = 32'h0;
                check_comb(t);
            end else begin
                apply_prev_writes();
                cmp(last_pc + 32'h4, t.pc, "pc");
                last_pc = t.pc;
                check_comb(t);
            end

            prev_t = t;
        end
    endtask

    task apply_prev_writes();
        if (prev_t != null) begin
            if (prev_t.reg_write) begin
                rf[prev_t.rd] = prev_t.alu_result;
                written[prev_t.rd] = 1'b1;
            end
            if (prev_t.mem_write)
                mem[prev_t.alu_result[31:2]] = prev_t.read_data2;
        end
    endtask

    task check_comb(cpu_transaction t);
        logic [31:0] exp_instr;
        logic [31:0] exp_data1, exp_data2;
        logic [31:0] exp_alu;
        logic [31:0] exp_mem_data;
        logic [3:0]  exp_alu_op;
        logic exp_reg_write, exp_mem_read, exp_mem_write, exp_branch;
        logic [7:0] e_opcode, e_rd, e_rs1, e_rs2;
        integer idx;

        idx = t.pc[31:2];

        if (idx >= 0 && idx <= 7) begin
            exp_instr = rom[idx];

            cmp(exp_instr, t.instruction, "instruction");

            e_opcode = exp_instr[31:24];
            e_rd     = exp_instr[23:16];
            e_rs1    = exp_instr[15:8];
            e_rs2    = exp_instr[7:0];

            cmp(e_opcode, t.opcode, "opcode");
            cmp(e_rd,     t.rd,     "rd");
            cmp(e_rs1,    t.rs1,    "rs1");
            cmp(e_rs2,    t.rs2,    "rs2");

            decode_control(e_opcode, exp_reg_write, exp_mem_read,
                           exp_mem_write, exp_branch, exp_alu_op);

            cmp(exp_alu_op,      t.alu_op,    "alu_op");
            cmp(exp_reg_write,   t.reg_write, "reg_write");
            cmp(exp_mem_read,    t.mem_read,  "mem_read");
            cmp(exp_mem_write,   t.mem_write, "mem_write");
            cmp(exp_branch,      t.branch,    "branch");

            if (written[e_rs1])
                cmp(rf[e_rs1], t.read_data1, "read_data1");
            else
                skip_cnt++;

            if (written[e_rs2])
                cmp(rf[e_rs2], t.read_data2, "read_data2");
            else
                skip_cnt++;

            exp_data1 = rf[e_rs1];
            exp_data2 = rf[e_rs2];

            exp_alu = alu_calc(exp_data1, exp_data2, exp_alu_op);
            cmp(exp_alu, t.alu_result, "alu_result");

            exp_mem_data = exp_mem_read ? mem[exp_alu[31:2]] : 32'h0;
            cmp(exp_mem_data, t.mem_data, "mem_data");
        end else begin
            skip_cnt++;
        end
    endtask

    function automatic void decode_control(input logic [7:0] op,
                                           output logic rw,
                                           output logic mr,
                                           output logic mw,
                                           output logic br,
                                           output logic [3:0] ao);
        rw = 1'b0;
        mr = 1'b0;
        mw = 1'b0;
        br = 1'b0;
        ao = 4'b0000;

        case (op)
            8'h01: begin mr = 1'b1; rw = 1'b1; end
            8'h02: begin mw = 1'b1; end
            8'h03: begin ao = 4'b0001; rw = 1'b1; end
            8'h04: begin ao = 4'b0010; rw = 1'b1; end
            8'h05: begin ao = 4'b0011; rw = 1'b1; end
            8'h06: begin ao = 4'b0100; rw = 1'b1; end
            8'h07: begin br = 1'b1; end
            default: begin end
        endcase
    endfunction

    function automatic logic [31:0] alu_calc(input logic [31:0] a,
                                             input logic [31:0] b,
                                             input logic [3:0] op);
        case (op)
            4'b0001: alu_calc = a + b;
            4'b0010: alu_calc = a - b;
            4'b0011: alu_calc = a * b;
            4'b0100: alu_calc = a / b;
            default: alu_calc = 32'h0;
        endcase
    endfunction

    task automatic cmp(input logic [63:0] exp,
                       input logic [63:0] act,
                       input string name);
        if (exp === act) begin
            pass_cnt++;
        end else if ($isunknown(exp) || $isunknown(act)) begin
            skip_cnt++;
        end else begin
            fail_cnt++;
            $display("[SCB][FAIL] %s : exp=%h act=%h (pc=%h)", name, exp, act, last_pc);
        end
    endtask

    function void report();
        $display("=========================================");
        $display("[SCB] Result : PASS=%0d  FAIL=%0d  SKIP=%0d", pass_cnt, fail_cnt, skip_cnt);
        if (fail_cnt == 0)
            $display("[SCB] TEST PASSED");
        else
            $display("[SCB] TEST FAILED");
        $display("=========================================");
    endfunction

endclass
