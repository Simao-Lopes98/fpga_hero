/*
bitshift_tb.v

Test Bench for the debounce module
*/

/*
The timescale is calculated based on the clk, in this case.
fs = 12 MHz
p = 1/fs = 0.0833 us = 83,34 ns
*/
//          Unit / Precision
`timescale 1 ns / 10 ps

module bitshift_tb ();
    
    // Sim duration = 1 ns * 10000 = 10 us
    localparam SIM_DURATION = 10000;

    // Timing and clk params
    localparam H_CLK_CYCLE  = 41.67;
    localparam CLK_CYCLE    = H_CLK_CYCLE * 2;

    // Bool status
    localparam HIGH = 'b1;
    localparam LOW  = 'b0;

    reg         clk;
    reg         in;
    reg         reset;
    reg [2:0]   qs;

    // test variables
    reg [3:0]   test_input = 'b0110;
    reg [2:0]   qs_old; // Compares the 
    integer i;
    localparam  INPUT_SIZE  = 4;

    // Run simulation output file
    initial begin

        /*
        0 here means that the TB will show all signals (most verbose)
        a higher level limits the depth of signals dumped
        */
        $dumpvars(0, clk, reset, in, qs, test_input, uut);
        
        /* Wait this amount of time before finishing SIM */
        #(SIM_DURATION);

        $display("Finished");
        $finish;
    end

    // Generate clk signal: 1 / ((2 * 41.667) * 1 ns) ~= 12 MHz
    always begin
        #H_CLK_CYCLE;
        clk = ~clk;
    end

    bitshift uut (
        .clk    (clk),
        .in     (in),
        .reset  (reset),
        .qs     (qs)
    );

    initial begin
        // Set all signals to 0
        in      = LOW;
        reset   = LOW;
        clk     = LOW;
        
        // Reset
        #H_CLK_CYCLE;
        reset = HIGH;
        #CLK_CYCLE;
        reset = LOW;
        #CLK_CYCLE;

        if (qs == 'b000) begin
            $display ("Test 1 - All output set to zeros - PASS");
        end else begin
            $display ("Test 1 - All output set to zeros - FAIL");
        end

        // Drive the input
        for (i = 0; i < INPUT_SIZE; i = i + 1) begin
            in = test_input[i];
            #CLK_CYCLE;
        end

    end


endmodule