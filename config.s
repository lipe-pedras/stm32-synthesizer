; =============================================================================
; config.s
; Hardware Register Addresses and Constants Configuration
; =============================================================================
; This file contains all memory-mapped peripheral register addresses,
; GPIO definitions, timer configurations, and musical note frequencies
; for the STM32F103 microcontroller.
; =============================================================================

; -----------------------------------------------------------------------------
; Clock Control Registers (RCC - Reset and Clock Control)
; -----------------------------------------------------------------------------
RCC_APB2ENR EQU 0x40021000+0x18  ; APB2 peripheral clock enable register
RCC_APB1ENR EQU 0x40021000+0x1C  ; APB1 peripheral clock enable register

; -----------------------------------------------------------------------------
; Alternate Function I/O (AFIO) Configuration
; -----------------------------------------------------------------------------
JTAG_GPIO   EQU 0x02000000        ; Remap JTAG pins to GPIO functionality
AFIO_MAPR   EQU 0x40010000+0x04   ; AFIO remap and debug I/O configuration register

; -----------------------------------------------------------------------------
; GPIO Port B Registers
; -----------------------------------------------------------------------------
GPIOB_CRL   EQU 0x40010C00        ; Port B configuration register low (pins 0-7)
GPIOB_CRH   EQU 0x40010C00+0x04   ; Port B configuration register high (pins 8-15)
GPIOB_IDR   EQU 0x40010C00+0x08   ; Port B input data register
GPIOB_ODR   EQU 0x40010C00+0x0C   ; Port B output data register
GPIOB_BSRR  EQU 0X40010C00+0x10   ; Port B bit set/reset register
GPIOB_BRR   EQU 0x40010C00+0x14   ; Port B bit reset register

; -----------------------------------------------------------------------------
; GPIO Port A Registers
; -----------------------------------------------------------------------------
GPIOA_CRL   EQU 0x40010800        ; Port A configuration register low (pins 0-7)
GPIOA_CRH   EQU 0x40010800+0x04   ; Port A configuration register high (pins 8-15)
GPIOA_IDR   EQU 0x40010800+0x08   ; Port A input data register
GPIOA_ODR   EQU 0x40010800+0x0C   ; Port A output data register
GPIOA_BSRR  EQU 0x40010800+0x10   ; Port A bit set/reset register
GPIOA_BRR   EQU 0x40010800+0x14   ; Port A bit reset register

; -----------------------------------------------------------------------------
; GPIO Port C Registers
; -----------------------------------------------------------------------------
GPIOC_CRL   EQU 0x40011000        ; Port C configuration register low (pins 0-7)
GPIOC_CRH   EQU 0x40011000+0x04   ; Port C configuration register high (pins 8-15)
GPIOC_IDR   EQU 0x40011000+0x08   ; Port C input data register
GPIOC_ODR   EQU 0x40011000+0x0C   ; Port C output data register
GPIOC_BSRR  EQU 0x40011000+0x10   ; Port C bit set/reset register
GPIOC_BRR   EQU 0x40011000+0x14   ; Port C bit reset register

; -----------------------------------------------------------------------------
; Timer 3 (TIM3) Registers - Used for PWM audio output
; -----------------------------------------------------------------------------
TIM3_CR1    EQU 0x40000400+0x00   ; TIM3 control register 1
TIM3_CR2    EQU 0x40000400+0x04   ; TIM3 control register 2
TIM3_SR     EQU 0x40000400+0x10   ; TIM3 status register
TIM3_EGR    EQU 0x40000400+0x14   ; TIM3 event generation register
TIM3_CCMR1  EQU 0x40000400+0x18   ; TIM3 capture/compare mode register 1
TIM3_CCMR2  EQU 0x40000400+0x1C   ; TIM3 capture/compare mode register 2
TIM3_CCER   EQU 0x40000400+0x20   ; TIM3 capture/compare enable register
TIM3_CNT    EQU 0x40000400+0x24   ; TIM3 counter register
TIM3_PSC    EQU 0x40000400+0x28   ; TIM3 prescaler register
TIM3_ARR    EQU 0x40000400+0x2C   ; TIM3 auto-reload register
TIM3_CCR1   EQU 0x40000400+0x34   ; TIM3 capture/compare register 1
TIM3_CCR2   EQU 0x40000400+0x38   ; TIM3 capture/compare register 2
TIM3_CCR3   EQU 0x40000400+0x3C   ; TIM3 capture/compare register 3 (PWM output)
TIM3_CCR4   EQU 0x40000400+0x40   ; TIM3 capture/compare register 4

; -----------------------------------------------------------------------------
; Timer 2 (TIM2) Registers - Used for timing delays
; -----------------------------------------------------------------------------
TIM2_CR1    EQU 0x40000000+0x00   ; TIM2 control register 1
TIM2_CR2    EQU 0x40000000+0x04   ; TIM2 control register 2
TIM2_SR     EQU 0x40000000+0x10   ; TIM2 status register
TIM2_EGR    EQU 0x40000000+0x14   ; TIM2 event generation register
TIM2_CCMR1  EQU 0x40000000+0x18   ; TIM2 capture/compare mode register 1
TIM2_CCMR2  EQU 0x40000000+0x1C   ; TIM2 capture/compare mode register 2
TIM2_CCER   EQU 0x40000000+0x20   ; TIM2 capture/compare enable register
TIM2_CNT    EQU 0x40000000+0x24   ; TIM2 counter register
TIM2_PSC    EQU 0x40000000+0x28   ; TIM2 prescaler register
TIM2_ARR    EQU 0x40000000+0x2C   ; TIM2 auto-reload register
TIM2_CCR1   EQU 0x40000000+0x34   ; TIM2 capture/compare register 1
TIM2_CCR2   EQU 0x40000000+0x38   ; TIM2 capture/compare register 2
TIM2_CCR3   EQU 0x40000000+0x3C   ; TIM2 capture/compare register 3
TIM2_CCR4   EQU 0x40000000+0x40   ; TIM2 capture/compare register 4

; -----------------------------------------------------------------------------
; ADC1 Registers - Analog-to-Digital Converter for potentiometer
; -----------------------------------------------------------------------------
ADC1_SR     EQU 0x40012400+0x00   ; ADC1 status register
ADC1_CR2    EQU 0x40012400+0x08   ; ADC1 control register 2
ADC1_SMPR2  EQU 0x40012400+0x10   ; ADC1 sample time register 2
ADC1_SQR3   EQU 0x40012400+0x34   ; ADC1 regular sequence register 3
ADC1_DR     EQU 0x40012400+0x4C   ; ADC1 data register

; -----------------------------------------------------------------------------
; Musical Note Frequencies (Timer period values in microseconds)
; Natural Notes (C Major Scale)
; -----------------------------------------------------------------------------
DO0         EQU 3816              ; C4 note (261.63 Hz)
RE0         EQU 3401              ; D4 note (293.66 Hz)
MI0         EQU 3030              ; E4 note (329.63 Hz)
FA0         EQU 2865              ; F4 note (349.23 Hz)
SOL0        EQU 2551              ; G4 note (392.00 Hz)
LA0         EQU 2272              ; A4 note (440.00 Hz)
SI0         EQU 2024              ; B4 note (493.88 Hz)

; -----------------------------------------------------------------------------
; Musical Note Frequencies (Sharps/Flats)
; -----------------------------------------------------------------------------
DOS0        EQU 3610              ; C#4/Db4 note (277.18 Hz)
RES0        EQU 3215              ; D#4/Eb4 note (311.13 Hz)
FAS0        EQU 2702              ; F#4/Gb4 note (369.99 Hz)
SOLS0       EQU 2409              ; G#4/Ab4 note (415.30 Hz)
LAS0        EQU 2145              ; A#4/Bb4 note (466.16 Hz)

; -----------------------------------------------------------------------------
; Export symbols for use in other modules
; -----------------------------------------------------------------------------
	EXPORT RCC_APB2ENR
	EXPORT RCC_APB1ENR
	EXPORT JTAG_GPIO
	EXPORT AFIO_MAPR
	EXPORT GPIOB_CRL
	EXPORT GPIOB_CRH
	EXPORT GPIOB_IDR
	EXPORT GPIOB_ODR
	EXPORT GPIOB_BSRR
	EXPORT GPIOB_BRR
	EXPORT GPIOA_CRL
	EXPORT GPIOA_CRH
	EXPORT GPIOA_IDR
	EXPORT GPIOA_ODR
	EXPORT GPIOA_BSRR
	EXPORT GPIOA_BRR
	EXPORT GPIOC_CRL
	EXPORT GPIOC_CRH
	EXPORT GPIOC_IDR
	EXPORT GPIOC_ODR
	EXPORT GPIOC_BSRR
	EXPORT GPIOC_BRR
	EXPORT TIM3_CR1
	EXPORT TIM3_CR2
	EXPORT TIM3_SR
	EXPORT TIM3_EGR
	EXPORT TIM3_CCMR1
	EXPORT TIM3_CCMR2
	EXPORT TIM3_CCER
	EXPORT TIM3_CNT
	EXPORT TIM3_PSC
	EXPORT TIM3_ARR
	EXPORT TIM3_CCR1
	EXPORT TIM3_CCR2
	EXPORT TIM3_CCR3
	EXPORT TIM3_CCR4
	EXPORT TIM2_CR1
	EXPORT TIM2_CR2
	EXPORT TIM2_SR
	EXPORT TIM2_EGR
	EXPORT TIM2_CCMR1
	EXPORT TIM2_CCMR2
	EXPORT TIM2_CCER
	EXPORT TIM2_CNT
	EXPORT TIM2_PSC
	EXPORT TIM2_ARR
	EXPORT TIM2_CCR1
	EXPORT TIM2_CCR2
	EXPORT TIM2_CCR3
	EXPORT TIM2_CCR4
	EXPORT ADC1_SR
	EXPORT ADC1_CR2
	EXPORT ADC1_SMPR2
	EXPORT ADC1_SQR3
	EXPORT ADC1_DR
	EXPORT DO0
	EXPORT RE0
	EXPORT MI0
	EXPORT FA0
	EXPORT SOL0
	EXPORT LA0
	EXPORT SI0
	EXPORT DOS0
	EXPORT RES0
	EXPORT FAS0
	EXPORT SOLS0
	EXPORT LAS0
	EXPORT valores
	EXPORT up

; -----------------------------------------------------------------------------
; Musical Note Lookup Table
; Index 0-13 maps to note periods for easy keyboard mapping
; -----------------------------------------------------------------------------
	AREA arr_notas, DATA, READONLY
valores DCW 0, DO0, RE0, MI0, FA0, SOL0, LA0, SI0, 0, DOS0, RES0, FAS0, SOLS0, LAS0

; -----------------------------------------------------------------------------
; "UP" Melody Sequence
; Predefined sequence of button states for playing the "UP" melody
; Each 32-bit value represents which button should be "pressed"
; -----------------------------------------------------------------------------
up      DCD (1<<8), (1<<10), (1<<8), (1<<7), (1<<7), 0, (1<<8), (1<<10), (1<<8), (1<<6), (1<<6), 0
        DCD (1<<6), (1<<8), (1<<6), (1<<5), (1<<5), 0, (1<<11), (1<<10), (1<<9), 0
        DCD (1<<11), (1<<10), (1<<9), (1<<8), (1<<6)

	END
