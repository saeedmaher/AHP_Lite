# src Folder

This folder contains the RTL design files for the AHB system.

## File Architecture

```text
AHB System Source Files
│
├── AHB_system.v
│   └── Top-level integration of the complete AHB system
│
├── CU.v
│   └── Control Unit that drives command execution
│
├── Master.v
│   └── AHB Master FSM for request, burst, and address control
│
├── Slave.v
│   └── AHB Slave model responding to bus transactions
│
├── Decoder_command.v
│   └── Decodes command instructions into transaction properties
│
├── Decoder_Slave.v
│   └── Selects the target slave based on address
│
├── MUX.v
│   └── Multiplexes data and response lines from the slave side
│
├── Beat_counter.v
│   └── Counts burst beats and supports burst completion logic
│
├── Offset_decoder.v
│   └── Converts data-size selection into address increment value
│
└── memory.v
    └── Memory model used by the slave response path
```

## Purpose

This folder holds the actual hardware implementation used to build and simulate the complete AHB system.
