/*

Debounce module.
Inputs  in and clk
Outputs out_db (debouced)


ICeStick CLK = 12 MHz -> fs = 1/12 MHZ = 0.833 ns
Stabilizing time = 0.5s
So, COUNTER_VALUE ~= 600M
Can be represented in a reg with size = log2(COUNTER_VALUE) + 1
*/

`define BENCH

module debounce (
    input   in,
    input   clk,

    output  reg out_db
);
    reg [31:0] counter;
    `ifdef BENCH
    localparam COUNTER_VALUE = 5;
    `else
    localparam COUNTER_VALUE = 600_000_000;
    `endif
    
    localparam HIGH          = 'b1;
    localparam LOW           = 'b0;

    always @(posedge clk) begin
        if (in == HIGH) begin
            counter <= counter + 1;
        end else if (in == LOW) begin
            counter <= 0;
            out_db <= 0;
        end
        if (counter == COUNTER_VALUE) begin
            out_db <= 1;
            counter <= 0;
        end
    end

endmodule