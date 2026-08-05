module program_counter (
    input  wire        clk,
    input  wire        rst_n,

    // Branch Control
    input  wire        branch_taken,
    input  wire [31:0] branch_target,

    output reg [31:0]  pc
);

always @(posedge clk or negedge rst_n) begin

    // Reset
    if (!rst_n)
        pc <= 32'h0000_0000;

    // Branch Taken
    else if (branch_taken)
        pc <= branch_target;

    // Normal Sequential Execution
    else
        pc <= pc + 32'd4;

end

endmodule