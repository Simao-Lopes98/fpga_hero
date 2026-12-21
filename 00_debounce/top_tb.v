/*
top_tb.v

Test Bench for the debounce module
*/

/*
The timescale is calculated based on the clk, in this case.
fs = 12 MHz
p = 1/fs = 0.0833 us = 83,34 ns
*/
//          Unit / Precision
`timescale 1 ns / 10 ps

module top_tb ();
    
    // Sim duration = 1 ns * 10000 = 10 us
    localparam SIM_DURATION = 10000;

    localparam DEBOUNDE_COUNTER_VALUE = 5;
    localparam LED_COUNTER_VALUE = 5;

    // Params for delays
    localparam H_CLK_CYCLE      = 47;
    localparam CLK_CYCLE        = H_CLK_CYCLE * 2;
    localparam TWO_CLK_CYCLE    = CLK_CYCLE * 2;
    localparam DEBOUNDE_CYCLE   = CLK_CYCLE * DEBOUNDE_COUNTER_VALUE;

    // Inputs (TODO: Invert logic)
    reg [1:0]   btn;
    reg         clk;
    
    //Outpts
    reg [2:0]   led;

    // Run simulation output file
    initial begin

        /*
        0 here means that the TB will show all signals (most verbose)
        a higher level limits the depth of signals dumped
        */
        $dumpvars(0, top_tb);
        
        /* Wait this amount of time before finishing SIM */
        #(SIM_DURATION);

        $display("Finished");
        $finish;
    end

    // Generate clk signal: 1 / ((2 * 41.667) * 1 ns) ~= 12 MHz
    always begin
        #H_CLK_CYCLE
        clk = ~clk;
    end

    top uut (
        .btn    (btn),
        .clk    (clk),
        .led    (led)
    );

    integer i;

    // Test
    initial begin
        // Set all to zero
        clk     = 'b0;
        btn[0]  = 'b0;
        btn[1]  = 'b0;
        
        // Toggle Reset Btn
        btn[1] = 'b1;
        #TWO_CLK_CYCLE;
        btn[1] = 'b0;

        #CLK_CYCLE;

        // Perform a debounce cycle on reset to start it
        btn[1] = 'b1;
        #DEBOUNDE_CYCLE;
        btn[1] = 'b0;

        #CLK_CYCLE;

        for (i = 0; i < LED_COUNTER_VALUE; i = i + 1) begin
            // Perform a debounce cycle on reset to start it
            btn[0] = 'b1;
            #DEBOUNDE_CYCLE;
            btn[0] = 'b0;
            #CLK_CYCLE;
        end

        // Restart it
        btn[1] = 'b1;
        #DEBOUNDE_CYCLE;
        btn[1] = 'b0;

    end

endmodule