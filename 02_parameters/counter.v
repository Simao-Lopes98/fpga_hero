/*
counter.v
counter module for the parameterised counter exercise
*/

module counter
    #(parameter REGISTER_SIZE = 4)
(
    input   clk,
    input   enable,
    input reg [REGISTER_SIZE-1:0]  load,
    input   load_en,
    input   reset,
    input   up_down,

    output reg [REGISTER_SIZE-1:0] val_out
);

    localparam HIGH =   'b1;
    localparam LOW =    'b0;

    always @(posedge clk) begin
        if (reset == HIGH) begin
            val_out <= 0;
        end else if (enable == HIGH) begin
            val_out <= up_down == HIGH ? val_out + 1 : val_out - 1;
        end

        if (load_en == HIGH) begin
            val_out <= load;
        end
    end

endmodule