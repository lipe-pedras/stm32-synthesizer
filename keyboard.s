; =============================================================================
; keyboard.s
; Button Matrix Keyboard Reading Module
; =============================================================================
; This module handles reading from a 17-button keyboard matrix connected
; across GPIO ports A, B, and C. It implements debouncing to ensure stable
; button state readings.
; =============================================================================

	EXPORT read_keyboard

; -----------------------------------------------------------------------------
; Import GPIO register addresses from config.s
; -----------------------------------------------------------------------------
	IMPORT GPIOA_IDR
	IMPORT GPIOB_IDR
	IMPORT GPIOC_IDR

	AREA keyboard, CODE, READONLY

; =============================================================================
; Function: read_keyboard
; Description: Read all 17 buttons with debouncing
; Parameters: None
; Returns:
;   R10 = 32-bit bitmask representing button states (bit set = button pressed)
;         Bit mapping:
;           Bit 1-2:   Octave select buttons
;           Bit 3-4:   Duty cycle adjust buttons
;           Bit 5-17:  Musical note buttons
; Notes: Uses double-read debouncing with ~5ms delay between reads
; =============================================================================
read_keyboard
	PUSH {LR, R4}

read1
	BL read_raw_keys            ; First read -> R10
	MOV R4, R10                 ; Store first reading in R4

	BL debounce_delay           ; Wait ~5ms

	BL read_raw_keys            ; Second read -> R10

	CMP R10, R4                 ; Compare first and second readings
	BNE read1                   ; If different (bounce), retry from start

	POP {LR, R4}
	BX LR

; =============================================================================
; Function: read_raw_keys
; Description: Read current state of all buttons (no debouncing)
; Parameters: None
; Returns:
;   R10 = Bitmask of current button states
; Notes: Reads from GPIOA, GPIOB, and GPIOC input data registers
;        Buttons are active-low (0 = pressed, 1 = released)
; =============================================================================
read_raw_keys
	PUSH {R1-R3}

	MOV R10, #0                 ; Reset bitmask to 0

	; --- Read GPIOA Input Register ---
	LDR R1, =GPIOA_IDR
	LDR R2, [R1]                ; Load GPIOA input state

	TST R2, #(1<<3)             ; Test PA3
	ORREQ R10, R10, #(1<<8)     ; If low (pressed), set bit 8

	TST R2, #(1<<4)             ; Test PA4
	ORREQ R10, R10, #(1<<9)     ; If low (pressed), set bit 9

	TST R2, #(1<<7)             ; Test PA7
	ORREQ R10, R10, #(1<<14)    ; If low (pressed), set bit 14

	; --- Read GPIOB Input Register ---
	LDR R1, =GPIOB_IDR
	LDR R2, [R1]                ; Load GPIOB input state

	TST R2, #(1<<3)             ; Test PB3
	ORREQ R10, R10, #(1<<7)     ; If low (pressed), set bit 7

	TST R2, #(1<<4)             ; Test PB4
	ORREQ R10, R10, #(1<<6)     ; If low (pressed), set bit 6

	TST R2, #(1<<5)             ; Test PB5
	ORREQ R10, R10, #(1<<5)     ; If low (pressed), set bit 5

	TST R2, #(1<<8)             ; Test PB8
	ORREQ R10, R10, #(1<<10)    ; If low (pressed), set bit 10

	TST R2, #(1<<9)             ; Test PB9
	ORREQ R10, R10, #(1<<11)    ; If low (pressed), set bit 11

	TST R2, #(1<<10)            ; Test PB10
	ORREQ R10, R10, #(1<<13)    ; If low (pressed), set bit 13

	TST R2, #(1<<11)            ; Test PB11
	ORREQ R10, R10, #(1<<12)    ; If low (pressed), set bit 12

	TST R2, #(1<<12)            ; Test PB12
	ORREQ R10, R10, #(1<<1)     ; If low (pressed), set bit 1

	TST R2, #(1<<13)            ; Test PB13
	ORREQ R10, R10, #(1<<2)     ; If low (pressed), set bit 2

	TST R2, #(1<<14)            ; Test PB14
	ORREQ R10, R10, #(1<<3)     ; If low (pressed), set bit 3

	TST R2, #(1<<15)            ; Test PB15
	ORREQ R10, R10, #(1<<4)     ; If low (pressed), set bit 4

	; --- Read GPIOC Input Register ---
	LDR R1, =GPIOC_IDR
	LDR R2, [R1]                ; Load GPIOC input state

	TST R2, #(1<<15)            ; Test PC15
	ORREQ R10, R10, #(1<<15)    ; If low (pressed), set bit 15

	TST R2, #(1<<14)            ; Test PC14
	ORREQ R10, R10, #(1<<16)    ; If low (pressed), set bit 16

	TST R2, #(1<<13)            ; Test PC13
	ORREQ R10, R10, #(1<<17)    ; If low (pressed), set bit 17

	POP {R1-R3}
	BX LR

; =============================================================================
; Function: debounce_delay
; Description: Software delay of approximately 5 milliseconds
; Parameters: None
; Returns: None
; Notes: Uses simple loop-based delay (not timer-based)
;        Delay duration depends on CPU clock speed
; =============================================================================
debounce_delay
	PUSH {LR, R0}
	LDR R0, =360000             ; Loop counter (~5ms at 72MHz)

loop_delay_debounce
	SUBS R0, R0, #1             ; Decrement counter
	BNE loop_delay_debounce     ; Continue until zero

	POP {LR, R0}
	BX LR

	END
