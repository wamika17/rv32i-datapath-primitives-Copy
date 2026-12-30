# RV32I Processor Design and Verification

A Verilog-based implementation of an RV32I processor, developed as part of a hands-on exploration of RISC-V architecture, RTL design, and digital hardware verification.

## Overview

This repository contains RTL implementations of fundamental processor building blocks and an integrated RV32I processor. The project covers datapath components, control logic, instruction execution, memory interfacing, and simulation-based verification.

## Architecture and Implementation

The project includes:

- **Datapath Components:** Adders, multiplexers, program counter, and immediate generator.
- **Control Logic:** Main control unit, ALU decoder, branch unit, and next-PC logic.
- **Execution and Memory:** ALU operations, load/store handling, register file, instruction memory, and data memory.
- **Processor Integration:** Integration of the processor datapath and control components into an RV32I core.

## Verification and Simulation

RTL modules and processor functionality are tested using Verilog testbenches and simulation tools.

Verification includes:
- Individual module-level testbenches.
- Control and datapath functionality checks.
- Processor-level execution tests.
- Register and memory result validation.

### Tools Used

- Verilog HDL
- Icarus Verilog
- GTKWave
- Verilator
- Yosys

## Repository Structure

```text
.
├── Verilog/
├── TBs/
├── Simulations/
├── RV32I-Processor/
│   ├── rtl/
│   │   ├── control/
│   │   └── core/
│   ├── testbenches/
│   │   ├── control/
│   │   └── core/
│   └── programs/
└── README.md
```

## Current Status

- Datapath building blocks implemented.
- Processor control modules implemented and tested.
- RV32I processor integration completed.
- Multiple instruction programs simulated.
- Self-checking processor testbench developed.

## Author

**Wamika Varada**  
Electronics and Communication Engineering  
Dayananda Sagar College of Engineering, Bengaluru

[GitHub Profile](https://github.com/wamika17)
