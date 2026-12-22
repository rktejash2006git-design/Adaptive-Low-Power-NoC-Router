
`timescale 1ns/1ps

module tb_noc_crossbar;

    reg [159:0] in_data;
    reg [24:0] grant_matrix;

    wire [159:0] out_data;

    integer i, j, k;
    integer passed = 0;

    noc_crossbar dut (
        .in_data(in_data),
        .grant_matrix(grant_matrix),
        .out_data(out_data)
    );

    initial begin

        $dumpfile("waveforms/crossbar.vcd");
        $dumpvars(0, tb_noc_crossbar);

        // Unique data for each input port
        in_data[31:0]    = 32'hAAAAAAAA;
        in_data[63:32]   = 32'hBBBBBBBB;
        in_data[95:64]   = 32'hCCCCCCCC;
        in_data[127:96]  = 32'hDDDDDDDD;
        in_data[159:128] = 32'hEEEEEEEE;

        // Test 1: Idle condition
        grant_matrix = 0;

        #10;

        if (out_data !== 160'd0)
            $fatal(1, "Idle test failed");

        $display("PASS: Idle condition");

        // Test 2: All 25 input-output paths
        for (i = 0; i < 5; i = i + 1) begin

            for (j = 0; j < 5; j = j + 1) begin

                grant_matrix = 0;
                grant_matrix[i*5+j] = 1;

                #10;

                if (out_data[i*32 +: 32] !==
                    in_data[j*32 +: 32])

                    $fatal(1,
                        "FAIL: Input %0d to Output %0d",
                        j, i);

                // Check inactive outputs
                for (k = 0; k < 5; k = k + 1) begin

                    if (k != i &&
                        out_data[k*32 +: 32] !== 32'd0)

                        $fatal(1,
                            "Inactive output not zero");

                end

                passed = passed + 1;

                $display(
                    "PASS: Input %0d -> Output %0d",
                    j, i
                );

            end

        end

        // Test 3: Five simultaneous transfers
        grant_matrix = 0;

        for (i = 0; i < 5; i = i + 1)
            grant_matrix[i*5+i] = 1;

        #10;

        if (out_data !== in_data)
            $fatal(1, "Parallel transfer failed");

        $display("PASS: Five parallel transfers");

        // Test 4: Reverse permutation
        grant_matrix = 0;

        for (i = 0; i < 5; i = i + 1)
            grant_matrix[i*5+(4-i)] = 1;

        #10;

        for (i = 0; i < 5; i = i + 1) begin

            if (out_data[i*32 +: 32] !==
                in_data[(4-i)*32 +: 32])

                $fatal(1, "Permutation test failed");

        end

        $display("PASS: Reverse permutation");

        $display("============================");
        $display("CROSSBAR TEST RESULTS");
        $display("Individual paths: %0d / 25", passed);
        $display("ALL CROSSBAR TESTS PASSED");
        $display("============================");

        $finish;

    end

endmodule
