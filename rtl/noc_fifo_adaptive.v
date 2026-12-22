
module noc_fifo_adaptive #(
    parameter DATA_WIDTH = 32,
    parameter DEPTH = 8
)(
    input wire clk,
    input wire rst_n,

    input wire in_valid,
    input wire [DATA_WIDTH-1:0] in_data,
    output wire in_ready,

    output wire out_valid,
    output wire [DATA_WIDTH-1:0] out_data,
    input wire out_ready,

    output wire full,
    output wire empty,
    output wire [$clog2(DEPTH+1)-1:0] occupancy
);

    localparam PTR_WIDTH =
        (DEPTH <= 1) ? 1 : $clog2(DEPTH);

    reg [DATA_WIDTH-1:0] mem [0:DEPTH-1];

    reg [PTR_WIDTH-1:0] wr_ptr;
    reg [PTR_WIDTH-1:0] rd_ptr;

    reg [$clog2(DEPTH+1)-1:0] count;

    wire push;
    wire pop;
    wire bypass_fire;
    wire bypass_attempt;
    wire bypass_enable;
    wire miss_seen;
    wire [2:0] cooldown;

    assign bypass_attempt =
        empty && in_valid && bypass_enable;

    adaptive_controller controller_inst (
        .clk(clk),
        .rst_n(rst_n),
        .bypass_attempt(bypass_attempt),
        .transfer_ready(out_ready),
        .bypass_enable(bypass_enable),
        .miss_seen(miss_seen),
        .cooldown(cooldown)
    );

    assign full = (count == DEPTH);
    assign empty = (count == 0);

    assign occupancy = count;

    assign in_ready = !full;

    // Expose incoming data when FIFO is empty
    assign out_valid = !empty || bypass_attempt;

    assign out_data = bypass_attempt
                    ? in_data
                    : mem[rd_ptr];

    // Direct transfer without storage access
    assign bypass_fire =
        bypass_attempt && out_ready;

    // Store only if direct bypass is unavailable
    assign push =
        in_valid && in_ready && !bypass_fire;

    // Pop only stored flits
    assign pop = !empty && out_ready;

    always @(posedge clk) begin
        if (rst_n && push)
            mem[wr_ptr] <= in_data;
    end

    always @(posedge clk or negedge rst_n) begin

        if (!rst_n) begin

            wr_ptr <= 0;
            rd_ptr <= 0;
            count <= 0;

        end else begin

            if (push) begin
                if (wr_ptr == DEPTH-1)
                    wr_ptr <= 0;
                else
                    wr_ptr <= wr_ptr + 1'b1;
            end

            if (pop) begin
                if (rd_ptr == DEPTH-1)
                    rd_ptr <= 0;
                else
                    rd_ptr <= rd_ptr + 1'b1;
            end

            case ({push, pop})
                2'b10: count <= count + 1'b1;
                2'b01: count <= count - 1'b1;
                default: count <= count;
            endcase

        end

    end

endmodule
