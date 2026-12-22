`timescale 1ns/1ps

module tb_router_traffic;

    reg clk = 0;
    reg rst_n = 0;

    reg [159:0] in_data = 0;
    reg [4:0] in_valid = 0;
    wire [4:0] in_ready;

    wire [159:0] out_data;
    wire [4:0] out_valid;
    reg [4:0] out_ready = 0;

    integer rate = 50;
    integer cycles = 10000;
    integer seed = 12345;

    integer sent = 0;
    integer received = 0;
    integer measured_received = 0;

    integer cycle_count = 0;
    integer next_id = 1;
    integer total_latency = 0;
    integer max_latency = 0;

    integer i, j, k, id;
    integer latency;
    integer random_value;
    integer init_seed;

    reg [4:0] accepted = 0;
    reg measuring = 0;

    reg [31:0] expected [0:50005];
    integer sent_time [0:50005];
    reg pending [0:50005];

    reg [31:0] flit;

    string vcd_name;

    noc_router_v4 dut (
        .clk(clk),
        .rst_n(rst_n),
        .in_data(in_data),
        .in_valid(in_valid),
        .in_ready(in_ready),
        .out_data(out_data),
        .out_valid(out_valid),
        .out_ready(out_ready)
    );

    always #10 clk = ~clk;

    // Expected XY routing at coordinate (1,1)
    function automatic integer expected_port;
        input [31:0] data;
        begin
            if (data[31:30] > 1)
                expected_port = 2;
            else if (data[31:30] < 1)
                expected_port = 3;
            else if (data[29:28] > 1)
                expected_port = 1;
            else if (data[29:28] < 1)
                expected_port = 0;
            else
                expected_port = 4;
        end
    endfunction

    // Transaction scoreboard
    always @(posedge clk) begin
        if (rst_n) begin

            cycle_count = cycle_count + 1;
            accepted = in_valid & in_ready;

            for (j = 0; j < 5; j = j + 1) begin

                if (accepted[j]) begin
                    flit = in_data[j*32 +: 32];
                    id = flit[27:0];

                    expected[id] = flit;
                    sent_time[id] = cycle_count;
                    pending[id] = 1;
                    sent = sent + 1;
                end

            end

            for (j = 0; j < 5; j = j + 1) begin

                if (out_valid[j] && out_ready[j]) begin

                    flit = out_data[j*32 +: 32];
                    id = flit[27:0];

                    if (^flit === 1'bx)
                        $fatal(1, "Unknown output data");

                    if (id < 1 || id > 50005)
                        $fatal(1, "Invalid flit ID");

                    if (pending[id] !== 1'b1)
                        $fatal(1, "Duplicate or unexpected flit");

                    if (expected[id] !== flit)
                        $fatal(1, "Data mismatch");

                    if (expected_port(flit) != j)
                        $fatal(1, "Routing error");

                    latency = cycle_count - sent_time[id];

                    total_latency = total_latency + latency;

                    if (latency > max_latency)
                        max_latency = latency;

                    pending[id] = 0;
                    received = received + 1;

                    if (measuring)
                        measured_received =
                            measured_received + 1;

                end

            end

        end
    end

    initial begin

        if (!$value$plusargs("RATE=%d", rate))
            rate = 50;

        if (!$value$plusargs("SEED=%d", seed))
            seed = 12345;

        if (rate < 0 || rate > 100)
            $fatal(1, "Invalid injection rate");

        init_seed = $urandom(seed);

        for (k = 0; k <= 50005; k = k + 1)
            pending[k] = 0;

        if ($value$plusargs("VCD=%s", vcd_name)) begin
            $dumpfile(vcd_name);
            $dumpvars(0, dut);
        end

        repeat (5) @(negedge clk);

        rst_n = 1;
        out_ready = 5'b11111;
        measuring = 1;

        // Traffic injection
        for (i = 0; i < cycles; i = i + 1) begin

            for (k = 0; k < 5; k = k + 1) begin

                // Preserve blocked transactions
                if (!in_valid[k] || accepted[k]) begin

                    random_value = $urandom_range(99, 0);

                    if (random_value < rate) begin

                        in_valid[k] = 1;

                        in_data[k*32 + 30 +: 2]
                            = $urandom_range(3, 0);

                        in_data[k*32 + 28 +: 2]
                            = $urandom_range(3, 0);

                        in_data[k*32 +: 28] = next_id;

                        next_id = next_id + 1;

                    end
                    else begin
                        in_valid[k] = 0;
                    end

                end

            end

            @(negedge clk);

        end

        measuring = 0;

        // Complete outstanding input transactions
        while (in_valid != 0) begin
            in_valid = in_valid & ~accepted;
            @(negedge clk);
        end

        // Drain remaining buffered flits
        repeat (100) @(negedge clk);

        $display("================================");
        $display("NOC TRAFFIC TEST RESULTS");
        $display("================================");

        $display("Injection rate     : %0d%%", rate);
        $display("Simulation cycles  : %0d", cycles);
        $display("Flits sent         : %0d", sent);
        $display("Flits received     : %0d", received);

        $display("Throughput         : %0.4f flits/cycle",
                 measured_received * 1.0 / cycles);

        if (received > 0) begin

            $display("Average latency    : %0.4f cycles",
                     total_latency * 1.0 / received);

            $display("Maximum latency    : %0d cycles",
                     max_latency);

        end

        if (sent !== received)
            $fatal(1, "Flit count mismatch");

        if (out_valid !== 0)
            $fatal(1, "Router did not drain");

        $display("ALL TRAFFIC TESTS PASSED");
        $display("================================");

        $finish;

    end

    initial begin
        #1000000;
        $fatal(1, "Simulation timeout");
    end

endmodule
