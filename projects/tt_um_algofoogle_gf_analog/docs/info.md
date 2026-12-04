## What is this?

> **If you're looking for a quick testing guide,** see "***How to test***".

![GDS layout of ttgf0p3-algofoogle-analog](./gds-layout.png)

This gf180mcuD mixed-signal project plays around with VCOs, including clocking some simple digital logic from controllable on-chip oscillators across frequency ranges, to see what breaks. It was submitted and tested on TTGF0p3 experimentally, then elected to be included on TTBOAT26.

There are two voltage-controlled oscillators (VCOs), a 9-bit resistor DAC (RDAC), a configurable high-speed digital "worker", and a VGA diagnostic display.


## How it works

There are two VCOs: one that's somewhat independent and controlled by an external control voltage; and the other controlled by a 9-bit DAC that needs an 18-bit control word loaded (shifted in externally, 3 bits at a time -- see "***Configuration***") to set the DAC code but also some other mode selection signals.

### Divided VCO outputs

Both VCOs have independent frequency divider chains:

| Division | External VCO | RDAC VCO |
| --- | --- | --- |
| div-1 (raw) | `uio[0]` | `uio[4]` |
| div-2 | `uio[1]` | `uio[5]` |
| div-16 | `uio[2]` | `uio[6]` |
| div-32 | `uio[3]` | `uio[7]` |

All eight `uio` pins are outputs.


### Externally-controlled VCO

The external VCO is a five-stage current-starved ring oscillator controlled by the voltage on `ua[0]`. Its buffered output is on `ua[1]`. The expected frequency range is approximately 2-400 MHz over 0.55-3.3V driven on `ua[0]`.

### Internally-controlled VCO

The second VCO is controlled by the on-chip 9-bit RDAC (codes 0-511, configured as part of an 18-bit control word that gets shifted in externally). Its control voltage can be measured on `ua[2]` and its buffered output on `ua[3]`. Do not drive `ua[2]` externally (unless you know what you're doing and you want to fight the RDAC).


### Worker and VGA

The worker is a 12-bit counter clocked by a selectable VCO or system clock. It resets during horizontal blanking, allowing each VGA scanline to demonstrate its counting speed. The upper 6 counter bits are displayed as RGB colour until the worker asserts `done`, after which a pattern is displayed which is derived from X/Y pixel coordinates.

The dedicated outputs (`uo`) map to the Tiny VGA PMOD pinout. `vga_mode` (`ui[7]`) selects 640x480 timing (0) or reduced-horizontal-resolution 1440x900 timing (1).

The Tiny Tapeout `clk` input is primarily used by the VGA logic portion and should be supplied with a ~25.175MHz clock (25MHz is fine) when `vga_mode==0` or a 26.6175MHz clock when the mode is 1.


### Configuration

The DAC and worker share an 18-bit configuration word:

| Bits | Function | Reset default |
| --- | --- | --- |
| 17:9 | DAC code | 203 |
| 8:6 | Worker clock selection | 1 |
| 5:3 | System clock delay | 1 |
| 2:0 | Worker mode | 1 |

To program it, hold `dac_load` (`ui[3]`) high and transfer six 3-bit values on `ui[2:0]`, most significant triplet first. Pulse `dac_shift` (`ui[4]`) for each triplet, allowing several system clock cycles for synchronization. The sixth accepted rising edge applies the configuration. Then lower `dac_load`.

For example, the default configuration is transmitted as `3, 1, 3, 1, 1, 1`.

Worker clock selection:

- 0: External VCO
- 1: RDAC VCO
- 2: System clock
- 3: Delayed system clock (delay setting 0-7 selects the number of delay cells)
- 4-7: Stopped clock (except during worker reset)

Worker modes:

- 0: Count to 3000, then assert `done`.
- 1: Count to the VGA vertical coordinate, then assert `done`.
- 2: Count continuously, wrapping at 4096.
- 3-7: Unimplemented.

`vco_disable` (`ui[5]`) forces the RDAC code to zero without changing the stored configuration. `test_mode` (`ui[6]`) automatically increments the DAC code once per scanline, wrapping at 512.

## How to test

### Quick externally-controlled VCO test

*   Apply power, with `ua[0]` held at 0V and `rst_n` high. The TT `clk` is not used by this circuit. Expect to see no oscillation on `vco_out` or `uio_out[5:1]`.
*   Raise `ua[0]` to 0.55V, and you _might_ see `ua[1]` oscillating at about 2MHz, 3.3Vpp, about 50% duty cycle.
*   Raise `ua[0]` slowly and if `ua[1]` wasn't already oscillating then you should see it start at least by the time `ua[0]` reaches 0.65V (if not sooner), and as you raise `ua[0]` further the frequency should rapidly increase.
*   Observe digital-buffered (and TT-digital-mux-shaped) output via the "***Divided VCO outputs***".


### Quick RDAC-controlled VCO test

*   Hold `ua[5:0]` low, initially.
*   Provide a suitable system clock (nominally 25 MHz for 640x480 VGA) and reset the design. A default configuration is loaded at reset (in the 18-bit control word).
*   Expect to see `ua[2]` at about 1.31V (RDAC code is 203 at reset, so: `203/511*3.3=1.31`) and `ua[3]` should be oscillating in the ballpark of 133MHz (though probably attenuated a fair bit).
*   Check the "***Divided VCO outputs***".
*   Connect a VGA PMOD and check what should be *mostly* a stable display of colour bars.
*   Enable `test_mode` (`ui[6]`) to let it automatically sweep the RDAC VCO frequency. Observe worker behaviour through the on-screen display: This is a diagnostic aid, not a definitive maximum-frequency test. Expect to see evidence of the counter speeding up on each successive VGA line (i.e. colour bands contract increasingly towards the left edge of the screen).
*   Set `vco_disable` (`ui[5]`) high and expect to see the VCO stop oscillating.
*   Enable the VCO again, disable `test_mode`, then try shifting in different configuration (see "***Configuration***"), maybe initially setting different RDAC codes, then experimenting with different Worker modes and different clock sources.

## External hardware

*   Adjustable 0-3.3 V source.
*   Oscilloscope with suitable bandwidth and low-capacitance probes.
*   GPIO controller or microcontroller for configuration, and a system clock source -- Tiny Tapeout demo board does all of this.
*   Optional Tiny VGA PMOD and compatible monitor.
