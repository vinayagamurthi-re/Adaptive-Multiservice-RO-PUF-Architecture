# Adaptive Multi-Service Shared RO-PUF Architecture

A Verilog-based Ring Oscillator Physical Unclonable Function (RO-PUF) architecture with challenge-based response generation, reliability checks, and authentication.

## 1. Project Overview

Physical Unclonable Functions (PUFs) use manufacturing variations in integrated circuits to generate device-specific responses. These responses can support hardware authentication and security applications.

This project explores an **Adaptive Multi-Service Shared PUF Architecture**, with Phase 1 focused on implementing and verifying a behavioral Ring Oscillator PUF (RO-PUF) and its authentication mechanism.

The architecture uses ring oscillator frequency comparisons to generate an 8-bit response based on a 3-bit challenge.

## 2. Project Objectives

- Design a behavioral Ring Oscillator PUF using Verilog.
- Implement challenge-controlled oscillator pair selection.
- Generate an 8-bit PUF response.
- Detect ties and near-equal frequency measurements.
- Implement a response validation and authentication mechanism.
- Verify repeatability, reset recovery, and rejection of incorrect responses.
- Evaluate the design using simulation and lint tools.

## 3. Architecture

### High-Level Architecture

```mermaid
flowchart TD
    A[3-bit Challenge] --> B[Challenge Decoder]
    B --> C[16 Ring Oscillator Models]
    C --> D[8 Oscillator Pairs]
    D --> E[Frequency Measurement]
    E --> F[Comparison and Decision Logic]
    F --> G[Tie and Near-Equal Detection]
    G --> H[8-bit Response Generation]
    H --> I[Response Validation]
    I --> J[Authentication Result]
```

### Main Design Blocks

| Block | Description |
|---|---|
| Ring Oscillator Models | Behavioral oscillator models with configurable delay |
| Challenge Decoder | Selects oscillator pairs based on the challenge |
| Frequency Measurement | Measures oscillator activity during the measurement window |
| Comparator | Compares the measured oscillator counts |
| Tie Detection | Identifies equal frequency measurements |
| Near-Equal Detection | Identifies measurements within the configured margin |
| Response Generator | Generates the 8-bit PUF response |
| Authenticator | Compares the generated response against the golden reference |

## 4. Design Specifications

| Parameter | Configuration |
|---|---|
| HDL | Verilog |
| Ring Oscillator Models | 16 |
| Oscillator Pairs | 8 |
| Challenge Width | 3 bits |
| Response Width | 8 bits |
| Measurement Cycles | 21 |
| Margin Percentage | 10% |
| Maximum Retries | 2 |
| Simulation Method | Behavioral RTL simulation |

## 5. Authentication Workflow

1. Apply a challenge to the RO-PUF architecture.
2. Select the corresponding oscillator pairs.
3. Measure the oscillator activity.
4. Compare the measured counts.
5. Identify ties and near-equal measurements.
6. Generate the PUF response and associated status masks.
7. Compare the generated response against the golden response.
8. Authenticate when the response and validation conditions match.

## 6. Verification and Test Scenarios

The testbench verifies the following:

| Test | Verification |
|---|---|
| Reset Test | Checks initial output and status signals |
| Repeatability | Checks consistency across repeated runs |
| Busy Protection | Checks rejection of additional start requests while busy |
| Reset Recovery | Checks operation after reset during an active run |
| Golden Response | Checks acceptance of the correct response |
| Bit-Flip Rejection | Checks rejection of incorrect responses |
| Mask Validation | Checks valid, tie, and near-equal masks |
| Clone Rejection | Checks rejection of an incorrect or blank response |

## 7. Final Verified Simulation Results

### Main Regression — 10% Margin

| Parameter | Verified Result |
|---|---|
| Golden Response | `10100010` |
| Generated Response | `10100010` |
| Valid Mask | `11110011` |
| Tie Mask | `00001000` |
| Near-Equal Mask | `00000100` |
| Hamming Distance | `0` |
| Challenge Mismatches | `0` |
| Test Failures | `0` |
| Early Authentication Flags | `0` |
| Overall Regression | PASS |

### Repeatability Results

| Metric | Result |
|---|---:|
| Accuracy | 100% |
| Repeatability | 100% |
| Authentication Efficiency | 100% |

### Additional Verification

- Correct golden response accepted.
- Incorrect responses rejected.
- One-bit, three-bit, and all-bit response modifications rejected.
- Incorrect validation masks rejected.
- Reset recovery verified.
- Busy protection verified.

## 8. Simulation Evidence

The following verification evidence is maintained in the `results/` directory.

| File | Description |
|---|---|
| `regression_10percent.txt` | Final 10% margin regression log |
| `regression_5percent_backup.txt` | Backup 5% margin regression log |
| `lint_final_cleanup.txt` | Final Verilator lint report |
| `waveform.png` | Simulation waveform screenshot |

### Evidence Links

- [Final 10% Margin Regression](results/regression_10percent.txt)
- [5% Margin Backup Regression](results/regression_5percent_backup.txt)
- [Final Verilator Lint Report](results/lint_final_cleanup.txt)
- [Simulation Waveform](results/waveform.png)

## 9. Tools and Technologies

- Verilog HDL
- Icarus Verilog
- Verilator
- GTKWave
- OSS CAD Suite
- Visual Studio Code
- Git and GitHub
- Ubuntu Linux

## 10. Project Limitations

This Phase 1 implementation uses behavioral ring oscillator models with simulation delays.

Therefore, the simulation demonstrates the RTL architecture and its verification behavior. It does not establish physical silicon PUF uniqueness, fabrication-dependent entropy, or measured hardware reliability.

FPGA/ASIC implementation, physical characterization, and hardware-based PUF evaluation are future work.

## 11. Future Enhancements

- Physical implementation and evaluation of the RO-PUF.
- Inter-device uniqueness and intra-device reliability analysis.
- PUF-based key generation.
- True random number generation (TRNG) integration.
- Shared multi-service PUF architecture.
- Hardware authentication and security evaluation.

## 12. Repository Structure

```text
Adaptive-Multiservice-RO-PUF-Architecture/
│
├── final_ro_puf_8bit.v
├── tb_ro_puf_auth_top.v
├── README.md
│
└── results/
    ├── regression_10percent.txt
    ├── regression_5percent_backup.txt
    ├── lint_final_cleanup.txt
    └── waveform.png
```

-----
Project Area: Digital VLSI Design | Hardware Security | Physical Unclonable Functions

----

*This repository documents Phase 1 of the Adaptive Multi-Service Shared RO-PUF Architecture.*