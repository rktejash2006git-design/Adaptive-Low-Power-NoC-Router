
`timescale 1ns/1ps

module tb_xy_router;

    reg [1:0] dest_x;
    reg [1:0] dest_y;

    wire [2:0] out_port;

    integer x, y;
    integer passed = 0;

    reg [2:0] expected;

    // Router located at (1,1)
    xy_router #(
        .CURRENT_X(2'd1),
        .CURRENT_Y(2'd1)
    ) dut (
        .dest_x(dest_x),
        .dest_y(dest_y),
        .out_port(out_port)
    );

    initial begin

        $dumpfile("waveforms/xy_router.vcd");
        $dumpvars(0, tb_xy_router);

        // Test all 16 destination coordinates
        for (x = 0; x < 4; x = x + 1) begin
            for (y = 0; y < 4; y = y + 1) begin

                dest_x = x;
                dest_y = y;

                if (x > 1)
                    expected = 3'd2;
                else if (x < 1)
                    expected = 3'd3;
                else if (y > 1)
                    expected = 3'd1;
                else if (y < 1)
                    expected = 3'd0;
                else
                    expected = 3'd4;

                #10;

                if (out_port !== expected)
                    $fatal(1,
                        "FAIL: Destination (%0d,%0d)",
                        x, y);

                passed = passed + 1;

                $display(
                    "PASS: Destination (%0d,%0d), Port=%0d",
                    x, y, out_port
                );

            end
        end

        $display("==========================");
        $display("XY ROUTING TEST RESULTS");
        $display("Passed: %0d / 16", passed);
        $display("==========================");

        $finish;

    end

endmodule
