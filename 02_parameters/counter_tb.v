/*
Counter block testbench
*/
//         Unit / Precision 
`timescale 1 ns / 1 ps

module counter_tb ();
    
    // Sim duration = 1 ns * 10000 = 10 us
    localparam SIM_DURATION = 10000;

    // Timing and clk params
    localparam H_CLK_CYCLE  = 41.67;
    localparam CLK_CYCLE    = H_CLK_CYCLE * 2;

    // Bool status
    localparam HIGH = 'b1;
    localparam LOW  = 'b0;

    integer errors;

    // UUT specific
    localparam REGISTER_SIZE = 8;

    reg clk;
    reg enable;
    reg [REGISTER_SIZE-1:0] load;
    reg load_en;
    reg reset;
    reg up_down;
    reg [REGISTER_SIZE-1:0] val_out;

    // Run simulation output file
    initial begin

        /*
        0 here means that the TB will show all signals (most verbose)
        a higher level limits the depth of signals dumped
        */
        $dumpvars(0, clk, enable, load, load_en, reset, up_down, val_out, uut);
        
        /* Wait this amount of time before finishing SIM */
        #(SIM_DURATION);

        $display("Finished");
        $finish;
    end

    always begin
        #H_CLK_CYCLE;
        clk = ~clk;
    end


    counter uut 
    (
        .clk (clk),
        .enable (enable),
        .load (load),
        .load_en (load_en),
        .reset (reset),
        .up_down (up_down),
        .val_out (val_out)
    );

    defparam uut.REGISTER_SIZE = REGISTER_SIZE;

    initial begin
        errors = 0;

        // Set initial values
        clk = 0;
        enable = 0;
        load = 0;
        load_en = 0;
        reset = 0;
        up_down = 1;

        #H_CLK_CYCLE;
        reset = HIGH;
        #CLK_CYCLE;
        reset = LOW;

        // Count up
        #H_CLK_CYCLE;
        enable = HIGH;
        #(CLK_CYCLE * 3)
        enable = LOW;

        if (val_out == 3) begin
            $display("Test 1 PASS");
        end else begin
            $display("Test 1 FAIL");
            errors = errors + 1;
        end

        // Reset values
        #H_CLK_CYCLE;
        reset = HIGH;
        #CLK_CYCLE;
        reset = LOW;

        if (val_out == 0) begin
            $display("Test 1 PASS");
        end else begin
            $display("Test 1 FAIL");
            errors = errors + 1;
        end

        // Decrement
        up_down = 0;

        #H_CLK_CYCLE;
        enable = HIGH;
        #(CLK_CYCLE * 5)
        enable = LOW;
        
        // Increment
        up_down = 1;

        #H_CLK_CYCLE;
        load = 'hA;
        load_en = HIGH;
        #CLK_CYCLE;
        load_en = LOW;

        if (val_out == 'hA) begin
            $display("Test 3 PASS");
        end else begin
            $display("Test 3 FAIL");
            errors = errors + 1;
        end

        if (errors == 0) begin
            $display("--- TEST PASS ---");
        end else begin
            $display("--- TEST FAILED ---");
        end
        
    end

endmodule