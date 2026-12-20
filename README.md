# PLEXUS X86

### A Multistage Bare-Metal Bootloader with Hardware Diagnostics and 32-bit Protected Mode Execution

![Language](https://img.shields.io/badge/Language-x86_Assembly-blue?style=for-the-badge)
![Assembler](https://img.shields.io/badge/Assembler-NASM-orange?style=for-the-badge)
![Emulator](https://img.shields.io/badge/Emulator-QEMU-green?style=for-the-badge)
![Architecture](https://img.shields.io/badge/Architecture-x86-lightgrey?style=for-the-badge)
![Bootloader](https://img.shields.io/badge/Bootloader-Multistage-purple?style=for-the-badge)
![Status](https://img.shields.io/badge/Status-In_Development-yellow?style=for-the-badge)

## Introduction

PLEXUS X86 is a low-level systems programming project focused on understanding how a computer starts and interacts with its hardware before an operating system takes control.

The project implements a multistage bootloader using x86 Assembly. It begins execution directly from the BIOS boot process, loads a second stage, performs basic hardware diagnostics, provides a simple command-driven interface, and explores 32-bit protected-mode execution.

The primary objective is to understand the underlying mechanisms of computer systems, including CPU operations, memory access, BIOS interrupts, disk interaction and processor execution modes.

## Technologies Used

| Technology | Purpose |
|---|---|
| x86 Assembly | Low-level system programming |
| NASM | Assembly language assembler |
| QEMU | Hardware emulation and testing |
| BIOS Interrupts | Basic hardware interaction |
| x86 Architecture | Target processor architecture |

## Development Environment

- Operating System: Windows
- Code Editor: Visual Studio Code
- Assembler: NASM
- Emulator: QEMU
- Architecture: x86

## Booting Process

PLEXUS X86 follows a multistage booting approach.

1. The BIOS initializes the system and loads the boot sector into memory.
2. Stage 1 executes at the bootloader entry point.
3. Stage 1 uses BIOS disk services to load Stage 2.
4. Execution transfers to Stage 2.
5. Stage 2 initializes the boot environment and provides access to diagnostic functionality.

## Multistage Bootloader

**Stage 1 – `boot.asm`**

- Executes from the BIOS boot sector.
- Starts at memory address `0x7C00`.
- Preserves the BIOS boot drive identifier.
- Loads the second-stage bootloader.

**Stage 2 – `stage2.asm`**

- Loaded at memory address `0x7E00`.
- Preserves the boot drive information.
- Initializes the stack.
- Displays a successful stage-loading message.
- Provides the next stage of bootloader functionality.

## Memory and BIOS Interaction

The project uses BIOS interrupt services to communicate with hardware during the initial boot process.

- `INT 10h` – BIOS video services.
- `INT 13h` – Disk services.
- `INT 12h` – Conventional memory detection.
- `INT 16h` – Keyboard input services.

These services allow the bootloader to perform basic operations before transitioning towards more direct hardware control.

## Hardware Diagnostics

PLEXUS X86 includes basic hardware diagnostic commands.

| Command | Function | Implementation |
|---|---|---|
| `cpu` | Displays CPU vendor information | CPUID instruction |
| `mem` | Detects conventional memory | BIOS INT 12h |
| `disk` | Retrieves disk geometry information | BIOS INT 13h |
| `reboot` | Requests a system reboot | Keyboard controller |
| `pmode` | Displays protected-mode command output | Protected-mode module |

## User Interface

The project includes a basic text-based boot interface designed to make system initialization and diagnostic output easier to understand.

Features include:

- Colored text output.
- Boot status messages.
- Centered boot interface.
- Hardware diagnostic commands.
- Status indicators.

## Protected Mode

PLEXUS X86 explores the transition from traditional 16-bit real-mode execution towards 32-bit protected-mode execution.

Protected mode introduces capabilities such as memory segmentation and access to a larger address space.

The project includes a dedicated protected-mode module as part of its ongoing development.

## Project Structure

```text
plexus-x86/
│
├── boot.asm       # Stage 1 bootloader
├── stage2.asm     # Stage 2 bootloader
├── hardware.asm   # Hardware diagnostics
├── protected.asm  # Protected-mode module
├── ui.asm         # Text-based boot interface
│
└── README.md      # Project documentation
```

## Build and Run

### Requirements

- NASM
- QEMU

### Assemble the bootloader

```bash
nasm -f bin boot.asm -o boot.bin
```

### Run using QEMU

```bash
qemu-system-i386.exe -drive format=raw,file=boot.bin
```

## Screenshots

Screenshots of the boot interface, successful Stage 2 loading and hardware diagnostic output will be added here.

## Current Limitations

PLEXUS X86 is an early-stage systems programming project. Its current implementation focuses on bootloader development and basic hardware interaction.

It does not yet implement a complete operating system, filesystem, paging system or full interrupt handling infrastructure.

## Future Work

- Develop a C/C++ kernel.
- Implement a Global Descriptor Table (GDT).
- Expand protected-mode functionality.
- Implement an Interrupt Descriptor Table (IDT).
- Introduce paging and memory management.
- Add filesystem support.
- Explore x86 64-bit long mode.

## Learning Objectives

This project is an exploration of low-level systems programming, computer architecture and operating system fundamentals, with an emphasis on understanding what happens beneath the software interface.



## Screenshots

### 1. PLEXUS Main UI

![PLEXUS Main UI](plexus-main-ui.png)

### 2. Command Interface

![Command Interface](command-interface.png)

### 3. Hardware Diagnostic

![Hardware Diagnostic](hardware-diagnostics.jpeg)
