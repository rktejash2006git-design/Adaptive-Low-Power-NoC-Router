
module noc_router_v4 #(
    parameter [1:0] CURRENT_X = 2'd1,
    parameter [1:0] CURRENT_Y = 2'd1
)(
    input wire clk,
    input wire rst_n,

    input wire [159:0] in_data,
    input wire [4:0] in_valid,
    output wire [4:0] in_ready,

    output wire [159:0] out_data,
    output wire [4:0] out_valid,
    input wire [4:0] out_ready
);

    wire [159:0] fifo_data;
    wire [4:0] fifo_valid;
    wire [4:0] fifo_pop;

    wire [2:0] route [0:4];

    wire [24:0] request_matrix;
    wire [24:0] grant_matrix;

    genvar i, j;

    // Input FIFO and routing units
    generate
        for (i = 0; i < 5; i = i + 1)
        begin : INPUT_PORT

            noc_fifo_adaptive #(
                .DATA_WIDTH(32),
                .DEPTH(8)
            ) fifo_inst (
                .clk(clk),
                .rst_n(rst_n),

                .in_valid(in_valid[i]),
                .in_data(in_data[i*32 +: 32]),
                .in_ready(in_ready[i]),

                .out_valid(fifo_valid[i]),
                .out_data(fifo_data[i*32 +: 32]),
                .out_ready(fifo_pop[i]),

                .full(),
                .empty(),
                .occupancy()
            );

            xy_router #(
                .COORD_WIDTH(2),
                .CURRENT_X(CURRENT_X),
                .CURRENT_Y(CURRENT_Y)
            ) route_inst (
                .dest_x(fifo_data[i*32+30 +: 2]),
                .dest_y(fifo_data[i*32+28 +: 2]),
                .out_port(route[i])
            );

        end
    endgenerate

    // Output request matrix
    generate
        for (i = 0; i < 5; i = i + 1)
        begin : REQUEST_OUT

            for (j = 0; j < 5; j = j + 1)
            begin : REQUEST_IN

                assign request_matrix[i*5+j] =
                    fifo_valid[j] &&
                    (route[j] == i);

            end
        end
    endgenerate

    // Output arbitration with stall locking
    generate
        for (i = 0; i < 5; i = i + 1)
        begin : OUTPUT_PORT

            wire [4:0] raw_grant;
            wire [4:0] arb_req;

            reg locked;
            reg [4:0] saved_grant;

            assign arb_req = locked ?
                saved_grant :
                request_matrix[i*5 +: 5];

            rr_arbiter arb_inst (
                .clk(clk),
                .rst_n(rst_n),
                .req(arb_req),
                .accept(out_ready[i] &&
                        out_valid[i]),
                .grant(raw_grant)
            );

            assign grant_matrix[i*5 +: 5] =
                locked ? saved_grant : raw_grant;

            assign out_valid[i] =
                |grant_matrix[i*5 +: 5];

            always @(posedge clk or negedge rst_n)
            begin

                if (!rst_n) begin
                    locked <= 1'b0;
                    saved_grant <= 5'b0;
                end

                else if (out_valid[i]) begin

                    if (out_ready[i]) begin
                        locked <= 1'b0;
                    end

                    else if (!locked) begin
                        locked <= 1'b1;
                        saved_grant <= raw_grant;
                    end

                end

            end

        end
    endgenerate

    // Pop FIFO only after successful transfer
    generate
        for (j = 0; j < 5; j = j + 1)
        begin : POP_CONTROL

            wire [4:0] transfer;

            for (i = 0; i < 5; i = i + 1)
            begin : OUTPUT_CHECK

                assign transfer[i] =
                    grant_matrix[i*5+j] &&
                    out_ready[i];

            end

            assign fifo_pop[j] = |transfer;

        end
    endgenerate

    // Crossbar datapath
    noc_crossbar #(
        .DATA_WIDTH(32),
        .PORTS(5)
    ) crossbar_inst (
        .in_data(fifo_data),
        .grant_matrix(grant_matrix),
        .out_data(out_data)
    );

endmodule
