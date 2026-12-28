# Three-Floor Automated Elevator System

**McMaster University | Automation Technology Engineering | Fall 2026**
<img width="2160" height="2880" alt="image" src="https://github.com/user-attachments/assets/50d5ff6e-47a1-45eb-b279-3be395117627" />

## Project Overview

A functional three-floor elevator prototype developed using Verilog and a DE0-Nano FPGA. The system utilizes a finite state machine (FSM) to coordinate floor selection, motor direction, position detection and safety functionality.

## Key Features

- Automated three-floor selection.
- Bidirectional DC motor control using an H-bridge.
- Reed switches for floor position detection.
- 7-segment display for floor indication.
- Flashing destination floor indication during movement.
- Solid floor indication upon arrival.
- FPGA LEDs indicating motor direction.
- Emergency stop functionality using KEY1.
- Moore finite state machine architecture.

## System Operation

1. The user selects a destination floor.
2. The controller determines the required direction of travel.
3. The H-bridge drives the DC motor upward or downward.
4. The 7-segment display flashes the destination floor while the elevator is moving.
5. Reed switches detect the elevator's position.
6. Upon reaching the selected floor, the motor stops and the display remains solid.
7. The emergency stop button allows motor operation to be interrupted.

## Hardware Components

- DE0-Nano FPGA development board
- DC motor
- H-bridge motor driver
- Reed switches
- Pushbuttons
- 7-segment display
- LEDs
- External power supply
- Breadboard and wiring

## Software and Technologies

- Verilog HDL
- Intel Quartus Prime
- FPGA Programming
- Digital Logic Design
- Finite State Machine (FSM)
- Sensor and Actuator Integration

## Project Files

| File | Description |
| --- | --- |
| Elevator.v | Verilog source code and elevator control logic |
| Elevator.qpf | Quartus project file |

FPGA pin assignments are not included in this repository.

## Engineering Concepts

- Sequential digital logic
- Moore state machine design
- Embedded control systems
- Bidirectional motor control
- Position feedback
- Hardware and software integration
- Safety control logic
