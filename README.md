# Design and Performance Analysis of a PSO-Optimized ANFIS Vertical Handover and FBMC-OQAM Framework for Hybrid Underwater-to-Terrestrial Networks

**Batch:** T5-3 | **Department of Electronics and Communication Engineering, Aditya University**  
**Project Guide:** Dr. L. Narayana Allapate  

---

## Project Overview

This repository implements a cross-layer hybrid wireless communication system bridging underwater acoustic/optical networks and terrestrial 5G RF links. The architecture integrates **FBMC-OQAM** (PHYDYAS prototype filter) at the physical layer with a **PSO-tuned ANFIS** decision engine at the network layer to minimize Bit Error Rate (BER), Out-of-Band (OOB) spectral leakage, relay buoy energy consumption, and Ping-Pong handovers.

---

## Key Technical & Reviewer-Proofing Features

* **Physical Layer (6G Waveform):** FBMC-OQAM transceiver eliminating Cyclic Prefix (CP) overhead under underwater multipath fading and Doppler spread.
* **Network Layer (AI Handover):** Particle Swarm Optimization (PSO)-tuned Takagi-Sugeno ANFIS controller evaluating SNR, Water Depth, Turbidity, and Link Latency.
* **Real-Time Complexity Profiling:** Sub-millisecond handover decision execution (`tic/toc` < 1 ms) suitable for DSP/FPGA deployment.
* **Relay Buoy Energy Efficiency:** Energy-per-bit (Joules/bit) modeling demonstrating battery life extension via reduced Ping-Pong handovers.
* **Statistical & Empirical Validation:** 50-run Monte Carlo simulations calibrated with open-source **WATERMARK / ACommSet** sea-trial channel parameters.

---

## Repository Structure & Team Roles (Batch T5-3)

| Folder | Module Description | Assigned Owner |
| :--- | :--- | :--- |
| `01_Underwater_FBMC/` | Underwater channel modeling (Thorp's attenuation + Doppler), FBMC-OQAM transceiver & 50-run Monte Carlo validation | **Member 1 (Lead):** Pennada Veeravenkata Satya Srilakshmidurga (`24B11EC248`) |
| `02_Terrestrial_OFDM/` | Terrestrial 5G RF channel, conventional OFDM baseline & Relay Buoy Energy Efficiency (Joules/bit) | **Member 2:** Kakkala Lokesh Babu (`24B11EC125`) |
| `03_PSO_ANFIS_Handover/` | Channel dataset (*WATERMARK* calibrated), Takagi-Sugeno `.fis`, PSO training & `tic/toc` latency profiling | **Member 3:** Vittanala Bala Sirisha (`24B11EC326`) |
| `04_Integrated_Simulink/` | End-to-end Simulink architecture (`.slx`) & master integration script (`main.m`) | **Member 4:** Pasalapudi Adi Kesava (`24B11EC242`) |
| `05_Results_and_Paper/` | High-resolution 300-DPI comparative plots, review PPTs & SCI/Scopus journal manuscript | **All Team Members** |

---

## Standard Variable Handshake (Zero-Conflict Integration)

To ensure seamless integration across modules:

1. `01_Underwater_FBMC` and `02_Terrestrial_OFDM` export `SNR_dB`, `BER_FBMC`, `BER_OFDM`, and `Energy_J_bit` into `phy_results.mat`.
2. `03_PSO_ANFIS_Handover` loads `phy_results.mat` alongside depth/turbidity inputs and exports `Handover_Trigger`, `Modulation_Order`, and `Exec_Time_ms` into `handover_results.mat`.
3. `04_Integrated_Simulink/main.m` executes the unified pipeline and generates final benchmark plots.

---

## Software Requirements

* **MATLAB** (R2024a / R2026a)
* **Simulink**
* **Fuzzy Logic Toolbox** (`anfis`, Fuzzy Logic Designer)
* **Communications Toolbox** & **DSP System Toolbox**

---

## How to Clone & Run

1. Clone the repository:
   ```bash
   git clone https://github.com/lakshmi-pennada/Hybrid-Underwater-Terrestrial-FBMC-PSO-ANFIS.git
   ```
2. Open MATLAB and set the cloned repository folder as your **Current Working Directory**.
3. Run individual scripts inside `01`–`03`, or execute `04_Integrated_Simulink/main.m` for end-to-end results.
