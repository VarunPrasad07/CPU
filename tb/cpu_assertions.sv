module cpu_assertions(cpu_interface vif);

    property pc_increment;
        @(posedge vif.clk) disable iff (!vif.rst_n)
            $past(vif.rst_n) |-> ($past(vif.pc) + 4 == vif.pc);
    endproperty

    property pc_reset_value;
        @(posedge vif.clk) disable iff (!vif.rst_n)
            $rose(vif.rst_n) |-> (vif.pc == 0);
    endproperty

    property no_ram_conflict;
        @(posedge vif.clk) disable iff (!vif.rst_n)
            !(vif.mem_read && vif.mem_write);
    endproperty

    property add_control_check;
        @(posedge vif.clk) disable iff (!vif.rst_n)
            (vif.opcode == 8'h03) |-> (vif.alu_op == 4'b0001 && vif.reg_write);
    endproperty

    pc_inc_assert:
        assert property (pc_increment) else
            $error("[ASRT] pc did not increment by 4 (pc=%h)", vif.pc);

    pc_rst_assert:
        assert property (pc_reset_value) else
            $error("[ASRT] pc not 0 after reset release");

    ram_conflict_assert:
        assert property (no_ram_conflict) else
            $error("[ASRT] data memory read and write asserted together");

    add_control_assert:
        assert property (add_control_check) else
            $error("[ASRT] wrong control signals for ADD opcode");

    always_comb begin
        if (vif.rst_n && (vif.pc[31:2] <= 7)) begin
            if ($isunknown(vif.pc)) $error("[ASRT] X on pc");
            if ($isunknown(vif.instruction)) $error("[ASRT] X on instruction");
        end
    end

endmodule
