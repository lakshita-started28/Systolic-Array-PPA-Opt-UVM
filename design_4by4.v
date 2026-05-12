module mac_pe (
    input  logic        clk,
    input  logic        rst,

    input  logic [7:0]  a_in,
    input  logic [7:0]  b_in,
    input  logic [15:0] c_in,

    output logic [7:0]  a_out,
    output logic [7:0]  b_out,
    output logic [15:0] c_out
);

always_ff @(posedge clk) begin
    if (rst) begin
        a_out <= 0;
        b_out <= 0;
        c_out <= 0;
    end
    else begin
        a_out <= a_in;
        b_out <= b_in;
        c_out <= (a_in * b_in) + c_in;
    end
end

endmodule


module systolic_array_4x4 (

    input logic clk,
    input logic rst,

    input logic [7:0] a0, a1, a2, a3,
    input logic [7:0] b0, b1, b2, b3,

    output logic [15:0] c00, c01, c02, c03,
    output logic [15:0] c10, c11, c12, c13,
    output logic [15:0] c20, c21, c22, c23,
    output logic [15:0] c30, c31, c32, c33
);

logic [7:0] a_wire [0:3][0:3];
logic [7:0] b_wire [0:3][0:3];


// ROW 0
mac_pe pe00 (
    .clk(clk), .rst(rst),
    .a_in(a0), .b_in(b0),
    .c_in(16'd0),
    .a_out(a_wire[0][0]),
    .b_out(b_wire[0][0]),
    .c_out(c00)
);

mac_pe pe01 (
    .clk(clk), .rst(rst),
    .a_in(a_wire[0][0]), .b_in(b1),
    .c_in(16'd0),
    .a_out(a_wire[0][1]),
    .b_out(b_wire[0][1]),
    .c_out(c01)
);

mac_pe pe02 (
    .clk(clk), .rst(rst),
    .a_in(a_wire[0][1]), .b_in(b2),
    .c_in(16'd0),
    .a_out(a_wire[0][2]),
    .b_out(b_wire[0][2]),
    .c_out(c02)
);

mac_pe pe03 (
    .clk(clk), .rst(rst),
    .a_in(a_wire[0][2]), .b_in(b3),
    .c_in(16'd0),
    .a_out(a_wire[0][3]),
    .b_out(b_wire[0][3]),
    .c_out(c03)
);


// ROW 1
mac_pe pe10 (
    .clk(clk), .rst(rst),
    .a_in(a1), .b_in(b_wire[0][0]),
    .c_in(16'd0),
    .a_out(a_wire[1][0]),
    .b_out(b_wire[1][0]),
    .c_out(c10)
);

mac_pe pe11 (
    .clk(clk), .rst(rst),
    .a_in(a_wire[1][0]), .b_in(b_wire[0][1]),
    .c_in(16'd0),
    .a_out(a_wire[1][1]),
    .b_out(b_wire[1][1]),
    .c_out(c11)
);

mac_pe pe12 (
    .clk(clk), .rst(rst),
    .a_in(a_wire[1][1]), .b_in(b_wire[0][2]),
    .c_in(16'd0),
    .a_out(a_wire[1][2]),
    .b_out(b_wire[1][2]),
    .c_out(c12)
);

mac_pe pe13 (
    .clk(clk), .rst(rst),
    .a_in(a_wire[1][2]), .b_in(b_wire[0][3]),
    .c_in(16'd0),
    .a_out(a_wire[1][3]),
    .b_out(b_wire[1][3]),
    .c_out(c13)
);


// ROW 2
mac_pe pe20 (
    .clk(clk), .rst(rst),
    .a_in(a2), .b_in(b_wire[1][0]),
    .c_in(16'd0),
    .a_out(a_wire[2][0]),
    .b_out(b_wire[2][0]),
    .c_out(c20)
);

mac_pe pe21 (
    .clk(clk), .rst(rst),
    .a_in(a_wire[2][0]), .b_in(b_wire[1][1]),
    .c_in(16'd0),
    .a_out(a_wire[2][1]),
    .b_out(b_wire[2][1]),
    .c_out(c21)
);

mac_pe pe22 (
    .clk(clk), .rst(rst),
    .a_in(a_wire[2][1]), .b_in(b_wire[1][2]),
    .c_in(16'd0),
    .a_out(a_wire[2][2]),
    .b_out(b_wire[2][2]),
    .c_out(c22)
);

mac_pe pe23 (
    .clk(clk), .rst(rst),
    .a_in(a_wire[2][2]), .b_in(b_wire[1][3]),
    .c_in(16'd0),
    .a_out(a_wire[2][3]),
    .b_out(b_wire[2][3]),
    .c_out(c23)
);


// ROW 3
mac_pe pe30 (
    .clk(clk), .rst(rst),
    .a_in(a3), .b_in(b_wire[2][0]),
    .c_in(16'd0),
    .a_out(a_wire[3][0]),
    .b_out(b_wire[3][0]),
    .c_out(c30)
);

mac_pe pe31 (
    .clk(clk), .rst(rst),
    .a_in(a_wire[3][0]), .b_in(b_wire[2][1]),
    .c_in(16'd0),
    .a_out(a_wire[3][1]),
    .b_out(b_wire[3][1]),
    .c_out(c31)
);

mac_pe pe32 (
    .clk(clk), .rst(rst),
    .a_in(a_wire[3][1]), .b_in(b_wire[2][2]),
    .c_in(16'd0),
    .a_out(a_wire[3][2]),
    .b_out(b_wire[3][2]),
    .c_out(c32)
);

mac_pe pe33 (
    .clk(clk), .rst(rst),
    .a_in(a_wire[3][2]), .b_in(b_wire[2][3]),
    .c_in(16'd0),
    .a_out(a_wire[3][3]),
    .b_out(b_wire[3][3]),
    .c_out(c33)
);

endmodule