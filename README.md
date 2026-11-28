# Synchronous FIFO in Verilog

## About This Project

This project implements an 8-bit synchronous FIFO (First-In, First-Out) memory in Verilog. Reads and writes use the same clock, and the design provides `full`, `empty`, and `count` status outputs. It includes a self-checking-style simulation testbench that covers reset, normal reads and writes, simultaneous read/write, overflow, and underflow behavior.

## Features

- Parameterizable data width and FIFO depth
- Circular read and write pointers
- Active-low asynchronous reset
- Protection against reads when empty
- Protection against writes when full
- Correct occupancy update during simultaneous reads and writes
- VCD waveform generation for GTKWave or another waveform viewer

## Default Configuration

| Parameter | Default | Description |
|---|---:|---|
| `DATA_WIDTH` | 8 | Width of each stored value |
| `FIFO_DEPTH` | 16 | Number of FIFO entries |
| `ADDR_WIDTH` | 4 | Width of the read/write pointers |
| `COUNT_WIDTH` | 5 | Width of the occupancy counter |

## Ports

| Port | Direction | Width | Description |
|---|---|---:|---|
| `clk` | Input | 1 | Shared read/write clock |
| `reset_n` | Input | 1 | Active-low asynchronous reset |
| `wr_en` | Input | 1 | Write enable |
| `rd_en` | Input | 1 | Read enable |
| `data_in` | Input | 8 | Data to write |
| `data_out` | Output | 8 | Data returned by a read |
| `full` | Output | 1 | Asserted when the FIFO contains 16 entries |
| `empty` | Output | 1 | Asserted when the FIFO contains no entries |
| `count` | Output | 5 | Current number of stored entries |

## Behavior

- A write occurs only when `wr_en` is high and `full` is low.
- A read occurs only when `rd_en` is high and `empty` is low.
- Read and write operations are evaluated at the rising edge of `clk`.
- `count` increases after an accepted write, decreases after an accepted read, and remains unchanged when a read and write occur together.
- Asserting `reset_n = 0` resets the pointers, counter, and `data_out`.

## Project Structure

```text
rtl/sync_fifo.v          FIFO RTL implementation
tb/sync_fifo_tb.v        Empty placeholder testbench file
tb/tb_sync_fifo.v        Active simulation testbench
simulation/fifo_wave.vcd Generated waveform data
synthesis/               Reserved for synthesis outputs
fifo_sim                 Generated Icarus Verilog executable
```

## Simulate with Icarus Verilog

From the project root:

```sh
iverilog -o fifo_sim rtl/sync_fifo.v tb/tb_sync_fifo.v
vvp fifo_sim
```

The simulation prints reset, read, write, full, empty, and overflow/underflow checks to the terminal. It also creates `simulation/fifo_wave.vcd`.

View the waveform with GTKWave:

```sh
Vaporview simulation/fifo_wave.vcd
```

## Test Coverage

The testbench exercises:

1. Reset behavior
2. Writing three values
3. Reading three values
4. Read attempts while empty
5. Filling all 16 locations
6. Write attempts while full
7. Simultaneous read and write
8. Reading the remaining entries
# Synchronous-FIFO-Verilog
