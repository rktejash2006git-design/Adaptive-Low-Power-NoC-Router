
`timescale 1ns/1ps

module tb_noc_fifo;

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

    // 50 MHz clock
    always #10 clk = ~clk;

    initial begin

        $dumpfile("waveforms/fifo.vcd");
        $dumpvars(0, tb_noc_fifo);

        repeat (2) @(negedge clk);
        rst_n = 1;

        $display("Starting FIFO test");

        // Write eight data values
        for (i = 0; i < 8; i = i + 1) begin
            @(negedge clk);
            in_valid = 1;
            in_data = 100 + i;
        end

        @(negedge clk);
        in_valid = 0;

        if (!full || occupancy != 8)
            $fatal(1, "FULL test failed");

        $display("PASS: FIFO FULL");

        // Attempt write when FIFO is full
        in_valid = 1;
        in_data = 999;

        @(negedge clk);
        in_valid = 0;

        if (occupancy != 8)
            $fatal(1, "Overflow test failed");

        $display("PASS: Overflow protection");

        // Read and verify all data
        for (i = 0; i < 8; i = i + 1) begin

            out_ready = 1;

            @(posedge clk);

            if (!out_valid || out_data !== (100+i))
                $fatal(1, "Data mismatch");

            $display("PASS: Read data = %0d", out_data);

            @(negedge clk);

        end

        out_ready = 0;

        if (!empty || occupancy != 0)
            $fatal(1, "EMPTY test failed");

        $display("PASS: FIFO EMPTY");

        // Attempt read from empty FIFO
        out_ready = 1;

        @(negedge clk);
        out_ready = 0;

        if (occupancy != 0 || out_valid)
            $fatal(1, "Underflow test failed");

        $display("PASS: Underflow protection");

        $display("ALL FIFO TESTS PASSED");

        $finish;

    end

endmodule
