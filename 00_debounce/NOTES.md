# Notes
These notes were written without too much care. Typos are expected :P

## Debounce
Started by creating the debounce module. This module takes in the btn and clk and outputs the debounced signal.

The debounce is procuded by using the clk and a 32 bit register to count how many pulses it has passed since the btn was pressed.
If the signal of the btn changes (goes LOW), the counter is reseted. This way we are sure the signal stabilizes.

## Top
The top modules handles the LED counting and the instanciation of the debounce modules.

The key take away here was to save the old status of the btn press. Without this, the LEDs would just flash.