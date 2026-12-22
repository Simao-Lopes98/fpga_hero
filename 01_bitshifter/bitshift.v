/*
3 stage bitshifter, tested with blocking and non blocking assignments
*/

module bitshift (
    input clk,
    input in,
    input reset,

    output reg [2:0] qs
);

    localparam HIGH = 'b1;
    localparam LOW = 'b0;

    always @(negedge clk) begin
        if (reset == HIGH) begin
            qs <= 'b000;
        end else begin
            qs[0] <= in;
            qs[1] <= qs[0];
            qs[2] <= qs[1];
        end
    end

endmodule