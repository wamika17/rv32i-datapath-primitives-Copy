# RV32I Datapath Primitives

A hands-on implementation of fundamental datapath components of a 32-bit RISC-V processor using Verilog HDL.

This repository documents my learning and implementation journey through RTL design, combinational logic, sequential circuits, and functional verification as part of the RISE Fellowship – Cohort 3.

## Project Overview

The project focuses on designing and verifying individual hardware components required in a basic RV32I processor datapath.

### Modules Implemented

| Module | Description |
|---|---|
| Adder | 32-bit combinational adder |
| ALU | Arithmetic and logical operations |
| MUX2 | Parameterised 2-input multiplexer |
| MUX4 | Parameterised 4-input multiplexer |
| PC Register | 32-bit program counter register |
| Register File | 32 × 32-bit register file with two read ports |
| Immediate Generator | Extraction and sign extension of RISC-V immediate formats |
| Instruction Memory | Read-only instruction memory |
| Data Memory | Byte-enabled data memory |

## Tools and Technologies

- Verilog HDL
- Icarus Verilog – RTL compilation and simulation
- GTKWave – waveform analysis
- Visual Studio Code – development environment

## Verification Approach

Each module is accompanied by a testbench to verify its functionality.

Verification includes:
- Directed test vectors
- Boundary-value testing
- Combinational and sequential behaviour
- Byte-enabled memory operations
- Simulation output analysis
- Waveform inspection using GTKWave

## Repository Structure

- `rtl/` – Verilog hardware descriptions
- `testbenches/` – Module-specific testbenches
- `waveforms/` – Simulation waveform screenshots
- `simulations/` – Simulation evidence
- `documentation/` – Design explanations and learning notes
- `programs/` – Instruction memory test programs

## Learning Outcomes

Through this implementation, I explored:

- Combinational and sequential RTL design
- Arithmetic and logical operations in hardware
- Parameterised Verilog modules
- Register file architecture
- RISC-V instruction formats and immediate generation
- Memory addressing and byte-enable logic
- Testbench development and waveform-based debugging

## Future Scope

This repository serves as a foundation for exploring a complete RV32I processor datapath, including instruction decoding, control logic, and processor integration.

---

**Learning by designing, simulating, debugging, and understanding digital hardware.**
