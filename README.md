# VLSI Design Course Project (EC2.201) — Shanmuk (2025102056)

4-bit Dual-Polarity Carry Lookahead Adder, 8-bit SIMD-Reconfigurable Adder, and Spartan-7 FPGA Validation (180 nm CMOS / `SCN6M_DEEP.09.tech27`).

## Folder Structure

- `report/` — Final submission PDF (`Shanmuk_2025102056.pdf`) and `figures/` (38 figures synced 1-to-1 with the report).
- `magic/` — Magic 8.3.508 layouts (`.mag`), extractions (`.ext`), and raw SPICE netlists (`.spice`) for `part1_cla4/` and `part2_simd8/`.
- `spice/` — NGSPICE schematic & post-layout subcircuits and testbenches (`.cir`) for `part1_cla4/` and `part2_simd8/`.
- `part3_verilog/` — Behavioral Verilog RTL and testbenches (`cla4.v`, `tb_cla4.v`, `simd_adder8.v`, `tb_simd_adder8.v`).
- `fpga/` — Spartan-7 Boolean Board wrappers (`rtl/`), pin constraints (`xdc/`), and Vivado Tcl flow (`scripts/`).
- `results/` — Characterized simulation data (`.dat`) and summary JSON metrics.
- `tech/` — 180 nm BSIM3v3 model (`TSMC_180nm.txt`) and Magic technology file (`SCN6M_DEEP.09.tech27`).
- `_internal/` — Non-submission files (project handout, reference papers, report HTML/TeX sources, raw SVGs, automation scripts, and simulation logs).
