# GN-hdl_axi4l_test

AXI4-Lite register module and assertion-based verification environment.

- Simulator: Questa Prime Lite
- Language: Verilog / SystemVerilog
- License: MIT

## Overview

GN-hdl_axi4l_test provides an AXI4-Lite based register module together with
a verification-oriented simulation environment.

This repository focuses on **protocol correctness and structural quality**
using SystemVerilog Assertions (SVA), rather than exhaustive functional testing.

It is intended as a reference design and verification sandbox for
AXI4-Lite slave implementations.

## Features
- AXI4-Lite slave register module
- Assertion-based AXI4-Lite protocol verification
- Property / assertion separated SVA design
- X/Z detection and handshake stability checks
- Optional bounded wait-cycle checking
- Minimal scenario-based testbench
- Reproducible simulation with clean build per run

## Design Policy
- AXI protocol violations must be detected automatically
- Assertions are treated as first-class verification assets
- Logs should be verbose and diagnostic-friendly
- Test scenarios are intentionally minimal and extensible
Functional coverage is expanded only when required.

## Directory Structure
```
.
├─ src/
│   ├─ gn_axi4l_test_reg_busif.v        # AXI4-Lite Bus interface module
│   ├─ gn_axi4l_test_reg_core.v         # AXI4-Lite core module 
│   └─ gn_axi4l_test_reg_wrap.v         # AXI4-Lite wrapper module
│
├─ sim/
│   ├─ dut.manifest            # DUT description / metadata
│   ├─ srclist.txt             # RTL source file list
│   ├─ mdllist.txt             # Model list for simulation
│   ├─ testlist.txt            # Default test scenarios
│   ├─ testlist_all.txt        # Extended test scenarios
│   │
│   ├─ board/
│   │   └─  board_top.sv       # Top-level simulation wrapper
│   │
│   ├─ scenario/
│   │   ├─ axi4l_reg_access_test.sv   # AXI4L Protocol test
│   │   ├─ sample_test.sv             # Basic read/write test
│   │   └─ tb_ref.svh                 # Common references and tasks
│   │
│   └─ sva/
│       ├─ ast_axi4l.sv       # AXI4-Lite assertions
│       ├─ ast_axi4l.svh      # Assertion properties
│       └─ ast_util.svh       # Assertion utilities
│
├─ LICENSE
└─ README.md
```

## Simulation Flow
Simulation is performed using a **Questa / ModelSim based environment**.
An external launcher script is assumed to:
1. Read file lists under `sim/`
2. Compile RTL and testbench components
3. Run simulation with `board_top` as the top module

## Pass / Fail Criteria
A simulation run is considered **FAILED** if any of the following occurs:
- AXI4-Lite assertion (SVA) violation
- Testbench reports mismatched data or response
- Simulator reports runtime errors

If none of the above occur, the simulation is considered **PASSED**.

## Notes
- Assertions are instantiated explicitly (not bound)
  to maximize tool compatibility.
- Reset and X-state handling are carefully guarded to
  avoid false assertion failures.
- This repository prioritizes **protocol safety and maintainability**
  over functional completeness.

## License
This project is licensed under the MIT License.
