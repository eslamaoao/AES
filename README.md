# AES-128 — RTL Implementation & UVM Verification Environment

![RTL](https://img.shields.io/badge/RTL-Verilog-blue)
![Verification](https://img.shields.io/badge/Testbench-UVM%20%7C%20SystemVerilog-9cf)
![Golden Model](https://img.shields.io/badge/Golden%20Model-Python%20%7C%20PyCryptodome-yellow)
![Standard](https://img.shields.io/badge/Standard-NIST%20FIPS%20197-green)

A full hardware implementation of the **Advanced Encryption Standard (AES-128)** in Verilog, verified with a complete **UVM testbench** written in SystemVerilog. The RTL is entirely combinational — no clock or reset — and the scoreboard uses a **Python golden model** (PyCryptodome) invoked at runtime through `$system()` as the trusted reference.

---

## Repository Structure

```
AES/
│
├── RTL/
│   ├── AES_Encrypt.v          # Top-level: parameterized AES cipher (Nr=10, Nk=4, N=128)
│   ├── keyExpansion.v         # Key schedule — supports AES-128/192/256 (Nk=4/6/8)
│   ├── encryptRound.v         # Full encryption round (SubBytes→ShiftRows→MixColumns→AddRoundKey)
│   ├── decryptRound.v         # Full decryption round (InvShiftRows→InvSubBytes→AddRoundKey→InvMixColumns)
│   ├── subBytes.v             # SubBytes — 16 parallel S-Box lookups via generate
│   ├── inverseSubBytes.v      # InverseSubBytes — 16 parallel inverse S-Box lookups via generate
│   ├── sbox.v                 # AES S-Box — 256-entry combinational case statement
│   ├── inverseSbox.v          # AES Inverse S-Box — 256-entry combinational case statement
│   ├── shiftRows.v            # ShiftRows — pure wire rearrangement (cyclic left shifts)
│   ├── inverseShiftRows.v     # InverseShiftRows — pure wire rearrangement (cyclic right shifts)
│   ├── mixColumns.v           # MixColumns — GF(2⁸) multiply-by-2 and multiply-by-3
│   ├── inverseMixColumns.v    # InverseMixColumns — GF(2⁸) multiply by {09},{0b},{0d},{0e}
│   └── addRoundKey.v          # AddRoundKey — 128-bit XOR of state and round key
│
└── UVM/
    ├── pack1.sv               # Package — includes all UVM classes in dependency order
    ├── AES_tb.sv              # Top-level testbench — DUT instantiation + config_db setup
    ├── interface.sv           # Interface: in[127:0], key[127:0], out[127:0]
    ├── my_sequence_item.sv    # Transaction: rand in[127:0], rand key[127:0], out[127:0]
    ├── my_sequence.sv         # Sequence 1 — single randomized transaction
    ├── my_sequence_2.sv       # Sequence 2 — 100 repeated randomized transactions
    ├── my_sequencer.sv        # Standard UVM sequencer
    ├── my_driver.sv           # Drives in/key onto interface (10 ns per transaction)
    ├── my_monitor.sv          # Samples in/key/out every 10 ns → analysis port
    ├── my_scoreboard.sv       # Self-checking scoreboard via Python co-simulation
    ├── my_subscriber.sv       # Functional coverage (input + output covergroups)
    ├── my_agent.sv            # Active agent (driver + monitor + sequencer)
    ├── my_env.sv              # Environment (agent + scoreboard + subscriber)
    ├── my_test.sv             # UVM test — runs sequence_1 then sequence_2
    └── aes.py                 # Python golden model (PyCryptodome AES-ECB)
```

---

## RTL Architecture

The `AES_Encrypt` module is **fully combinational** and parameterized:

```verilog
module AES_Encrypt #(parameter N=128, parameter Nr=10, parameter Nk=4)
                    (in, key, out);
```

| Parameter | Default | Meaning |
|-----------|---------|---------|
| `N` | 128 | Plaintext/ciphertext width in bits |
| `Nr` | 10 | Number of rounds (10 for AES-128) |
| `Nk` | 4 | Key length in 32-bit words (4=128-bit, 6=192-bit, 8=256-bit) |

### Encryption Flow

```
plaintext (128-bit)
       │
       ▼
 ┌─────────────┐
 │ AddRoundKey │  ← Round Key 0 (from keyExpansion)
 └─────────────┘
       │
   ┌───┴────────────────────────────────────┐
   │  Rounds 1 – 9  (generate loop)         │
   │  ┌──────────┐ ┌──────────┐             │
   │  │ SubBytes │→│ShiftRows │→            │
   │  └──────────┘ └──────────┘             │
   │  ┌────────────┐ ┌────────────┐         │
   │  │ MixColumns │→│AddRoundKey │         │
   │  └────────────┘ └────────────┘         │
   └────────────────────────────────────────┘
       │
   ┌───┴───────────────────────────┐
   │  Round 10 (final — no MixColumns)      │
   │  ┌──────────┐ ┌──────────┐            │
   │  │ SubBytes │→│ShiftRows │→           │
   │  └──────────┘ └──────────┘            │
   │           ┌────────────┐              │
   │           │AddRoundKey │ ← Round Key 10│
   │           └────────────┘              │
   └────────────────────────────────────────┘
       │
       ▼
 ciphertext (128-bit)
```

### Module Descriptions

**`keyExpansion.v`** — Generates all `Nr+1` round keys from the original cipher key. Implements `RotWord`, `SubWord` (via the same S-Box LUT), and `Rcon` in a combinational `always@*` block. Parameterized to support AES-128, AES-192, and AES-256 (Nk = 4, 6, or 8).

**`encryptRound.v`** — A single full encryption round. Chains SubBytes → ShiftRows → MixColumns → AddRoundKey as combinational wires.

**`decryptRound.v`** — A single full decryption round. Chains InverseShiftRows → InverseSubBytes → AddRoundKey → InverseMixColumns. (Decryption modules are present in the RTL folder; a top-level `AES_Decrypt` module can be assembled using these building blocks.)

**`subBytes.v` / `inverseSubBytes.v`** — Apply S-Box / Inverse S-Box substitution to all 16 bytes of the state in parallel using a `generate` loop.

**`sbox.v` / `inverseSbox.v`** — 256-entry combinational lookup tables implemented as `case` statements, directly matching the NIST FIPS 197 substitution tables.

**`shiftRows.v`** — Row 0: no shift. Row 1: left shift by 1. Row 2: left shift by 2. Row 3: left shift by 3. Implemented entirely as `assign` wire connections.

**`inverseShiftRows.v`** — Row 0: no shift. Row 1: right shift by 1. Row 2: right shift by 2. Row 3: right shift by 3. Also purely wiring.

**`mixColumns.v`** — Multiplies each column of the state matrix in GF(2⁸). Uses `mb2` (×2: left-shift + conditional XOR with `8'h1b`) and `mb3` (×3: `mb2(x) XOR x`). Applied to all 4 columns via `generate`.

**`inverseMixColumns.v`** — Multiplies each column by the inverse MDS matrix. Implements `mb09` (×{09}), `mb0b` (×{0b}), `mb0d` (×{0d}), `mb0e` (×{0e}) using repeated GF(2⁸) doubling, applied to all 4 columns via `generate`.

**`addRoundKey.v`** — `assign out = key ^ data;` — a single 128-bit XOR.

---

## UVM Testbench Architecture

```
┌──────────────────────────────────────────────────────────────────┐
│                            my_test                               │
│  ┌──────────────────────────────────────────────────────────┐   │
│  │                          my_env                          │   │
│  │  ┌────────────────────────────┐  ┌────────────────────┐  │   │
│  │  │          my_agent          │  │   my_scoreboard    │  │   │
│  │  │  ┌──────────────────────┐  │  │                    │  │   │
│  │  │  │    my_sequencer      │  │  │  1. write key.txt  │  │   │
│  │  │  ├──────────────────────┤  │  │  2. $system(py)    │  │   │
│  │  │  │     my_driver        │  │  │  3. read output.txt│  │   │
│  │  │  ├──────────────────────┤  │  │  4. compare output │  │   │
│  │  │  │  my_monitor ─────────┼──┼──►                    │  │   │
│  │  │  └──────────────────────┘  │  └────────────────────┘  │   │
│  │  └────────────────────────────┘  ┌────────────────────┐  │   │
│  │                                  │   my_subscriber    │  │   │
│  │                                  │ input_cov covergrp │  │   │
│  │                                  │ output_cov covergrp│  │   │
│  │                                  └────────────────────┘  │   │
│  └──────────────────────────────────────────────────────────┘   │
└────────────────────────────┬─────────────────────────────────────┘
                             │ virtual interface intf
                  ┌──────────┴──────────┐
                  │     AES_Encrypt     │
                  │  in[127:0]          │
                  │  key[127:0]  ──►    │
                  │  out[127:0]         │
                  └─────────────────────┘
```

### Component Summary

| File | Class | Role |
|------|-------|------|
| `my_sequence_item.sv` | `my_sequence_item` | Transaction object: `rand in[127:0]`, `rand key[127:0]`, `out[127:0]` |
| `my_sequence.sv` | `my_sequence_1` | Single fully randomized transaction |
| `my_sequence_2.sv` | `my_sequence_2` | 100 randomized transactions in a `repeat` loop |
| `my_driver.sv` | `my_driver` | Gets item from sequencer → 10 ns delay → drives `in` and `key` to interface |
| `my_monitor.sv` | `my_monitor` | Samples `in`, `key`, `out` every 10 ns; broadcasts transaction via analysis port |
| `my_scoreboard.sv` | `my_scoreboard` | Calls Python golden model per transaction; compares actual vs expected `out` |
| `my_subscriber.sv` | `my_subscriber` | Samples `input_functional_coverage` and `output_functional_coverage` covergroups |
| `my_agent.sv` | `my_agent` | Active agent — bundles driver, monitor, sequencer; exposes analysis port |
| `my_env.sv` | `my_env` | Connects agent analysis port to both scoreboard and subscriber |
| `my_test.sv` | `my_test` | Runs `my_sequence_1` (1 tx) then `my_sequence_2` (100 tx) = **101 checks total** |
| `pack1.sv` | `pack1` | SystemVerilog package that `\`include`s all classes in correct dependency order |

---

## Scoreboard — Python Co-Simulation Bridge

For every transaction received, the scoreboard invokes a Python AES reference and compares:

```
my_scoreboard                              aes.py
─────────────────────────────────────────────────────────────
1. $fopen("key.txt", "w")
   $fdisplay → write in + key (hex)  ──►  key.txt
2. $system("python aes.py")          ──►  AES-ECB encrypt(in, key)
                                     ◄──  write ciphertext → output.txt
3. $fscanf("output.txt") → exp_out
4. exp_out == t.out ?
   ✔  "SUCCESS, OUT IS ... EXP OUT IS ..."
   ✘  "FAILURE, OUT IS ... EXP OUT IS ..."
```

`aes.py` uses **PyCryptodome** (`Crypto.Cipher.AES`) in ECB mode — the same algorithm specified in NIST FIPS 197 — so every DUT output is compared against the real standard, not a re-implementation.

---

## Functional Coverage (`my_subscriber`)

| Covergroup | Coverpoints |
|------------|-------------|
| `input_functional_coverage` | `in[127:0]` — 128-bit plaintext space |
| | `key[127:0]` — 128-bit key space |
| `output_functional_coverage` | `out[127:0]` — low-range output value bins (1–100) |

---

## Tools & Requirements

| Tool | Notes |
|------|-------|
| Simulator | QuestaSim / ModelSim / Synopsys VCS / Xcelium |
| HDL | Verilog-2001 (RTL), SystemVerilog IEEE 1800-2012 (UVM) |
| UVM Library | UVM 1.2 (bundled with most simulators) |
| Python | 3.x |
| PyCryptodome | `pip install pycryptodome` |

---

## Setup & How to Run

### 1 — Install the Python dependency

```bash
pip install pycryptodome
```

### 2 — Update file paths

The scoreboard and Python script use hardcoded Windows paths. Update both before simulating:

**`my_scoreboard.sv`**
```systemverilog
fd = $fopen("YOUR_PATH/key.txt", "w");
$system($sformatf("python YOUR_PATH/aes.py"));
fd = $fopen("YOUR_PATH/output.txt", "r");
```

**`aes.py`**
```python
key_file_path    = r"YOUR_PATH\key.txt"
output_file_path = r"YOUR_PATH\output.txt"
```

> **Tip:** Run `python aes.py` manually from the UVM directory first to confirm no Python errors before launching the simulator.

### 3 — Compile and simulate (QuestaSim)

```bash
# Compile RTL
vlog ../RTL/*.v

# Compile UVM testbench
vlog -sv +incdir+$UVM_HOME/src $UVM_HOME/src/uvm_pkg.sv pack1.sv AES_tb.sv

# Run simulation
vsim -c work.AES_tb +UVM_TESTNAME=my_test +UVM_VERBOSITY=UVM_MEDIUM \
     -do "run -all; quit"
```

### 4 — Compile and simulate (VCS)

```bash
vcs -sverilog -ntb_opts uvm-1.2 ../RTL/*.v pack1.sv AES_tb.sv -o simv
./simv +UVM_TESTNAME=my_test +UVM_VERBOSITY=UVM_MEDIUM
```

### 5 — Expected output

The scoreboard prints one line per transaction:

```
SUCCESS , OUT IS 3ad77bb40d7a3660a89ecaf32466ef97 and EXP OUT IS 3ad77bb40d7a3660a89ecaf32466ef97
```

`my_sequence_1` contributes **1** check; `my_sequence_2` contributes **100** checks. Total: **101 scoreboard checks** per run.

---

## Author

**Eslam Ashraf**  
Electronics & Communications Engineering — Benha University, Cairo, Egypt  
RTL Design · Digital IC Verification · UVM/SystemVerilog  

[![GitHub](https://img.shields.io/badge/GitHub-eslamaoao-181717?logo=github)](https://github.com/eslamaoao)
