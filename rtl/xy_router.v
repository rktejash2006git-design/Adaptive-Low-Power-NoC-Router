
module xy_router #(
    parameter COORD_WIDTH = 2,
    parameter [COORD_WIDTH-1:0] CURRENT_X = 0,
    parameter [COORD_WIDTH-1:0] CURRENT_Y = 0
)(
    input wire [COORD_WIDTH-1:0] dest_x,
    input wire [COORD_WIDTH-1:0] dest_y,

    output reg [2:0] out_port
);

    localparam NORTH = 3'd0;
    localparam SOUTH = 3'd1;
    localparam EAST  = 3'd2;
    localparam WEST  = 3'd3;
    localparam LOCAL = 3'd4;

    always @(*) begin

        if (dest_x > CURRENT_X)
            out_port = EAST;

        else if (dest_x < CURRENT_X)
            out_port = WEST;

        else if (dest_y > CURRENT_Y)
            out_port = SOUTH;

        else if (dest_y < CURRENT_Y)
            out_port = NORTH;

        else
            out_port = LOCAL;

    end

endmodule
