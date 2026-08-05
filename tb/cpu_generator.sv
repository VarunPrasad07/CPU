class cpu_generator;

    int reset_cycles = 4;

    mailbox #(cpu_transaction) gen2drv;

    task run();
        cpu_transaction t;

        $display("[GEN] generating reset sequence (%0d cycles)", reset_cycles);

        repeat (reset_cycles) begin
            t = new();
            t.rst_n = 1'b0;
            gen2drv.put(t);
        end

        t = new();
        t.rst_n = 1'b1;
        gen2drv.put(t);

        $display("[GEN] reset sequence done, releasing reset");
    endtask

endclass
