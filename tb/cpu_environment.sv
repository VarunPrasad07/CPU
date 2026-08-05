class cpu_environment;

    virtual cpu_interface vif;

    cpu_generator  gen;
    cpu_driver     drv;
    cpu_monitor    mon;
    cpu_scoreboard scb;

    mailbox #(cpu_transaction) gen2drv;
    mailbox #(cpu_transaction) mon2scb;

    function new(virtual cpu_interface vif);
        this.vif = vif;

        gen2drv = new();
        mon2scb = new();

        gen = new();
        gen.gen2drv = gen2drv;

        drv = new();
        drv.vif     = vif;
        drv.gen2drv = gen2drv;

        mon = new();
        mon.vif     = vif;
        mon.mon2scb = mon2scb;

        scb = new();
        scb.mon2scb = mon2scb;
    endfunction

    task run();
        fork
            gen.run();
            drv.run();
            mon.run();
            scb.run();
        join_none
    endtask

    function void report();
        scb.report();
    endfunction

endclass
