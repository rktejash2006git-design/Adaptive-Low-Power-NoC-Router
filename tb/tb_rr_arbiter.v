
`timescale 1ns/1ps

module tb_rr_arbiter;

    reg clk = 0;
    reg rst_n = 0;

    reg [4:0] req = 0;
    reg accept = 0;

    wire [4:0] grant;

    integer i;
    integer passed = 0;

    rr_arbiter dut (
        .clk(clk),
        .rst_n(rst_n),
        .req(req),
        .accept(accept),
        .grant(grant)
    );

    always #10 clk = ~clk;

    initial begin

        $dumpfile("waveforms/rr_arbiter.vcd");
        $dumpvars(0, tb_rr_arbiter);

        repeat (2) @(negedge clk);
        rst_n = 1;

        // Test 1: No requests
        req = 5'b00000;
        accept = 1;

        #1;

        if (grant !== 5'b00000)
            $fatal(1, "Idle test failed");

        $display("PASS: Idle condition");

        // Test 2: All ports requesting
        @(negedge clk);
        req = 5'b11111;

        for (i = 0; i < 10; i = i + 1) begin

            #1;

            if (grant !== (5'b00001 << (i % 5)))
                $fatal(1, "Round-robin test failed");

            $display("PASS: Grant = %b", grant);

            passed = passed + 1;

            @(negedge clk);

        end

        // Test 3: Backpressure
        accept = 0;

        repeat (5) begin

            #1;

            if (grant !== 5'b00001)
                $fatal(1, "Backpressure test failed");

            @(negedge clk);

        end

        $display("PASS: Backpressure");

        // Test 4: Single active request
        req = 5'b01000;
        accept = 1;

        #1;

        if (grant !== 5'b01000)
            $fatal(1, "Single request test failed");

        $display("PASS: Single request");

        @(negedge clk);

        // Test 5: Return to idle
        req = 5'b00000;

        #1;

        if (grant !== 5'b00000)
            $fatal(1, "Final idle test failed");

        $display("PASS: Return to idle");

        $display("============================");
        $display("Round-robin grants: %0d / 10",
                 passed);
        $display("ALL ARBITER TESTS PASSED");
        $display("============================");

        $finish;

    end

endmodule
