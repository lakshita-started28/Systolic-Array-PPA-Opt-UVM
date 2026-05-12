# Pipelined Systolic Array for AI Acceleration

## Overview
This project implements a synthesizable **4x4 Systolic Array** designed for high-throughput Matrix Multiplication in AI workloads. The architecture is optimized for the **SKY130 (130nm)** process and verified using industry-standard **UVM 1.2**.

## Technical Highlights
- **Architecture:** 2-stage Pipelined Processing Elements (PE).
- **Performance:** Optimized critical path allowing a target frequency of **400MHz** (2x increase over combinational baseline).
- **Verification:** UVM environment featuring constrained random stimulus and a latency-aware scoreboard.
- **AI Integration:** Netlist exported in **JSON format** to serve as a graph-dataset for GNN-based PPA (Power, Performance, Area) prediction models.

## PPA Comparison & Correlation
| Metric | SKY130 (Open Source) | Cadence PEX (Benchmarked) | Variance |
| :--- | :--- | :--- | :--- |
| Max Frequency | 400 MHz | 365 MHz | ~9% |
| Gate Count (PE) | 493 | 510 | ~3% |

## Verification Log (UVM 1.2)
The environment utilizes a **Temporal Scoreboard** to account for the 2-cycle pipeline latency. 
- **Tests Passed:** Constrained Random Tensor Operations.
- **Coverage:** Verified arithmetic corner cases and reset-to-operation transitions.

## How to Run
1. **RTL Synthesis:** Use Yosys with `synth_sky130`.
2. **Verification:** Load `testbench.sv` in any UVM-compliant simulator (Aldec/Questa) with UVM 1.2 enabled.
