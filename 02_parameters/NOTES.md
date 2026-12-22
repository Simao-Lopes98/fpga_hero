# Notes

## PCF building problems
- I got some errors when building due to undeclared .pcf signals. As this challange is not supose to run on hardware, apio sim will ignore the PCF.

## Parameterized module
- The size of input and output registers can be defined during the module's instanciation. This is done by using the #(parameter XPTO = XXX, ...) right after the module name. With "XXX" being the default value.
- After instatiating the module, one can update the paramter using defparam keyword.