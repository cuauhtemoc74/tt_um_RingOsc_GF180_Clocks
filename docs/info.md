<!---

This file is used to generate your project datasheet. Please fill in the information below and delete any unused
sections.

You can also include images in this folder and reference them in the markdown. Each image must be less than
512 kb in size, and the combined size of all images must be less than 1 MB.
-->

## How it works
The Ring Oscillator (Ring_Oscillator_GF180) is a digital oscillator circuit that generates a periodic clock signal at its output (RO_out). The oscillation frequency depends on the number of stages in the ring (N parameter), as well as the propagation delay of the logic gates and interconnects in the target semiconductor technology GF180.

In this design, four Ring_Oscillator_GF180 are instantiated, for generate freq1, freq2, freq3, and freq4 frequency signals ~50 MHz, ~50 MHz/2, ~50 MHz/4, and ~50 MHz/8, (uo_out[0], uo_out[1], uo_out[2], uo_out[3]) respectively.

The inputs ui_in[3], ui_in[2] (sel_a, sel_b) respectively, control a multiplexer to select the freqx that is applied to the clock input of a Module-256 Counter to obtain 8 divided frequencies on the ports: [7:0] uio_out ([7:0] Freq_Divided): freqx/2,  freqx/4, freqx/6, freqx/8, freqx/16, freqx/32, freqx/64, freqx/128, freqx/256.

The design includes a circuit to enable the ring oscillators with the following functions: enable one and just one of the ring oscillators, turn-on all, or turn-off all. This is controlled with the , ui_in[1], ui_in[0] (RO_enable_a, RO_enable_b ), ui_in[5], ui_in[4] (all_off, all_on), respectivelly, respectivelly inputs. The input all_off has the maximum priority.

Also, the design includes a clock-divider circuit to take the clk signal of the Tiny Tapeout PCB, to be divided to show the following frequencies: clock_100KHz (uo_out[4]), clock_10KHz (uo_out[5]), clock_1KHz (uo_out[6]), and clock_1Hz (uo_out[7]).

## How to test
Use the inputs ui_in[1], ui_in[0] (RO_enable_a, RO_enable_b ), ui_in[5], ui_in[4] (all_off, all_on), to enable the Ring Oscillator to test; select the output of the ring oscillator to be divided, using the inputs: ui_in[3], ui_in[2] (sel_a, sel_b).
Connect an oscilloscope on the ports (uo_out[0], uo_out[1], uo_out[2], uo_out[3]) to see the respective oscillations or connect the oscilloscope to the outputs  [7:0] uio_out to see the divided oscillation.

Also you can see the divided clock frequency of the Tiny Tapeout PCB clock by connecting an oscilloscope to the ports, clock_100KHz (uo_out[4]), clock_10KHz (uo_out[5]), clock_1KHz (uo_out[6]), and clock_1Hz (uo_out[7]).


## External hardware

To test if the chip is alive, connect an LED to the port uo_out[7]. The LED must blink  with a 1Hz frequency.

Oscilloscope connected to the output ports, to see the exact frequency of the ring-oscillator or the clk input.
