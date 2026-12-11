# 8-bit Arithmetic & Logic Unit (ALU) - FPGA Lab 2

Structural VHDL implementation of an 8-bit Arithmetic & Logic Unit (ALU) for the Digital Systems Design on FPGAs course (Lab 2), synthesized and analyzed on an Intel MAX 10 (`10M50DAF484C7G`, Terasic DE10-Lite) using Intel Quartus Prime Lite 24.1.

## Overview

The ALU takes two 8-bit operands (`ac` and `db`) and a 7-bit control bus (`alus(7 downto 1)`) to perform 10 arithmetic and logic operations, producing an 8-bit result (`dout`).

To measure realistic register-to-register timing without I/O pad delays distorting the results, the design includes a synchronous wrapper (`alu_timing_top`) that registers all inputs (`ac`, `db`, `alus`) and outputs (`dout`) on the rising edge of the 50 MHz clock (`PIN_P11`) and assigns `ac`, `db`, `alus`, and `dout` as virtual pins.

## Module Hierarchy

```text
alu_timing_top (alu_timing_top.vhd)   - Register wrapper for timing analysis (virtual pins)
└── alu_i : alu (alu.vhd)             - Top-level 8-bit ALU
    ├── u_mux_ac    : mux2 (mux2.vhd)       - Selects 0 or ac for adder input A
    ├── u_mux_db    : mux4 (mux4.vhd)       - Selects 0, db, not db, or 0 for adder input B
    ├── u_adder     : adder8bit (adder8bit.vhd)
    │   └── fa[0..7]: adder1bit (adder1bit.vhd) - 8-bit Ripple Carry Adder
    ├── u_mux_logic : mux4 (mux4.vhd)       - Selects AND, OR, XOR, or NOT
    └── u_mux_out   : mux2 (mux2.vhd)       - Selects arithmetic or logic unit output
```

All component declarations are grouped in the `alulib` package (`alulib.vhd`).

## Operations Table (`ALUS[7..1]`)

`alus(7)` selects between the arithmetic unit (`0`) and the logic unit (`1`).

| Operation | `ALUS[7..1]` | `alus(7)` | `alus(6..5)` | `alus(4)` (`cin`) | `alus(3..2)` | `alus(1)` | Result (`dout`) |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :--- |
| **CLAC** | `0xx0000` | `0` | `xx` | `0` | `00` | `0` | `0` (`0x00`) |
| **INAC** | `0xx1001` | `0` | `xx` | `1` | `00` | `1` | `ac + 1` |
| **MOVR** | `0xx0100` | `0` | `xx` | `0` | `10` | `0` | `db` |
| **LDAC** | `0xx0100` | `0` | `xx` | `0` | `10` | `0` | `db` |
| **ADD** | `0xx0101` | `0` | `xx` | `0` | `10` | `1` | `ac + db` |
| **SUB** | `0xx1011` | `0` | `xx` | `1` | `01` | `1` | `ac - db` (`ac + not db + 1`) |
| **AND** | `100xxxx` | `1` | `00` | `x` | `xx` | `x` | `ac and db` |
| **OR** | `110xxxx` | `1` | `10` | `x` | `xx` | `x` | `ac or db` |
| **XOR** | `101xxxx` | `1` | `01` | `x` | `xx` | `x` | `ac xor db` |
| **NOT** | `111xxxx` | `1` | `11` | `x` | `xx` | `x` | `not ac` |

Note: In `alu.vhd`, `sel_arith <= alus(2) & alus(3)` and `sel_logic <= alus(5) & alus(6)`, so the bit order in `ALUS[7..1]` reflects those slice assignments.

## Hardware & Timing Summary

Results from Intel Quartus Prime Lite 24.1 (Target: `10M50DAF484C7G`, Timing Model: Slow 1200mV 85C, Clock Constraint: 50 MHz / 20.000 ns on `PIN_P11` via `alu_timing_top.sdc`):

| Metric | Value |
| :--- | :--- |
| **Total Logic Elements (with wrapper)** | 41 / 49,760 (< 1%) |
| **Total Registers (wrapper)** | 31 |
| **Physical Pins / Virtual Pins** | 1 (`clk`) / 31 |
| **ALU Only (`alu_i`) Logic Elements** | 39 LEs (15 LEs for `adder8bit`, 24 LEs for muxes & logic), 0 Registers |
| **Fmax (Slow 1200mV 85C)** | 112.56 MHz |
| **Setup Slack** | 11.116 ns (End Point TNS: 0.000 ns) |
| **Critical Path** | `alus_r[3]` -> `dout[7]~reg0` |
| **Critical Path Details** | 10 logic levels, 8.808 ns data path delay (61% routing IC, 36% cell delay, 2% uTco) |

## Screenshots

- [RTL Viewer - ALU](docs/images/rtl-alu.png)
- [RTL Viewer - 8-bit Ripple Carry Adder](docs/images/rtl-adder8bit.png)
- [Technology Map Viewer - 1-bit Full Adder](docs/images/techmap-adder1bit.png)
- [Fitter Summary](docs/images/fitter-summary.png)
- [Fitter Resource Utilization by Entity](docs/images/fitter-resource-utilization.png)
- [Timing Analyzer - Fmax Summary](docs/images/timing-fmax.png)
- [Timing Analyzer - Setup Slack Summary](docs/images/timing-setup-summary.png)
- [Timing Analyzer - Critical Path Summary](docs/images/timing-critical-path-summary.png)
- [Timing Analyzer - Critical Path Data Arrival](docs/images/timing-critical-path-data.png)
- [Timing Analyzer - Critical Path Statistics](docs/images/timing-critical-path-stats.png)

## How to Open and Compile in Quartus

1. Clone the repository:
   ```powershell
   git clone https://github.com/johnfovakis/fpga-lab2-alu.git
   cd fpga-lab2-alu
   ```
2. Open `Lab2_ALU.qpf` in **Intel Quartus Prime Lite 24.1** (or newer).
3. Run **Processing -> Start Compilation** (or press `Ctrl+L`) to run Analysis & Synthesis, Fitter, Assembler, and Timing Analyzer.
4. To inspect timing results, open **Tools -> Timing Analyzer**, run `Read SDC File` and `Update Timing Netlist`, then run `Report Fmax Summary` and `Report Setup Summary`.

## License

This project is licensed under the GNU General Public License v3.0. See the [LICENSE](LICENSE) file for details.
