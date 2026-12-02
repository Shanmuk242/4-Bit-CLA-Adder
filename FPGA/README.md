# Part-III: Verilog & FPGA Implementation (Vivado) — Spartan-7 XC7S50

Batch-mode Vivado flow for the VLSI Design course project, Part-III:
behavioural Verilog + self-checking testbenches (III.1) and FPGA synthesis /
implementation / hardware validation (III.2).

```
fpga/
├── rtl/
│   ├── slow_vector_gen.v    auto test-vector generator (scope-friendly, reset-free)
│   ├── top_cla4.v           4-bit CLA adder top — instantiates cla4_sync (Fig. 1(i))
│   └── top_simd8.v          SIMD-reconfigurable 8-bit adder top (2x cla4_comb + gate)
├── xdc/
│   └── boolean.xdc    pin constraints — EDIT pin numbers for YOUR board
├── scripts/
│   ├── create_project.tcl   creates part3_vivado/ project (batch)
│   ├── run_sim.tcl          runs one testbench in XSim
│   ├── run_design.tcl       synth + impl + bitstream for one top
│   ├── program.tcl          JTAG programming
│   └── run_all.tcl          all of the above in one command
└── reports/                 timing & utilization reports (generated)
```

The adder designs themselves live in `../part3_verilog/` (`cla4.v`,
`simd_adder8.v`, `tb_cla4.v`, `tb_simd_adder8.v`) and are referenced in place.

## Requirements

- **Vivado 2019.1 or newer**, Linux or Windows. Vivado does **not** run on
  macOS — copy the whole `VLSI_Project` folder to the lab machine (the
  scripts use relative paths, so the folder must stay intact).
- Spartan-7 **XC7S50** board + USB JTAG cable.
- Both designs are tiny: any speed grade closes timing at 100 MHz trivially.

## Step 0 — Select the exact part

The XC7S50 comes in several packages. Pass the exact part when creating the
project (default is `xc7s50csga324-1`):

| Board / kit                        | Part                 |
|------------------------------------|----------------------|
| SP701 evaluation kit               | `xc7s50fgg676-1`     |
| Core modules (e.g. CSG324 modules) | `xc7s50csga324-1`     |
| Other (check chip marking)         | `xc7s50<package>-<spd>` |

Verify the speed grade from the marking on the chip (e.g. `-1`, `-2`).

## Step 1 — Assign pins (one-time)

1. Open `xdc/boolean.xdc`. Every `PACKAGE_PIN` line is commented with
   `??` — fill in pin numbers from your **board schematic / user guide** and
   uncomment them.
2. If the board oscillator is not 100 MHz, change the `create_clock` period.
3. Only 13 I/O are needed: `clk`, `led[3:0]`, `scope[7:0]`. Any GPIO header,
   LED bank, or spare test points work for `scope[]`.

Until pins are assigned, synthesis/implementation complete, but
`write_bitstream` fails with DRC `UCIO-1` (unconstrained I/O) — that is
intentional, so you never program random pins. (A temporary severity-override
line is provided in the XDC for exploration only.)

## Step 2 — Run the flow

From the `fpga/` directory:

```bash
# 0) create project (add -tclargs <part> if not xc7s50csga324-1)
vivado -mode batch -source scripts/create_project.tcl

# 1) behavioural verification — Part-III.1
vivado -mode batch -source scripts/run_sim.tcl -tclargs tb_cla4
vivado -mode batch -source scripts/run_sim.tcl -tclargs tb_simd_adder8

# 2) synthesis + implementation + bitstream — Part-III.2
vivado -mode batch -source scripts/run_design.tcl -tclargs top_cla4
vivado -mode batch -source scripts/run_design.tcl -tclargs top_simd8

# 3) program the board (connect USB JTAG first)
vivado -mode batch -source scripts/program.tcl -tclargs bitstreams/top_cla4.bit
vivado -mode batch -source scripts/program.tcl -tclargs bitstreams/top_simd8.bit
```

Or everything in one shot:

```bash
vivado -mode batch -source scripts/run_all.tcl
```

**GUI alternative:** launch `vivado`, open `../part3_vivado/vlsi_part3.xpr`,
pick the top in *Sources → Set as Top*, then use the *Flow Navigator*.

## What goes where

| Item | Location |
|---|---|
| XSim pass messages | console / `vivado.log` — `ALL 518 TESTS PASSED`, `ALL 210 TESTS PASSED` |
| Simulation waveforms | `part3_vivado/vlsi_part3.sim/sim_1/behav/xsim/*.wdb` (open in Vivado GUI) |
| Bitstreams | `part3_vivado/vlsi_part3.runs/impl_1/top_*.bit` |
| Timing / utilization reports | `fpga/reports/top_*_timing_summary.rpt`, `top_*_utilization.rpt` |

## Hardware test scenarios (for the report / viva)

The tops are reset-free and self-stimulating, so they demonstrate both
designs on any board, even without switches:

**top_cla4 (Fig. 1(i) structure: input regs → CLA → output regs)**
- An internal generator sweeps all 512 combinations of `a[3:0]`, `b[3:0]`,
  `cin` at ~763 Hz (full sweep every ~0.67 s); `led[3:0]` shows `sum[3:0]`.
- Oscilloscope taps on `scope[7:0] = {sum[3:0], cout, cin, 1'b0, trig}`; trigger on
  `scope[0]` (763 Hz square wave). Because `cin = vec[0]`, the worst-case
  transition — `a=1111, b=0000, cin 0→1`, sum rolling `1111→0000` while `cout`
  rises — repeats every sweep (~1.5× per second), matching the critical-vector
  test of Part-I Q9 in hardware.

**top_simd8 (Part-II architecture: CLA0 → carry-gate → CLA1, registered outputs)**
- Sweeps all 262,144 `{a[7:0], simd_mode, b[7:0], cin}` vectors at ~763 Hz with
  no bit aliasing; `led[3:0]` shows the registered lower nibble.
- `simd_mode` (`scope[1]`) alternates 8-bit / dual-4-bit mode every 512 vectors
  (~0.67 s): in dual-4-bit mode, `cout_low` (`scope[2]`) shows the isolated
  lower-lane carry while `sum[7:4]` (`scope[7:4]`) stops following the lower
  nibble — direct hardware evidence of carry isolation.
- Outputs are registered in `top_simd8`, so Vivado's `WNS` measures the
  reg-to-reg critical path through `simd_adder8`.
- Trigger on `scope[0]`; one capture shows several mode transitions.

Scope settings suggestion: 1–2 ms/div, normal trigger on `scope[0]`,
probe `scope` pins with a 1x probe / short ground lead.

**Quantitative results for the report:** quote the worst setup slack (WNS)
from `fpga/reports/top_*_timing_summary.rpt` (this gives the FPGA-domain
`f_max ≈ 1/(T_clk − WNS)`). Note in the report that this is the
place-and-route timing of the synthesised behavioural model — a different
(technology-independent) domain from the 180 nm SPICE `tpd,max` of Parts I–II.

## Troubleshooting

- **DRC UCIO-1 at bitstream** → pins not assigned yet; fill
  `xdc/boolean.xdc` (Step 1).
- **"Part not found" / unsupported part** → wrong package/speed grade in the
  part name; check the chip marking and re-run `create_project.tcl
  -tclargs <part>`.
- **No device in program.tcl** → wrong USB cable/port, or the board needs
  external power.
- **LEDs look like random noise** → expected: outputs toggle at ~763 Hz.
  Probe individual `scope[]` nets with the scope instead of watching LEDs.
- Both wrappers have no reset port on purpose; all control registers start
  from INIT values when the bitstream loads.
