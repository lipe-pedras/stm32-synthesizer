# STM32 Digital Synthesizer

A modular digital music synthesizer for the **RedPill educational board** (UNIFEI), built on the STM32F103C8 (BluePill) microcontroller. Features a 17-button keyboard matrix, PWM audio synthesis, LCD display, and real-time control of octave, timbre, and pitch bend.

## Features

- **PWM Audio Synthesis** - Generate musical notes using Timer 3 PWM output
- **17-Button Keyboard Matrix** - Play 13 musical notes (C major scale + sharps/flats)
- **Real-time Controls**:
  - Octave switching (2 octaves)
  - Duty cycle adjustment (timbre control)
  - Potentiometer-based pitch bend
- **16x2 LCD Display** - Shows current octave and timbre settings
- **Debounced Input** - Stable button readings with software debouncing
- **Predefined Melodies** - Built-in "UP" melody playback

## Hardware Requirements

- **Board**: RedPill (UNIFEI educational board for BluePill STM32F103C8)
- **Microcontroller**: STM32F103C8T6 (ARM Cortex-M3, 72MHz)
- **Display**: HD44780-compatible 16x2 LCD (4-bit mode)
- **Audio Output**: Buzzer/speaker on TIM3_CH3 (PB0)
- **Input**: 
  - 17-button keyboard across GPIO ports A, B, C
  - Potentiometer connected to ADC1_CH9 (PB1)

## Project Structure

```
.
├── main.s       # System initialization and main control loop
├── config.s     # Hardware register addresses and constants
├── keyboard.s   # Button matrix scanning with debouncing
├── lcd.s        # LCD control and display functions
├── audio.s      # PWM audio synthesis and control
└── README.md    # This file
```

## Building

### Prerequisites
- Keil MDK-ARM or compatible ARM assembler toolchain
- STM32F1 device support pack

### Compilation
1. Open the project in Keil µVision
2. Select target device: STM32F103C8
3. Build the project (F7)
4. Flash to the RedPill board

## Usage

### Button Mapping
- **Bits 1-2**: Octave selection (0 or 1)
- **Bits 3-4**: Duty cycle adjustment (decrease/increase)
- **Bits 5-17**: Musical notes (13 notes total)
- **Bit 12**: Play "UP" melody

### Controls
- **Octave Buttons**: Switch between two octaves
- **Timbre Buttons**: Adjust PWM duty cycle (0-100% in 5% steps)
- **Potentiometer**: Real-time pitch bend between notes
- **Note Buttons**: Play individual musical notes

### LCD Display
The LCD shows:
```
OCT:X TIMBRE:XX%
```
- `X` - Current octave (0 or 1)
- `XX%` - Current duty cycle percentage

## Technical Details

### Audio Synthesis
- **Method**: PWM (Pulse Width Modulation) via Timer 3
- **Frequency Range**: Configurable via note table (261-494 Hz base octave)
- **Timer Configuration**: 1MHz timer clock, variable auto-reload for pitch
- **Pitch Bend**: Linear interpolation between adjacent notes

### Peripheral Usage
- **TIM3**: PWM audio generation (1MHz timer frequency)
- **TIM2**: Precision timing delays (50ms)
- **ADC1**: 12-bit analog input for pitch bend (scaled to 8-bit)
- **GPIO A/B/C**: Button matrix input and LCD control

## Educational Purpose

Developed as part of micro-controllers systems coursework at UNIFEI, demonstrating:
- ARM Cortex-M3 assembly programming
- Peripheral configuration (GPIO, Timers, ADC)
- Real-time audio synthesis techniques
- Modular firmware architecture
- Hardware-software integration on the RedPill educational platform

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Authors

- [@lipe-pedras](https://github.com/lipe-pedras)
- [@giovannafb](https://github.com/giovannafb)

Developed for the RedPill educational platform at UNIFEI (Universidade Federal de Itajubá).
