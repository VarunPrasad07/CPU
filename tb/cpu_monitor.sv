class cpu_monitor;

    virtual cpu_interface vif;

    mailbox #(cpu_transaction) mon2scb;

    task run();
        cpu_transaction t;

        forever begin
            @(posedge vif.clk);
            #1;

            t = new();

            t.rst_n      = vif.rst_n;
            t.pc         = vif.pc;
            t.instruction = vif.instruction;

            t.opcode     = vif.opcode;
            t.rd         = vif.rd;
            t.rs1        = vif.rs1;
            t.rs2        = vif.rs2;

            t.alu_op     = vif.alu_op;

            t.reg_write  = vif.reg_write;
            t.mem_read   = vif.mem_read;
            t.mem_write  = vif.mem_write;
            t.branch     = vif.branch;

            t.read_data1 = vif.read_data1;
            t.read_data2 = vif.read_data2;

            t.alu_result = vif.alu_result;

            t.mem_data   = vif.mem_data;

            mon2scb.put(t);
        end
    endtask

endclass
