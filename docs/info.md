<!---

This file is used to generate your project datasheet. Please fill in the information below and delete any unused
sections.

You can also include images in this folder and reference them in the markdown. Each image must be less than
512 kb in size, and the combined size of all images must be less than 1 MB.
-->

## How it works

This project implements a 4-bit hexadecimal up/down counter, originally developed in VHDL for the Basys 2 FPGA board and migrated to Verilog for Tiny Tapeout.

A clock divider generates a one-second enable pulse (assuming a 50 MHz input clock).

Two inputs control the counter:

ui_in[0]: Enables or pauses counting.

ui_in[1]: Selects the direction (1 = up, 0 = down).

The counter wraps around between 0 and 15. Its value is displayed in hexadecimal through a seven-segment decoder (uo_out[6:0]) and simultaneously provided as a 4-bit digital output for an external DAC (uio_out[3:0]).

By manually changing the counting direction at the limits, the DAC can produce a stepped approximation of a triangular waveform.

## How to test

1. Apply rst_n = 0 to reset the counter.
2. Set rst_n = 1 to release reset.
3. Set ui_in[0] = 1 to enable counting.
4. Use ui_in[1] to select the counting direction.
5. Observe the hexadecimal display outputs and the 4-bit DAC interface.

The direction can be changed while counting without resetting the current value.

## External hardware

Seven-segment display: Common-anode display with current-limiting resistors, connected to uo_out[6:0].

4-bit DAC: Connected to uio_out[3:0] to convert the counter value into an analog voltage.

Oscilloscope (optional): To observe the DAC output waveform.

External components must comply with the electrical specifications of the Tiny Tapeout interface.
