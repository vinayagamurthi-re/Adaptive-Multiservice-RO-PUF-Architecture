# Adaptive Multi-Service Shared RO-PUF Architecture

A Verilog-based hardware security project exploring a shared Ring Oscillator Physical Unclonable Function (RO-PUF).

# RO-PUF Authentication

The current verified implementation focuses on RO-PUF response generation and authentication.

### Architecture Features

- 16 behavioral ring oscillator models
- 8 challenge-controlled RO pairs
- 3-bit challenge input
- 8-bit response generation
- Counter-based frequency measurement
- Adaptive threshold comparison (10% margin)
- Tie detection and near-equal response rejection
- Retry handling
- Golden-response comparison
- Hamming-distance calculation
- Authentication decision

## Verified Simulation Results

| Metric | Result |
|---|---|
| Golden response | `10100010` |
| Valid mask | `11110011` |
| Tie mask | `00001000` |
| Near-equal mask | `00000100` |
| Hamming distance | 0 |
| Regression | PASS |
| Authentication | PASS |

All eight challenge cases and the implemented regression tests passed.

## Simulation Evidence

The project includes simulation and lint evidence:

- [Final 10% margin regression report](results/regression_10percent.txt)
- [5% margin backup regression report](results/regression_5percent_backup.txt)
- [Final Verilator lint report](results/lint_final_cleanup.txt)
- [Simulation waveform](results/waveform.png)

- [Final regression report](results/regression_10percent.txt)
- [Simulation waveform](results/waveform.png)

## Project Files

- `ropuf.v` — RO-PUF RTL implementation
- `ropuf_tb.v` — Verification testbench
- `.gitignore` — Excludes generated simulation files

## Tools

- Verilog
- Icarus Verilog
- GTKWave
- WSL / Ubuntu
- OSS CAD Suite

## Run Simulation

Compile:

```bash
iverilog -g2012 -Wall -s tb_ro_puf_auth_top -o sim ropuf.v ropuf_tb.v
```

Run:

```bash
vvp sim
```

View waveform:

```bash
gtkwave ro_puf_auth_top.vcd
```

## Important Implementation Note

The ring oscillators are behavioral delay-based simulation models. The results verify the implemented measurement, comparison, retry, validity, and authentication logic under modeled conditions.

They do not establish physical uniqueness, silicon reliability, or fabricated FPGA/ASIC validation. Physical implementation requires technology-specific design and hardware measurements.

## Future Scope

The broader architecture aims to extend the shared entropy source toward cryptographic key generation and TRNG services. These remain future extensions unless separately implemented and verified.

## Contributors

Add project team members and public profile links here.

## License

Choose a license after confirming ownership and permission from the project team or institution.