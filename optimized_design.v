// Code your design here

module mac_pe (
    input clk, rst,
    input [7:0] a_in, b_in,
    input [15:0] c_in,
    output reg [7:0] a_out, b_out,
    output reg [15:0] c_out
);
    // Optimization: Internal pipeline register
    reg [15:0] product_reg;

    always @(posedge clk) begin
        if (rst) begin
            a_out <= 0; b_out <= 0; product_reg <= 0; c_out <= 0;
        end else begin
            // Stage 1: Capture inputs and Multiply
            a_out <= a_in;
            b_out <= b_in;
            product_reg <= a_in * b_in; 

            // Stage 2: Accumulate (using the product from the PREVIOUS cycle)
            c_out <= product_reg + c_in;
        end
    end
endmodule



module systolic_array_4x4 (

    input clk,
    input rst,

    input [7:0] a0, a1, a2, a3,
    input [7:0] b0, b1, b2, b3,

    output [15:0] c00, c01, c02, c03,
    output [15:0] c10, c11, c12, c13,
    output [15:0] c20, c21, c22, c23,
    output [15:0] c30, c31, c32, c33
);

wire [7:0] a00, a01, a02, a03;
wire [7:0] a10, a11, a12, a13;
wire [7:0] a20, a21, a22, a23;
wire [7:0] a30, a31, a32, a33;

wire [7:0] b00, b01, b02, b03;
wire [7:0] b10, b11, b12, b13;
wire [7:0] b20, b21, b22, b23;
wire [7:0] b30, b31, b32, b33;


// ROW 0
mac_pe pe00 (
    .clk(clk), .rst(rst),
    .a_in(a0), .b_in(b0),
    .c_in(16'd0),
    .a_out(a00), .b_out(b00),
    .c_out(c00)
);

mac_pe pe01 (
    .clk(clk), .rst(rst),
    .a_in(a00), .b_in(b1),
    .c_in(16'd0),
    .a_out(a01), .b_out(b01),
    .c_out(c01)
);

mac_pe pe02 (
    .clk(clk), .rst(rst),
    .a_in(a01), .b_in(b2),
    .c_in(16'd0),
    .a_out(a02), .b_out(b02),
    .c_out(c02)
);

mac_pe pe03 (
    .clk(clk), .rst(rst),
    .a_in(a02), .b_in(b3),
    .c_in(16'd0),
    .a_out(a03), .b_out(b03),
    .c_out(c03)
);


// ROW 1
mac_pe pe10 (
    .clk(clk), .rst(rst),
    .a_in(a1), .b_in(b00),
    .c_in(16'd0),
    .a_out(a10), .b_out(b10),
    .c_out(c10)
);

mac_pe pe11 (
    .clk(clk), .rst(rst),
    .a_in(a10), .b_in(b01),
    .c_in(16'd0),
    .a_out(a11), .b_out(b11),
    .c_out(c11)
);

mac_pe pe12 (
    .clk(clk), .rst(rst),
    .a_in(a11), .b_in(b02),
    .c_in(16'd0),
    .a_out(a12), .b_out(b12),
    .c_out(c12)
);

mac_pe pe13 (
    .clk(clk), .rst(rst),
    .a_in(a12), .b_in(b03),
    .c_in(16'd0),
    .a_out(a13), .b_out(b13),
    .c_out(c13)
);


// ROW 2
mac_pe pe20 (
    .clk(clk), .rst(rst),
    .a_in(a2), .b_in(b10),
    .c_in(16'd0),
    .a_out(a20), .b_out(b20),
    .c_out(c20)
);

mac_pe pe21 (
    .clk(clk), .rst(rst),
    .a_in(a20), .b_in(b11),
    .c_in(16'd0),
    .a_out(a21), .b_out(b21),
    .c_out(c21)
);

mac_pe pe22 (
    .clk(clk), .rst(rst),
    .a_in(a21), .b_in(b12),
    .c_in(16'd0),
    .a_out(a22), .b_out(b22),
    .c_out(c22)
);

mac_pe pe23 (
    .clk(clk), .rst(rst),
    .a_in(a22), .b_in(b13),
    .c_in(16'd0),
    .a_out(a23), .b_out(b23),
    .c_out(c23)
);


// ROW 3
mac_pe pe30 (
    .clk(clk), .rst(rst),
    .a_in(a3), .b_in(b20),
    .c_in(16'd0),
    .a_out(a30), .b_out(b30),
    .c_out(c30)
);

mac_pe pe31 (
    .clk(clk), .rst(rst),
    .a_in(a30), .b_in(b21),
    .c_in(16'd0),
    .a_out(a31), .b_out(b31),
    .c_out(c31)
);

mac_pe pe32 (
    .clk(clk), .rst(rst),
    .a_in(a31), .b_in(b22),
    .c_in(16'd0),
    .a_out(a32), .b_out(b32),
    .c_out(c32)
);

mac_pe pe33 (
    .clk(clk), .rst(rst),
    .a_in(a32), .b_in(b23),
    .c_in(16'd0),
    .a_out(a33), .b_out(b33),
    .c_out(c33)
);

endmodule ( optimized code)
