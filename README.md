# CG3207 Assignment 4 - SJG-32
The SJG-32 is a 32-bit 100MHz RISC-V processor implemented on Verilog and VHDL. It runs on the Digilent Nexys-4, based on an AMD Artix 7 FPGA.  
It supports most basic instructions including M extension instructions.

In this repository is the entire hardware implementation of the SJG-32, compatible with Vivado 2023.2, as well as assembly code for testing
purposes and a recreation of the third level in Grid Masters' Vs. AI mode, the Tic-Tac-Toe game implemented on Verilog.

## Contributors
Sahej Agarwal  
Joel Chin  
George Miao

## Architecture
The SJG-32 uses a 5-stage pipelined process with implemented hazard hardware and branch prediction.  
All modules exist in their own separate Verilog files: `ALU`, `Decoder`, `Extend`, `PC_Logic`, `Shifter`, `MCycle` and `Hazard`.  
Registers are also provided in the `ProgramCounter` and `RegFile` files.  
The primary connections occur in `RV`, which connects all modules together. `Wrapper` is only used for testing purposes.

## Features
The following features were implemented as part of the assignments.

### Smaller MCycle Registers
The SJG-32's MCycle unit uses 32 bits for its multiplicand, multiplier and partial sum/adder registers.  
This reduces the hardware cost of the MCycle unit with the tradeoff of not supporting `MULH`, `REM` and `REMU` instructions.

### MCycle Early Termination
The SJG-32 terminates MCycle operations early if it sees that the remaining bits in the multiplier register are all zero,
preventing redundant operations.  
For an example with the operation to calculate the product of 13 and 3, early termination reduces the cycle counts by 30.  
The included index.html file is a HTML demonstration of this improvement.

### Hazard Hardware
Without hazard hardware, every program run on the SJG-32 would require five times the memory space due to `NOP` instructions.  
The Hazard unit implements hardware forwarding, stalling and flushing to handle RAW, Mem-to-Mem, Load-and-Use and Control Hazards natively.

### Branch Prediction
To prevent redundant flushing of correct instructions any time a branch is not taken, the SJG-32 uses a 2-bit branch predictor
and a branch history table. For any branch instruction, the table is indexed by the program counter to predict the branch decision.  
2 bits were used instead of 1 to prevent a single wrong guess from flipping a strong prediction.

### Supported RISC-V Instructions
Data Processing:  
`ADD`, `SUB`, `XOR`, `OR`, `AND`  
`ADDI`, `XORI`, `ORI`, `ANDI`  
`SLL`, `SRL`, `SRA`, `SLT`, `SLTU`
`SLLI`, `SRLI`, `SRAI`  
`LUI`, `AUIPC`  
`MUL`, `DIV`, `DIVU`

Memory Instructions:  
`LB`, `LH`, `LW`, `LBU`, `LHU`  
`SB`, `SH`, `SW`

Control Instructions:  
`BEQ`, `BNE`, `BLT`, `BGE`  
`BLTU`, `BGEU`  
`JAL`, `JALR`  
