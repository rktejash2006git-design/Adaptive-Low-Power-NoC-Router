
`timescale 1ns/1ps

module tb_noc_router;

    reg clk = 0;
    reg rst_n = 0;

    reg [159:0] in_data = 0;
    reg [4:0] in_valid = 0;
    wire [4:0] in_ready;

    wire [159:0] out_data;
    wire [4:0] out_valid;
    reg [4:0] out_ready = 0;

    integer sent = 0;
    integer received = 0;
    integer i;

    noc_router_v2 #(
        .CURRENT_X(2'd1),
        .CURRENT_Y(2'd1)
    ) dut (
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

    function [31:0] make_flit;
        input [1:0] x;
        input [1:0] y;
        input [27:0] payload;
        begin
            make_flit = {x, y, payload};
        end
    endfunction

    task send_flit;
        input integer port;
        input [31:0] data;

        begin
            @(negedge clk);

            in_data[port*32 +: 32] = data;
            in_valid[port] = 1;

            @(posedge clk);
            while (!in_ready[port])
                @(posedge clk);

            @(negedge clk);
            in_valid[port] = 0;

        end
    endtask

    task check_output;
        input integer port;
        input [31:0] expected;

        integer timeout;

        begin

            timeout = 0;

            while (!out_valid[port] &&
                   timeout < 20) begin

                @(negedge clk);
                timeout = timeout + 1;

            end

            if (out_valid[port] !== 1'b1)
                $fatal(1, "Output timeout");

            if (out_data[port*32 +: 32]
                !== expected)
                $fatal(1, "Output data mismatch");

            $display(
                "PASS: Output %0d, Data=%h",
                port,
                out_data[port*32 +: 32]
            );

            out_ready[port] = 1;

            @(negedge clk);
            out_ready[port] = 0;

        end

    endtask

    // Count accepted transfers
    always @(posedge clk) begin
        if (rst_n) begin

            for (i = 0; i < 5; i = i + 1) begin

                if (in_valid[i] && in_ready[i])
                    sent = sent + 1;

                if (out_valid[i] && out_ready[i])
                    received = received + 1;

            end
        end
    end

    initial begin

        $dumpfile("waveforms/noc_router_v2.vcd");
        $dumpvars(0, tb_noc_router);

        repeat (3) @(negedge clk);
        rst_n = 1;

        // NORTH
        send_flit(4, make_flit(1,0,100));
        check_output(0, make_flit(1,0,100));

        // SOUTH
        send_flit(4, make_flit(1,3,200));
        check_output(1, make_flit(1,3,200));

        // EAST
        send_flit(4, make_flit(3,1,300));
        check_output(2, make_flit(3,1,300));

        // WEST
        send_flit(4, make_flit(0,1,400));
        check_output(3, make_flit(0,1,400));

        // LOCAL
        send_flit(0, make_flit(1,1,500));
        check_output(4, make_flit(1,1,500));

        // Contention and backpressure:
        // Local input wins first while stalled.
        send_flit(4, make_flit(3,1,600));

        repeat (5) @(negedge clk);

        // A higher-priority requester arrives.
        send_flit(0, make_flit(3,1,700));

        repeat (5) begin
            @(negedge clk);

            if (out_valid[2] !== 1'b1 ||
                out_data[95:64] !==
                make_flit(3,1,600))
                $fatal(1, "Backpressure failed");
        end

        $display("PASS: Backpressure stability");

        check_output(2, make_flit(3,1,600));
        check_output(2, make_flit(3,1,700));

        repeat (5) @(negedge clk);

        $display("==============================");
        $display("BASELINE NOC ROUTER RESULTS");
        $display("Flits sent     : %0d", sent);
        $display("Flits received : %0d", received);

        if (sent != 7 || received != 7 ||
            out_valid !== 5'b00000)
            $fatal(1, "Transfer count mismatch");

        $display("ALL ROUTER TESTS PASSED");
        $display("==============================");

        $finish;

    end

    initial begin
        #100000;
        $fatal(1, "Simulation timeout");
    end

endmodule
