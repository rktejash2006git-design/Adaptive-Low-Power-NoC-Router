
`timescale 1ns/1ps

module tb_fifo_random;

    reg clk = 0;
    reg rst_n = 0;

    reg in_valid = 0;
    reg [31:0] in_data = 0;
    wire in_ready;

    wire out_valid;
    wire [31:0] out_data;
    reg out_ready = 0;

    wire full, empty;
    wire [3:0] occupancy;

    reg [31:0] expected [0:2047];

    integer wr = 0;
    integer rd = 0;
    integer errors = 0;
    integer simultaneous = 0;
    integer blocked_writes = 0;
    integer blocked_reads = 0;
    integer i;

    noc_fifo dut (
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

    // Reference model and scoreboard
    always @(posedge clk) begin
        if (rst_n) begin

            if (occupancy !== (wr-rd))
                $fatal(1, "Occupancy mismatch");

            if (full !== ((wr-rd) == 8))
                $fatal(1, "Full flag mismatch");

            if (empty !== ((wr-rd) == 0))
                $fatal(1, "Empty flag mismatch");

            if (in_valid && !in_ready)
                blocked_writes = blocked_writes + 1;

            if (out_ready && !out_valid)
                blocked_reads = blocked_reads + 1;

            if (in_valid && in_ready &&
                out_valid && out_ready)
                simultaneous = simultaneous + 1;

            if (out_valid && out_ready) begin
                if (rd >= wr)
                    $fatal(1, "Unexpected output");

                if (out_data !== expected[rd]) begin
                    errors = errors + 1;

                    $display(
                        "ERROR: Expected %h, got %h",
                        expected[rd], out_data
                    );
                end

                rd = rd + 1;
            end

            if (in_valid && in_ready) begin
                expected[wr] = in_data;
                wr = wr + 1;
            end
        end
    end

    initial begin

        $dumpfile("waveforms/fifo_random.vcd");
        $dumpvars(0, tb_fifo_random);

        repeat (3) @(negedge clk);
        rst_n = 1;

        // Random traffic for 1000 cycles
        for (i = 0; i < 1000; i = i + 1) begin
            @(negedge clk);

            in_valid = $urandom_range(0, 1);
            out_ready = $urandom_range(0, 1);
            in_data = $urandom;

        end

        // Drain remaining FIFO contents
        @(negedge clk);
        in_valid = 0;
        out_ready = 1;

        repeat (10) @(negedge clk);

        $display("==============================");
        $display("RANDOM FIFO TEST RESULTS");
        $display("==============================");
        $display("Accepted writes   : %0d", wr);
        $display("Completed reads   : %0d", rd);
        $display("Simultaneous R/W  : %0d", simultaneous);
        $display("Blocked writes    : %0d", blocked_writes);
        $display("Blocked reads     : %0d", blocked_reads);
        $display("Data errors       : %0d", errors);
        $display("Final occupancy   : %0d", occupancy);

        if (errors == 0 && wr == rd &&
            occupancy == 0 && empty &&
            simultaneous > 0 &&
            blocked_writes > 0 &&
            blocked_reads > 0)
            $display("ALL RANDOM TESTS PASSED");
        else
            $fatal(1, "VERIFICATION FAILED");

        $finish;

    end

endmodule
