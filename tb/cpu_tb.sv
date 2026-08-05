`timescale 1ns/1ps

module cpu_tb;

    logic clk;

    cpu_interface vif(.clk(clk));

    cpu dut(
        .clk(vif.clk),
        .rst_n(vif.rst_n)
    );

    cpu_assertions u_assertions(vif);

    cpu_environment env;

    int num_cycles = 40;

    assign vif.pc         = dut.pc;
    assign vif.instruction = dut.instruction;

    assign vif.opcode     = dut.opcode;
    assign vif.rd         = dut.rd;
    assign vif.rs1        = dut.rs1;
    assign vif.rs2        = dut.rs2;

    assign vif.alu_op     = dut.alu_op;

    assign vif.reg_write  = dut.reg_write;
    assign vif.mem_read   = dut.mem_read;
    assign vif.mem_write  = dut.mem_write;
    assign vif.branch     = dut.branch;

    assign vif.read_data1 = dut.read_data1;
    assign vif.read_data2 = dut.read_data2;

    assign vif.alu_result = dut.alu_result;

    assign vif.mem_data   = dut.mem_data;

    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    initial begin
        $dumpfile("cpu_tb.vcd");
        $dumpvars(0, cpu_tb);
    end

    initial begin
        #2;
        env = new(vif);
        env.run();

        repeat (num_cycles) @(posedge clk);
        #1;

        env.report();
        $display("[TB] simulation finished at %0t", $time);
        $finish;
    end

endmodule
