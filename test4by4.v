module testbench;

logic clk;
logic rst;

logic [7:0] a0, a1, a2, a3;
logic [7:0] b0, b1, b2, b3;

logic [15:0]
c00, c01, c02, c03,
c10, c11, c12, c13,
c20, c21, c22, c23,
c30, c31, c32, c33;

systolic_array_4x4 dut (

    .clk(clk),
    .rst(rst),

    .a0(a0), .a1(a1), .a2(a2), .a3(a3),
    .b0(b0), .b1(b1), .b2(b2), .b3(b3),

    .c00(c00), .c01(c01), .c02(c02), .c03(c03),
    .c10(c10), .c11(c11), .c12(c12), .c13(c13),
    .c20(c20), .c21(c21), .c22(c22), .c23(c23),
    .c30(c30), .c31(c31), .c32(c32), .c33(c33)
);

always #5 clk = ~clk;

initial begin

    $dumpfile("dump.vcd");
    $dumpvars(0, testbench);

    clk = 0;
    rst = 1;

    a0 = 1; a1 = 2; a2 = 3; a3 = 4;
    b0 = 5; b1 = 6; b2 = 7; b3 = 8;

    #10;
    rst = 0;

    #50;

    $display("c00 = %d", c00);
    $display("c11 = %d", c11);
    $display("c22 = %d", c22);
    $display("c33 = %d", c33);

    #20;
    $finish;

end

endmodule