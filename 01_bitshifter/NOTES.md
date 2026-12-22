# Notes

## Testing

Always set intial values for all input signals. I forgot to set a initial value for the clk, and it didn't start..

We can limit the number of variables that appear on the testing graph. We can update the dumpvars param and add only the ones we want!

### Blocking (=) vs Non-Blocking (<=)

* When using the non blocking assignment the shift register worked as expected. It assigned each q based on its current value. It did not wait for the previous one the be set.

* When using the blocking assignement, when 1 was set, it set all of the bits at the same time. This happens because it waits (blocks) for the previous assignment to be done.

## Flip Flop count

Using the command 

``
yosys -p "read_verilog bitshift.v; synth_ice40 -top bitshift; stat" | grep DFF
``

We are able to count the number of filp flop used for each type.
Nonblocking - 3
Blocking    - 1