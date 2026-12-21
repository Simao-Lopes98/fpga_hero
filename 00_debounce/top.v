/*
Top module
It takes to modules of the debounce, one for start and other for the reset btns
The number of start btn presses increments 3 LEDs to count to 5 
*/


module top (
    input   [1:0]   btn,
    input           clk,

    output  [2:0]   led
);

    localparam HIGH          = 'b1;
    localparam LOW           = 'b0;

    // Invert logic
    wire start_btn  = ~btn[0];
    wire rst_btn    = ~btn[1];

    reg db_start_out;
    // Stores the old value of the start btn
    reg start_btn_old;
    reg db_rst_out;
    reg [2:0] counter;

    // Assing the counter value to the 3 LEDs
    assign led = counter;

    debounce db_start_btn (
        .in     (start_btn),
        .clk    (clk),
        .out_db (db_start_out)
    );

    debounce db_rst_btn (
        .in     (rst_btn),
        .clk    (clk),
        .out_db (db_rst_out)
    );

    always @(posedge clk ) begin
        if (db_start_out == HIGH && start_btn_old != db_start_out) begin
            // Expecting it to roll-over
            counter <= counter + 1;
            start_btn_old <= db_start_out;
        end else begin
            start_btn_old <= db_start_out;
        end
        if (db_rst_out == HIGH) begin
            counter <= 0;
        end
    end

endmodule