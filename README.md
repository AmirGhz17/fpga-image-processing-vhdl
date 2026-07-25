# FPGA Image Processing — Grayscale & Brightness Control in VHDL

![VHDL](https://img.shields.io/badge/VHDL-IEEE%201076-blue?style=flat-square)
![Python](https://img.shields.io/badge/Python-3.x-green?style=flat-square)
![Vivado](https://img.shields.io/badge/Xilinx-Vivado-red?style=flat-square)
![License](https://img.shields.io/badge/License-MIT-yellow?style=flat-square)

A hardware image processing pipeline implemented in **VHDL** and simulated on **Xilinx Vivado**, capable of performing **grayscale conversion** and **brightness adjustment** on pixel data. A Python-based toolchain handles image-to-binary serialization and binary-to-image reconstruction, bridging the software and hardware domains.

---

## Table of Contents

- [Overview](#overview)
- [Pipeline Architecture](#pipeline-architecture)
- [Features](#features)
- [Project Structure](#project-structure)
- [VHDL Design Details](#vhdl-design-details)
- [Python Toolchain](#python-toolchain)
- [How to Run](#how-to-run)
- [Simulation Results](#simulation-results)
- [Tools & Technologies](#tools--technologies)
- [Report](#report)
- [Author](#author)

---

## Overview

This project implements a real-time pixel processing unit in VHDL that accepts 24-bit RGB pixel data (8 bits per channel) and applies one of two operations based on a mode selector:

- **Mode 0 — Grayscale:** Converts color pixels to grayscale using the luminance-weighted formula `Y = 0.30R + 0.59G + 0.11B`
- **Mode 1 — Brightness:** Increases pixel brightness by a configurable percentage using a lookup-based add value

The design is fully synchronous, clocked, and reset-safe. It was synthesized and simulated using **Xilinx Vivado** with behavioral testbench verification.

---

## Pipeline Architecture

```
┌─────────────┐     ┌──────────────┐     ┌──────────────────────┐     ┌─────────────┐
│  image.jpg  │────▶│  jpgtotxt.py │────▶│  output_binary.txt   │────▶│  Main_tb    │
│  (Source)   │     │  (Python)    │     │  (24-bit RGB binary) │     │  (VHDL TB)  │
└─────────────┘     └──────────────┘     └──────────────────────┘     └──────┬──────┘
                                                                              │
                                                                     ┌────────▼────────┐
                                                                     │   process_main  │
                                                                     │   (VHDL Core)   │
                                                                     │  ┌───────────┐  │
                                                                     │  │ Grayscale │  │ mode=0
                                                                     │  │ Brightness│  │ mode=1
                                                                     │  └───────────┘  │
                                                                     └────────┬────────┘
                                                                              │
                                          ┌───────────────────────┐  ┌───────▼──────┐
                                          │   output_image.jpg    │◀─│ txttojpg.py  │◀─ output_binarycopy.txt
                                          │   (Result)            │  │ (Python)     │
                                          └───────────────────────┘  └──────────────┘
```

---

## Features

- Synchronous clocked FSM with `Grayscale` and `Brightness` states
- Luminance-weighted grayscale: `Y = (R×30 + G×59 + B×11) / 100`
- Brightness boost via configurable `percent` input (10%–90% range mapping)
- Overflow protection: pixel values clamped to 255
- Active-high synchronous reset
- VHDL custom `pack` package with `string ↔ std_logic_vector` conversion utilities for file I/O in testbench
- Full behavioral simulation with file-based pixel I/O (read input, write processed output)
- Python scripts for image ↔ binary text conversion

---

## Project Structure

```
fpga-image-processing-vhdl/
│
├── code/                          # Python image processing toolchain
│   ├── image.jpg                  # Input test image
│   ├── output_image.jpg           # Reconstructed output image
│   ├── output_binary.txt          # Input pixel data (binary, 24-bit per line)
│   ├── output_binarycopy.txt      # Processed pixel data (output from VHDL sim)
│   ├── jpgtotxt.py                # Converts JPG → binary text (RGB 8-bit per channel)
│   └── txttojpg.py                # Converts binary text → JPG image
│
├── final/
│   └── final.srcs/
│       └── sources_1/
│           └── new/
│               ├── Main.vhd       # Top-level VHDL processing unit (process_main)
│               ├── Main_tb.vhd    # Testbench with file I/O simulation
│               └── Package.vhd    # VHDL utility package (string↔slv conversions)
│
├── Gozaresh CADS.pdf              # Full project report (Persian)
└── README.md
```

---

## VHDL Design Details

### `Main.vhd` — `process_main` Entity

| Port | Direction | Width | Description |
|------|-----------|-------|-------------|
| `clk` | in | 1-bit | System clock |
| `reset` | in | 1-bit | Active-high synchronous reset |
| `r_bin` | in | 8-bit | Red channel input |
| `g_bin` | in | 8-bit | Green channel input |
| `b_bin` | in | 8-bit | Blue channel input |
| `mode` | in | 1-bit | `0` = Grayscale, `1` = Brightness |
| `percent` | in | integer | Brightness level (0–100) |
| `processed_r` | out | 8-bit | Processed red channel |
| `processed_g` | out | 8-bit | Processed green channel |
| `processed_b` | out | 8-bit | Processed blue channel |

### Grayscale Formula
```
gray = (R × 30 + G × 59 + B × 11) / 100
```
This uses the standard ITU-R BT.601 luminance coefficients, matching human perception.

### Brightness Mapping

| `percent` Range | Added Value (decimal) |
|---|---|
| > 90 | 48 |
| > 80 | 31 |
| > 70 | 28 |
| > 60 | 16 |
| > 50 | 15 |
| > 40 | 14 |
| > 30 | 12 |
| > 20 | 8 |
| > 10 | 1 |

### `Package.vhd`
Provides two utility functions used in the testbench for file I/O:
- `string_to_stdlogicvector(s)` — Converts a binary string to `std_logic_vector`
- `stdlogicvector_to_string(v)` — Converts a `std_logic_vector` back to string for file writing

### `Main_tb.vhd` — Testbench
- Reads pixel data line-by-line from `output_binary.txt`
- Drives the DUT with each pixel on every clock edge
- Writes processed pixel output to `output_binarycopy.txt`
- Supports both Grayscale and Brightness modes (switchable via comments)
- Clock period: **10 ns** (100 MHz)

---

## Python Toolchain

### `jpgtotxt.py`
Converts a JPEG image to a binary text file where each line contains 24 bits of RGB data (8 bits per channel, no separators).

```bash
python jpgtotxt.py
# Input:  code/image.jpg
# Output: code/output_binary.txt
```

**Example output line:**
```
111111001010101001001101
# R=252, G=170, B=77
```

### `txttojpg.py`
Reconstructs a JPEG image from a binary text file produced by the VHDL simulation output.

```bash
python txttojpg.py
# Input:  output_binarycopy.txt
# Output: output_image.jpg
```

---

## How to Run

### Step 1 — Convert Image to Binary
```bash
cd code
python jpgtotxt.py
```
This produces `output_binary.txt` with one 24-bit pixel per line.

### Step 2 — Run VHDL Simulation in Vivado
1. Open `final/` project in **Xilinx Vivado**
2. Set the file paths in `Main_tb.vhd` to match your local paths for `output_binary.txt` and `output_binarycopy.txt`
3. Select simulation mode:
   - For **Grayscale**: uncomment the grayscale block, set `mode <= '0'`
   - For **Brightness**: uncomment the brightness block, set `mode <= '1'` and choose a `percent` value
4. Run behavioral simulation — the testbench will read pixels, process them, and write results
5. Processed output will be saved to `output_binarycopy.txt`

### Step 3 — Reconstruct Output Image
```bash
cd code
python txttojpg.py
```
This produces `output_image.jpg` — the processed result.

### Dependencies
```bash
pip install pillow numpy
```

---

## Simulation Results

The design was successfully simulated in Xilinx Vivado XSim. Both modes were verified:

- **Grayscale mode** correctly converts color pixels to their luminance-equivalent grayscale values
- **Brightness mode** adds a controlled offset to all channels with proper 8-bit saturation (clamped at 255)

Visual verification was performed by reconstructing the output image via `txttojpg.py` and comparing with the original.

---

## Tools & Technologies

| Tool / Technology | Purpose |
|---|---|
| VHDL (IEEE 1076) | Hardware description & digital design |
| Xilinx Vivado | Synthesis, simulation, and implementation |
| XSim | Behavioral simulation |
| Python 3.x | Image serialization / reconstruction |
| Pillow (PIL) | Image I/O in Python |
| NumPy | Array manipulation for image reconstruction |

---

## Report

A full project report (in Persian) covering design decisions, simulation waveforms, and analysis is available:

📄 [`Gozaresh CADS.pdf`](./Gozaresh%20CADS.pdf)

---

## Author

**AmirReza**
Computer Architecture & Digital Systems (CADS) Course Project
B.Sc. — Computer Engineering

---

> This project demonstrates a hardware-software co-design approach: Python scripts bridge the gap between real-world image data and the VHDL hardware simulation environment, enabling full end-to-end verification of the image processing pipeline.
