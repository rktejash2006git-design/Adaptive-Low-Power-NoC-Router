
`timescale 1ns/1ps

module tb_fifo_bypass;

    reg clk = 0;
    reg rst_n = 0;

    reg in_valid = 0;
    reg [31:0] in_data = 0;
    reg out_ready = 0;

    wire in_ready;
    wire out_valid;
    wire [31:0] out_data;

    wire full, empty;
    wire [3:0] occupancy;

    integer i;

    noc_fifo_bypass dut (
        .clk(clk),
        .rst_n(rst_n),
        .in_valid(in_valid),
        .in_data(in_data),
        .in_ready(in_ready),
        .out_valid(out_valid),
        .out_data(out_data),
        .out_ready(out_ready),
        .full(full),
        .empty(empty),
        .occupancy(occupancy)
    );

    always #10 clk = ~clk;

    initial begin

        $dumpfile("waveforms/fifo_bypass.vcd");
        $dumpvars(0, tb_fifo_bypass);

        repeat (3) @(negedge clk);
        rst_n = 1;

        // TEST 1: Direct bypass
        @(negedge clk);

        in_valid = 1;
        in_data = 32'd100;
        out_ready = 1;

        #1;

        if (!out_valid ||
            out_data !== 32'd100 ||
            !dut.bypass_fire)
            $fatal(1, "Direct bypass failed");

        @(posedge clk);
        #1;

        if (occupancy != 0)
            $fatal(1, "Unexpected FIFO write");

        $display("PASS: Direct bypass");
        $display("PASS: No storage access on bypass");

        // TEST 2: Backpressure fallback
        @(negedge clk);

        in_valid = 1;
        in_data = 32'd200;
        out_ready = 0;

        @(posedge clk);
        #1;

        if (occupancy != 1)
            $fatal(1, "Fallback storage failed");

        @(negedge clk);
        in_valid = 0;

        repeat (5) begin

            @(negedge clk);

            if (!out_valid ||
                out_data !== 32'd200)
                $fatal(1, "Stability failed");

        end

        $display("PASS: Backpressure fallback");
        $display("PASS: Output data stability");

        // TEST 3: Read buffered flit
        out_ready = 1;

        @(posedge clk);
        #1;

        if (occupancy != 0)
            $fatal(1, "Drain failed");

        $display("PASS: Buffered data drained");

        // TEST 4: Fill FIFO
        @(negedge clk);
        out_ready = 0;

        for (i = 0; i < 8; i = i + 1) begin

            in_valid = 1;
            in_data = 300 + i;

            @(negedge clk);

        end

        in_valid = 0;

        if (!full || occupancy != 8)
            $fatal(1, "Full test failed");

        $display("PASS: FIFO full");

        // TEST 5: Overflow protection
        in_valid = 1;
        in_data = 999;

        @(negedge clk);
        in_valid = 0;

        if (occupancy != 8)
            $fatal(1, "Overflow protection failed");

        $display("PASS: Overflow protection");

        // TEST 6: FIFO ordering
        out_ready = 1;

        for (i = 0; i < 8; i = i + 1) begin

            @(posedge clk);

            if (!out_valid ||
                out_data !== (300+i))
                $fatal(1, "FIFO ordering failed");

            @(negedge clk);

        end

        out_ready = 0;

        if (!empty || occupancy != 0)
            $fatal(1, "Empty test failed");

        $display("PASS: FIFO ordering");
        $display("PASS: FIFO empty");

        $display("============================");
        $display("ALL BYPASS FIFO TESTS PASSED");
        $display("============================");

        $finish;

    end

endmodule
