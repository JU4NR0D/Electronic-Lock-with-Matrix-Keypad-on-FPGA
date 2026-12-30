# Electronic Lock with Matrix Keypad on FPGA

A password-based electronic locking system implemented on a Cyclone IV FPGA, featuring a 4x4 matrix keypad interface, debounced key detection, shift-register password storage, FSM-based access control, and servo motor actuation — all described in Verilog.

![A hand types the password on the keypad and the servo turns](Imagenes/demo.gif)

## Overview

This project integrates multiple digital design concepts into a complete embedded system: keypad scanning, signal debouncing, finite state machine control, shift-register data handling, and PWM servo actuation. The system authenticates a 4-digit password entered via a 4x4 matrix keypad and unlocks a servo mechanism upon successful verification.

## System Architecture

### 4x4 Matrix Keypad Scanning

A matrix keypad arranges keys in rows and columns to minimize I/O pin usage. The scanning algorithm:

1. Drives one row low at a time
2. Reads all columns simultaneously
3. Identifies the pressed key from the row-column combination

The FPGA's 50 MHz clock is divided to ~1.5 kHz (50 MHz / 2¹⁵) for the keypad scan rate, matching the typical 1–2 kHz range required for clean mechanical debounce.

<img src="Imagenes/Teclado_Matricial.jpg" width="520" alt="Rows and columns of a 4x4 matrix keypad">

Each key is mapped to a 4-bit binary value:

| Key | Binary | Key | Binary |
|:---:|:---:|:---:|:---:|
| 0 | 0000 | 8 | 1000 |
| 1 | 0001 | 9 | 1001 |
| 2 | 0010 | A | 1010 |
| 3 | 0011 | B | 1011 |
| 4 | 0100 | C | 1100 |
| 5 | 0101 | D | 1101 |
| 6 | 0110 | # | 1110 |
| 7 | 0111 | * | 1111 |

### Password Storage with Shift Register

Instead of evaluating keys sequentially (which creates a timing side-channel vulnerability), the system uses a 16-bit shift register to store all four entered digits. The entire 4-digit sequence is compared against the stored password only after all digits have been entered, eliminating information leakage.

```
Input: 1 → 2 → 3 → 4
Register: 0001 0010 0011 0100
```

### Finite State Machine (FSM)

The FSM controls the system states:

- **IDLE**: waiting for user input
- **DATA_ENTRY**: accumulating digits in the shift register, with one LED per entered digit providing visual feedback
- **VERIFY**: comparing the 16-bit register against the stored password `{1, 2, 3, 4}`
- **UNLOCKED**: password correct — servo rotates, LEDs remain lit
- Pressing `*` resets the system back to IDLE/LOCKED state at any time

### Servo PWM Control

A standard servo requires a 20 ms period with a 1–2 ms pulse. The PWM module generates this signal independently and receives a control signal from the FSM to position the servo at 0° (locked) or 90° (unlocked).

## Hardware Setup

- **FPGA**: Cyclone IV (50 MHz internal clock)
- **Keypad**: 4x4 matrix membrane keypad
- **Servo**: Standard 5V servo motor
- **Power**: External regulated 5V supply for the servo (common ground with FPGA)
- **Monitoring**: Oscilloscope for signal verification

## Results

The system was verified to:

- Correctly detect all 16 keys with reliable debounce
- Store a 4-digit password in the shift register
- Authenticate successfully and actuate the servo upon correct password entry
- Reset and re-lock on `*` press
- Reject incorrect passwords (LEDs turn off, system returns to IDLE)

Full-resolution video: [password entry and unlock](Imagenes/Contrasena_teclado_servo.mp4).

## Key Learnings

- **Sequential validation creates security vulnerabilities**: validating each digit as it's entered allows timing-based side-channel attacks. A shift register with end-to-end comparison is more secure
- **Mechanical debounce is essential**: raw keypad contacts bounce for 5–20 ms; the 1.5 kHz scan rate provides natural debounce by requiring a stable reading across multiple scan cycles
- **Power separation is critical**: the servo's inrush current causes voltage drops that can disrupt FPGA logic. Using an independent 5V supply with common ground prevents instability
- **Oscilloscope verification catches hardware issues**: the servo's PWM signal was verified before and after code changes, preventing unnecessary debugging of correct logic

## Technologies Used

- **Verilog** (HDL)
- **Altera Cyclone IV EP4CE10** (FPGA)
- **Quartus Prime Lite** (synthesis and programming)
- **4x4 Matrix Keypad** (input device)
- **Standard Servo Motor** (actuator)
- **Oscilloscope** (signal verification)
