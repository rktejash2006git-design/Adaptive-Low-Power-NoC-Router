
module adaptive_controller (
    input wire clk,
    input wire rst_n,

    input wire bypass_attempt,
    input wire transfer_ready,

    output wire bypass_enable,

    output reg miss_seen,
    output reg [2:0] cooldown
);

    assign bypass_enable = (cooldown == 0);

    always @(posedge clk or negedge rst_n) begin

        if (!rst_n) begin

            miss_seen <= 1'b0;
            cooldown <= 3'd0;

        end else begin

            if (cooldown != 0) begin

                cooldown <= cooldown - 3'd1;

            end else if (bypass_attempt) begin

                if (transfer_ready) begin

                    // Successful bypass
                    miss_seen <= 1'b0;

                end else if (miss_seen) begin

                    // Second consecutive failed attempt
                    miss_seen <= 1'b0;
                    cooldown <= 3'd4;

                end else begin

                    // First failed attempt
                    miss_seen <= 1'b1;

                end

            end

        end

    end

endmodule
