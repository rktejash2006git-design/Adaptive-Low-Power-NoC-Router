
module rr_arbiter (
    input wire clk,
    input wire rst_n,

    input wire [4:0] req,
    input wire accept,

    output reg [4:0] grant
);

    reg [2:0] pointer;

    integer i;
    integer idx;
    reg found;
    reg [2:0] selected;

    // Combinational arbitration
    always @(*) begin

        grant = 5'b00000;
        found = 1'b0;
        selected = pointer;

        for (i = 0; i < 5; i = i + 1) begin

            idx = pointer + i;

            if (idx >= 5)
                idx = idx - 5;

            if (!found && req[idx]) begin
                grant[idx] = 1'b1;
                selected = idx;
                found = 1'b1;
            end

        end
    end

    // Update priority after accepted transfer
    always @(posedge clk or negedge rst_n) begin

        if (!rst_n)
            pointer <= 3'd0;

        else if (accept && found) begin

            if (selected == 3'd4)
                pointer <= 3'd0;
            else
                pointer <= selected + 3'd1;

        end

    end

endmodule
