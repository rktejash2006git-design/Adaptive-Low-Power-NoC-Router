
module noc_fifo_bypass #(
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

    assign full = (count == DEPTH);
    assign empty = (count == 0);

    assign occupancy = count;

    assign in_ready = !full;

    // Expose incoming data when FIFO is empty
    assign out_valid = !empty || in_valid;

    assign out_data = (empty && in_valid)
                    ? in_data
                    : mem[rd_ptr];

    // Direct transfer without storage access
    assign bypass_fire =
        empty && in_valid && out_ready;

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
