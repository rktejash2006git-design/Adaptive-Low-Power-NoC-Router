
`timescale 1ns/1ps

`ifndef DUT_MODULE
`define DUT_MODULE noc_router_v2
`endif

module tb_router_advanced;

    localparam PORTS = 5;
    localparam CYCLES = 2000;
    localparam MAX_FLITS = PORTS * CYCLES;
    localparam TIMEOUT = CYCLES + 50000;

    reg clk = 0;
    always #10 clk = ~clk;

    reg rst_n = 0;

    reg [159:0] in_data = 0;
    reg [4:0] in_valid = 0;
    wire [4:0] in_ready;

    wire [159:0] out_data;
    wire [4:0] out_valid;
    reg [4:0] out_ready = 0;

    `DUT_MODULE dut (
        .clk(clk),
        .rst_n(rst_n),
        .in_data(in_data),
        .in_valid(in_valid),
        .in_ready(in_ready),
        .out_data(out_data),
        .out_valid(out_valid),
        .out_ready(out_ready)
    );

    reg [31:0] trace_data [0:MAX_FLITS-1];

    integer arrival_time [0:MAX_FLITS-1];
    integer accepted_time [0:MAX_FLITS-1];

    integer offered [0:4];
    integer sent [0:4];
    integer received [0:4];

    integer mode;
    integer rate;
    integer stall;
    integer seed;

    integer p, q, t, idx, cycle;
    integer source_port;

    integer total_offered = 0;
    integer total_sent = 0;
    integer total_received = 0;
    integer injection_received = 0;

    integer latency;
    integer offered_latency;

    integer max_latency = 0;
    integer max_offered_latency = 0;

    integer latency_sum = 0;
    integer offered_latency_sum = 0;

    reg [31:0] rng;
    reg [31:0] ready_rng;
    reg [31:0] packet;

    reg [1:0] dx, dy;
    reg [2:0] src;
    reg [13:0] sequence_id;

    reg [4:0] stalled = 0;
    reg [159:0] stalled_data = 0;

    string vcd_file;

    // Deterministic pseudo-random generator
    function automatic [31:0] next_rng(
        input [31:0] value
    );
        reg [31:0] x;
        begin
            x = value;
            x = x ^ (x << 13);
            x = x ^ (x >> 17);
            x = x ^ (x << 5);
            next_rng = x;
        end
    endfunction

    // Expected XY routing from coordinate (1,1)
    function automatic integer expected_port(
        input [31:0] data
    );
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

    initial begin

        if (!$value$plusargs("MODE=%d", mode))
            mode = 0;

        if (!$value$plusargs("RATE=%d", rate))
            rate = 25;

        if (!$value$plusargs("STALL=%d", stall))
            stall = 20;

        if (!$value$plusargs("SEED=%d", seed))
            seed = 12345;

        if (mode < 0 || mode > 2 ||
            rate < 0 || rate > 100 ||
            stall < 0 || stall >= 100)
            $fatal(1, "Invalid simulation parameters");

        rng = seed;

        if (rng == 0)
            rng = 1;

        ready_rng = rng ^ 32'hA5A5F00D;

        if (ready_rng == 0)
            ready_rng = 1;

        for (p = 0; p < PORTS; p = p + 1) begin
            offered[p] = 0;
            sent[p] = 0;
            received[p] = 0;
        end

        // Generate a fixed offered traffic trace
        for (t = 0; t < CYCLES; t = t + 1) begin
            for (p = 0; p < PORTS; p = p + 1) begin

                rng = next_rng(rng);

                if ((rng % 100 < rate) &&
                    (mode != 2 || t % 64 < 32)) begin

                    rng = next_rng(rng);

                    dx = rng[1:0];
                    dy = rng[3:2];

                    // 70% of hotspot traffic targets (3,1)
                    rng = next_rng(rng);

                    if (mode == 1 && rng % 100 < 70) begin
                        dx = 3;
                        dy = 1;
                    end

                    rng = next_rng(rng);

                    src = p;
                    sequence_id = offered[p];

                    idx = p * CYCLES + offered[p];

                    trace_data[idx] = {
                        dx,
                        dy,
                        src,
                        sequence_id,
                        rng[10:0]
                    };

                    arrival_time[idx] = t;

                    offered[p] = offered[p] + 1;
                    total_offered = total_offered + 1;

                end
            end
        end

        if ($value$plusargs("VCD=%s", vcd_file)) begin
            $dumpfile(vcd_file);
            $dumpvars(0, dut);
        end

        repeat (5) @(posedge clk);

        @(negedge clk);
        rst_n = 1;

        cycle = 0;

        while ((cycle < CYCLES ||
                total_received < total_offered) &&
                cycle < TIMEOUT) begin

            @(negedge clk);

            // Maintain pending input data until accepted
            for (p = 0; p < PORTS; p = p + 1) begin

                idx = p * CYCLES + sent[p];

                if (sent[p] < offered[p] &&
                    arrival_time[idx] <= cycle) begin

                    in_valid[p] = 1;
                    in_data[p*32 +: 32] = trace_data[idx];

                end else begin

                    in_valid[p] = 0;
                    in_data[p*32 +: 32] = 0;

                end

                // Independent downstream backpressure
                ready_rng = next_rng(ready_rng);
                out_ready[p] = (ready_rng % 100 >= stall);

            end

            @(posedge clk);

            if ((^in_ready) === 1'bx ||
                (^out_valid) === 1'bx)
                $fatal(1, "Unknown handshake signal");

            // Record accepted flits before checking output.
            // This also permits same-cycle FIFO bypass.
            for (p = 0; p < PORTS; p = p + 1) begin

                if (in_valid[p] && in_ready[p]) begin

                    idx = p * CYCLES + sent[p];

                    accepted_time[idx] = cycle;

                    sent[p] = sent[p] + 1;
                    total_sent = total_sent + 1;

                end
            end

            // Output scoreboard
            for (q = 0; q < PORTS; q = q + 1) begin

                packet = out_data[q*32 +: 32];

                // Verify stability during backpressure
                if (stalled[q]) begin

                    if (out_valid[q] !== 1'b1 ||
                        packet !== stalled_data[q*32 +: 32])
                        $fatal(1,
                            "Output changed while stalled");

                end

                stalled[q] = out_valid[q] && !out_ready[q];
                stalled_data[q*32 +: 32] = packet;

                if (out_valid[q] && out_ready[q]) begin

                    if ((^packet) === 1'bx)
                        $fatal(1, "Unknown output data");

                    source_port = packet[27:25];

                    if (source_port >= PORTS)
                        $fatal(1, "Invalid source port");

                    if (received[source_port] >=
                        sent[source_port])
                        $fatal(1, "Unexpected output flit");

                    idx = source_port * CYCLES +
                          received[source_port];

                    if (packet !== trace_data[idx])
                        $fatal(1, "Data or ordering error");

                    if (expected_port(packet) != q)
                        $fatal(1, "Routing error");

                    latency = cycle - accepted_time[idx];

                    offered_latency =
                        cycle - arrival_time[idx];

                    latency_sum = latency_sum + latency;

                    offered_latency_sum =
                        offered_latency_sum + offered_latency;

                    if (latency > max_latency)
                        max_latency = latency;

                    if (offered_latency > max_offered_latency)
                        max_offered_latency = offered_latency;

                    received[source_port] =
                        received[source_port] + 1;

                    total_received = total_received + 1;

                    if (cycle < CYCLES)
                        injection_received =
                            injection_received + 1;

                end
            end

            cycle = cycle + 1;

        end

        if (total_sent != total_offered ||
            total_received != total_offered)
            $fatal(1, "Timeout or missing flits");

        $display("================================");
        $display("ADVANCED NOC TEST RESULTS");
        $display("================================");
        $display("Traffic mode       : %0d", mode);
        $display("Injection rate     : %0d%%", rate);
        $display("Backpressure       : %0d%%", stall);
        $display("Seed               : %0d", seed);
        $display("Injection cycles   : %0d", CYCLES);
        $display("Total cycles       : %0d", cycle);
        $display("Flits offered      : %0d", total_offered);
        $display("Flits sent         : %0d", total_sent);
        $display("Flits received     : %0d", total_received);

        $display("Injection throughput: %0.4f flits/cycle",
                 $itor(injection_received) / CYCLES);

        if (total_received > 0) begin

            $display("Average accepted latency: %0.4f cycles",
                $itor(latency_sum) / total_received);

            $display("Average offered latency : %0.4f cycles",
                $itor(offered_latency_sum) / total_received);

            $display("Maximum accepted latency: %0d cycles",
                max_latency);

            $display("Maximum offered latency : %0d cycles",
                max_offered_latency);

        end

        $display("ALL ADVANCED TESTS PASSED");
        $display("================================");

        $finish;

    end

endmodule
