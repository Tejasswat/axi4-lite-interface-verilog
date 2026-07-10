# AXI4-Lite Interface in Verilog

A synthesizable implementation of the **AXI4-Lite protocol** in Verilog, featuring independent master and subordinate modules, parameterized memory, support for read/write transactions, byte strobes (`WSTRB`), protection signals (`AWPROT`/`ARPROT`), response handling (`BRESP`/`RRESP`), and a comprehensive testbench.

---

## Features

- AXI4-Lite Master implementation
- AXI4-Lite Subordinate implementation
- Independent Read and Write channels
- Parameterized memory depth
- Support for:
  - Read transactions
  - Write transactions
  - Concurrent read and write operations
- Proper VALID/READY handshake implementation
- Byte-enable support using `WSTRB`
- Protection signal support (`AWPROT`, `ARPROT`)
- Write response (`BRESP`) support
- Read response (`RRESP`) support
- Self-checking testbench
- Vivado simulation waveforms

---

## Project Structure

```
axi4-lite-interface-verilog/
│
├── rtl/
│   ├── axi_master.v
│   ├── axi_subordinate.v
│   └── axi_top.v
│
├── tb/
│   └── tb.v
│
├── docs/
│   ├── Schematic.png
│   ├── Waveform 1.png
│   └── Waveform 2.png
│
└── README.md
```

---

## AXI4-Lite Channels

| Channel | Purpose |
|----------|---------|
| AW | Write Address |
| W | Write Data |
| B | Write Response |
| AR | Read Address |
| R | Read Data |

Every transfer follows the AXI VALID/READY handshake protocol.

A transfer occurs only when:

```
VALID = 1
READY = 1
```

---

## Design Overview

### AXI Master

The master controls all AXI transactions using separate finite state machines for read and write operations.

#### Write FSM

```
MW_IDLE
    │
    ▼
MW_ADDR
    │
    ▼
MW_DATA
    │
    ▼
MW_RESP
    │
    └────────► MW_IDLE
```

#### Read FSM

```
MR_IDLE
    │
    ▼
MR_ADDR
    │
    ▼
MR_DATA
    │
    └────────► MR_IDLE
```

The master supports:

- Write Address Channel
- Write Data Channel
- Write Response Channel
- Read Address Channel
- Read Data Channel

---

### AXI Subordinate

The subordinate contains a parameterized memory array and independently handles:

- Write Address Channel
- Write Data Channel
- Write Response Channel
- Read Address Channel
- Read Data Channel

Features include:

- Parameterized memory depth
- Byte-wise writes using `WSTRB`
- Address validation
- AXI response generation
- Independent read/write operation

---

## Simulation

The supplied testbench verifies:

- Single write transaction
- Single read transaction
- Simultaneous read and write transactions
- Invalid address transactions
- AXI response generation
- VALID/READY handshakes

---

## Simulation Results

### Block Diagram

<p align="center">
<img src="docs/Schematic.png" width="700">
</p>

---

### Waveform 1

Demonstrates a complete AXI4-Lite write transaction followed by a read transaction.

<p align="center">
<img src="docs/Waveform%201.png">
</p>

---

### Waveform 2

Demonstrates concurrent read/write transactions and memory updates.

<p align="center">
<img src="docs/Waveform%202.png">
</p>

---

## Supported AXI4-Lite Signals

### Write Address Channel

- AWADDR
- AWVALID
- AWREADY
- AWPROT

### Write Data Channel

- WDATA
- WVALID
- WREADY
- WSTRB

### Write Response Channel

- BRESP
- BVALID
- BREADY

### Read Address Channel

- ARADDR
- ARVALID
- ARREADY
- ARPROT

### Read Data Channel

- RDATA
- RRESP
- RVALID
- RREADY

---

## Tools Used

- Verilog HDL
- Xilinx Vivado
- Vivado Simulator

---

## Future Improvements

Possible enhancements include:

- Full AXI4 burst transactions
- Multiple outstanding transactions
- AXI Interconnect
- Multiple masters and subordinates
- Additional protocol assertions
- UVM-based verification

---

## License

This project is intended for educational and learning purposes.