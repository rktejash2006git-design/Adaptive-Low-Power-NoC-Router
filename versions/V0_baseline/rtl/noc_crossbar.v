
module noc_crossbar #(
    parameter DATA_WIDTH = 32,
    parameter PORTS = 5
)(
    input wire [PORTS*DATA_WIDTH-1:0] in_data,

    input wire [PORTS*PORTS-1:0] grant_matrix,

    output reg [PORTS*DATA_WIDTH-1:0] out_data
);

    integer i, j;

    always @(*) begin

        out_data = 0;

        for (i = 0; i < PORTS; i = i + 1) begin

            for (j = 0; j < PORTS; j = j + 1) begin

                if (grant_matrix[i*PORTS+j]) begin

                    out_data[i*DATA_WIDTH +: DATA_WIDTH] =
                        out_data[i*DATA_WIDTH +: DATA_WIDTH] |
                        in_data[j*DATA_WIDTH +: DATA_WIDTH];

                end

            end

        end

    end

endmodule
