
`timescale 1ns/1ps

module tb_xy_exhaustive;

    reg [1:0] dest_x;
    reg [1:0] dest_y;

    wire [2:0] ports [0:15];

    genvar sx, sy;

    generate
        for (sx = 0; sx < 4; sx = sx + 1) begin : GX
            for (sy = 0; sy < 4; sy = sy + 1) begin : GY

                xy_router #(
                    .CURRENT_X(sx),
                    .CURRENT_Y(sy)
                ) dut (
                    .dest_x(dest_x),
                    .dest_y(dest_y),
                    .out_port(ports[sx*4+sy])
                );

            end
        end
    endgenerate

    integer x, y, a, b;
    integer passed = 0;
    reg [2:0] expected;

    initial begin

        for (x = 0; x < 4; x = x + 1) begin
            for (y = 0; y < 4; y = y + 1) begin

                dest_x = x;
                dest_y = y;

                #10;

                for (a = 0; a < 4; a = a + 1) begin
                    for (b = 0; b < 4; b = b + 1) begin

                        if (x > a)
                            expected = 3'd2;
                        else if (x < a)
                            expected = 3'd3;
                        else if (y > b)
                            expected = 3'd1;
                        else if (y < b)
                            expected = 3'd0;
                        else
                            expected = 3'd4;

                        if (ports[a*4+b] !== expected)
                            $fatal(1,
                                "FAIL: Source (%0d,%0d) Destination (%0d,%0d)",
                                a,b,x,y);

                        passed = passed + 1;

                    end
                end

            end
        end

        $display("==============================");
        $display("EXHAUSTIVE XY ROUTING TEST");
        $display("Source routers : 16");
        $display("Destinations   : 16");
        $display("Passed         : %0d / 256", passed);
        $display("==============================");

        $finish;

    end

endmodule
