# Master Folder

This folder contains the standalone verification environment for the AHB master module.

## Design File

- [Master.v](../Whole_system/src/Master.v) — main Verilog design file for the AHB master FSM, burst sequencing, address generation, and transfer control.

## Testbench

- `master_tb.sv` — SystemVerilog testbench used to validate the behavior of the master FSM, burst sequencing, address generation, and transfer control.

## Purpose

This section is intended for isolated testing of the master logic before integrating it into the full AHB system.
