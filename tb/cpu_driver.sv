class cpu_driver;

    virtual cpu_interface vif;

    mailbox #(cpu_transaction) gen2drv;

    task run();
        cpu_transaction t;

        gen2drv.get(t);
        vif.rst_n = t.rst_n;
        $display("[DRV] @%0t drive rst_n=%b", $time, t.rst_n);

        forever begin
            gen2drv.get(t);
            @(negedge vif.clk);
            vif.rst_n = t.rst_n;
            $display("[DRV] @%0t drive rst_n=%b", $time, t.rst_n);
        end
    endtask

endclass
