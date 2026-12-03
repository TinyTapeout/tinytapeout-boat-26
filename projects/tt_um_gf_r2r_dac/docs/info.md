<!---

This file is used to generate your project datasheet. Please fill in the information below and delete any unused
sections.

You can also include images in this folder and reference them in the markdown. Each image must be less than
512 kb in size, and the combined size of all images must be less than 1 MB.
-->

## How it works

This tile holds two independent analog blocks:

- **R2R DAC:** a simple 8 bit R2R DAC, output on **ua[3]**. It is driven externally or by a digitally generated sine
  waveform generator.
- **Quadrature VCO:** Sylvain Munaut's quadrature voltage-controlled oscillator from Tiny Tapeout GF0p3
  ([tt_um_tnt_gf_vco](https://tinytapeout.com/chips/ttgf0p3/tt_um_tnt_gf_vco),
  source: https://github.com/smunaut/tt_tnt_gf_vco). It is reused unchanged and on its original pins. This tile adds
  a power switch, so the VCO only runs when **uio[2]** is high.

## How to test

### DAC: drive externally

Set the `external data` input high to provide the DAC with external data.

Then drive the 8 inputs and observe the analog output.

### DAC: drive with internal sine wave generator

Set the `external data` input low to enable the sine generator.
A sine wave should be seen on the analog output. Every time the sine counter is at 0, digital output uo[2] should go high for one clock.

To change the frequency, set the inputs and then raise the 'load divider' input.

### VCO

1. Drive **uio[2] high** to power the VCO. With uio[2] low (or floating: a weak pull-down holds it low) the VCO has
   no supply and its outputs sit low.
2. Apply the control voltage to **ua[2]**: 0 to 3.3 V, with higher voltage giving higher frequency.
3. Observe the four phases:

| Pin | Phase |
|---|---|
| uo[0] | out_0 (digital, clean up to ~50 MHz) |
| ua[1] | out_90 (analog) |
| ua[0] | out_180 (analog) |
| uo[1] | out_270 (digital, clean up to ~50 MHz) |

Measured on GF0p3 silicon (from the original project's feedback): 120 MHz at 2.0 V, 240 MHz at 2.5 V and 317 MHz at
3.3 V on ctrl, with 90° quadrature confirmed at about 30 MHz. Above ~50 MHz the digital outputs are distorted and
the analog outputs shrink in amplitude, as on the original.

## External hardware

An oscilloscope to measure the DAC output on ua[3] and the VCO outputs, and a variable 0 to 3.3 V supply for the
VCO control voltage on ua[2].

## Credits

The VCO (layout and schematic) is by Sylvain Munaut, https://github.com/smunaut/tt_tnt_gf_vco (Apache-2.0).
The VCO power switch, its integration into this tile and the verification were made with AI assistance (Claude).
