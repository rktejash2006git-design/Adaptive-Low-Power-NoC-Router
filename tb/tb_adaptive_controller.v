
`timescale 1ns/1ps

module tb_adaptive_controller;

    reg clk = 0;
    reg rst_n = 0;

    reg bypass_attempt = 0;
    reg transfer_ready = 0;

    wire bypass_enable;
    wire miss_seen;
    wire [2:0] cooldown;

    integer i;

    adaptive_controller dut (
        .clk(clk),
        .rst_n(rst_n),
        .bypass_attempt(bypass_attempt),
        .transfer_ready(transfer_ready),
        .bypass_enable(bypass_enable),
        .miss_seen(miss_seen),
        .cooldown(cooldown)
    );

    always #10 clk = ~clk;

    task step;
        input attempt;
        input ready;
        begin

            @(negedge clk);

            bypass_attempt = attempt;
            transfer_ready = ready;

            @(posedge clk);
            #1;

        end
    endtask

    initial begin

        $dumpfile("waveforms/adaptive_controller.vcd");
        $dumpvars(0, tb_adaptive_controller);

        repeat (3) @(negedge clk);
        rst_n = 1;

        // TEST 1: Reset state
        if (!bypass_enable || cooldown != 0)
            $fatal(1, "Reset test failed");

        $display("PASS: Default bypass mode");

        // TEST 2: Successful bypass
        step(1,1);

        if (!bypass_enable || miss_seen)
            $fatal(1, "Successful bypass test failed");

        $display("PASS: Successful bypass");

        // TEST 3: First unsuccessful attempt
        step(1,0);

        if (!bypass_enable || !miss_seen)
            $fatal(1, "First miss test failed");

        $display("PASS: First miss detected");

        // TEST 4: Successful attempt clears miss history
        step(1,1);

        if (miss_seen)
            $fatal(1, "Miss recovery failed");

        $display("PASS: Miss history cleared");

        // TEST 5: Two consecutive misses
        step(1,0);
        step(1,0);

        if (bypass_enable || cooldown != 4)
            $fatal(1, "Congestion detection failed");

        $display("PASS: Congestion detected");
        $display("PASS: Bypass disabled");

        // TEST 6: Four-cycle cooldown
        for (i = 3; i >= 0; i = i - 1) begin

            step(0,0);

            if (cooldown !== i)
                $fatal(1, "Cooldown mismatch");

            if (bypass_enable !== (i == 0))
                $fatal(1, "Bypass enable mismatch");

        end

        $display("PASS: Four-cycle cooldown");
        $display("PASS: Automatic bypass recovery");

        // TEST 7: Successful bypass after recovery
        step(1,1);

        if (!bypass_enable || miss_seen)
            $fatal(1, "Recovery transfer failed");

        $display("PASS: Recovered bypass operation");

        $display("================================");
        $display("ALL ADAPTIVE CONTROLLER TESTS PASSED");
        $display("================================");

        $finish;

    end

endmodule
