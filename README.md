# AHB System Implementation

This project presents a complete Verilog-based design of an Advanced High-performance Bus (AHB) communication system. It models the interaction between a control unit, a master, a slave, and supporting decoder/multiplexer logic for single and burst transfers.


This repository is organized into two main sections:

1. `Master/` — contains the isolated master testbench used to verify the behavior of the AHB master module.
2. `Whole_system/` — contains the complete AHB system implementation, its source files, and the simulation/test scripts for the whole design.

In addition, the project includes [AHB_report.pdf](AHB_report.pdf), which contains the full design details, explanations, and obtained results.


## Project Goal

The main purpose of this implementation is to demonstrate how an AHB-style transaction system can be modeled in hardware description language, including:

- single transfers
- undefined-length INCR bursts
- WRAP bursts
- BUSY cycles during burst execution
- address increment and wrap-around behavior

## Whole-System Architecture

The full AHB system is integrated in [Whole_system/src/AHB_system.v](Whole_system/src/AHB_system.v). The architecture can be summarized as follows:

```mermaid
flowchart LR
    A[Start Program / Control Inputs] --> B[CU\nControl Unit]
    B --> C[Command Register File]
    C --> D[Command Decoder]
    D --> E[Master FSM]
    E --> F[AHB Slave]
    E --> G[Decoder_Slave]
    G --> H[MUX]
    F --> H
    H --> E

    E -->|HADDR, HWDATA, HWRITE, HSIZE, HBURST, HTRANS| F
    F -->|HRDATA, HREADYOUT, HRESP| H
    H -->|HRDATA, HREADY, HRESP| E
```

### Architecture Description

- `CU` receives the program start and data/interrupt requests, then drives the transaction control signals.
- `Command_Register_File` stores the command sequence to be executed.
- `Command_Decoder` translates the command into transfer properties such as burst enable, burst length, data size, and address.
- `Master` implements the AHB master FSM and generates address, control, and data bus signals.
- `AHB_Slave` responds to the transfer request and provides read data and handshake signals.
- `Decoder_Slave` selects the target slave block.
- `MUX` multiplexes the slave response signals back to the master.

## Design Features

- AHB master finite-state machine with `IDLE`, `NONSEQ`, `SEQ`, and `BUSY` states
- Burst decoding support for `HBURST` control signals
- INCR and WRAP burst behavior
- Address wrap boundary handling
- Burst completion control using the beat counter
- Slave response and data path integration
- Command-driven operation from the control and command-decoding blocks

## Repository Structure

```text
AHB/
├── README.md
├── AHB_report.pdf
├── Master/
│   └── master_tb.sv
└── Whole_system/
    ├── src/
    └── tb/
```

## Main Source Modules

- [Whole_system/src/AHB_system.v](Whole_system/src/AHB_system.v) — top-level whole-system AHB integration
- [Whole_system/src/Master.v](Whole_system/src/Master.v) — AHB master FSM and burst sequencing logic
- [Whole_system/src/CU.v](Whole_system/src/CU.v) — control unit coordinating the system
- [Whole_system/src/Decoder_command.v](Whole_system/src/Decoder_command.v) — command-to-transaction decoding
- [Whole_system/src/command_reg_file.v](Whole_system/src/command_reg_file.v) — command register file
- [Whole_system/src/Slave.v](Whole_system/src/Slave.v) — slave model for AHB transfers
- [Whole_system/src/Beat_counter.v](Whole_system/src/Beat_counter.v) — burst beat counter
- [Whole_system/src/Offset_decoder.v](Whole_system/src/Offset_decoder.v) — data-size to address offset conversion
- [Whole_system/src/Decoder_Slave.v](Whole_system/src/Decoder_Slave.v) — slave selection logic
- [Whole_system/src/MUX.v](Whole_system/src/MUX.v) — multiplexing of data and response lines
- [Whole_system/src/memory.v](Whole_system/src/memory.v) — memory model used by the slave block

## Simulation and Verification

The testbench and run scripts are provided in [Whole_system/tb](Whole_system/tb):

- `run.do`
- `run_single.do`
- `run_incr.do`
- `run_wrap.do`
- `run_busy.do`
- `run_undef.do`

Waveform files are available as well:

- `wave.do`
- `wave_single.do`
- `wave_incr.do`
- `wave_wrap.do`
- `wave_busy.do`
- `wave_undef.do`

## Example Simulation Flow

For the full system, use a ModelSim or QuestaSim-compatible flow:

```tcl
vlib work
vlog Whole_system/src/*.v Whole_system/tb/*.v
vsim -voptargs=+acc work.AHB_System_tb
run -all
```

For the isolated master testbench:

```tcl
vlib work
vlog Master.v Master/master_tb.sv
vsim -voptargs=+acc work.Master_tb
add wave *
run -all
```

## Notes

This project is intended for academic and educational hardware-design practice. It provides a practical example of how AHB-style master/slave communication, command decoding, and burst handling can be modeled and verified in Verilog.

## License

This project is provided for academic use.
