; =============================================================================
; lcd.s
; LCD Display Control Module (HD44780-compatible 16x2 LCD in 4-bit mode)
; =============================================================================
; This module provides functions to control a 16x2 character LCD display
; using the HD44780 controller in 4-bit interface mode.
; The LCD is connected to GPIOA pins for data and control signals.
; =============================================================================

; -----------------------------------------------------------------------------
; Import hardware configuration constants
; -----------------------------------------------------------------------------
	IMPORT GPIOA_ODR
	IMPORT RCC_APB1ENR
	IMPORT TIM2_ARR
	IMPORT TIM2_SR
	IMPORT TIM2_CR1
	IMPORT TIM2_PSC

; -----------------------------------------------------------------------------
; LCD Control Pin Definitions
; -----------------------------------------------------------------------------
LCD_EN      EQU 0x1000            ; LCD enable pin (PA12)
LCD_RS      EQU 0x8000            ; LCD register select pin (PA15)

; -----------------------------------------------------------------------------
; Export LCD functions for use in other modules
; -----------------------------------------------------------------------------
	EXPORT lcd_init
	EXPORT lcd_command
	EXPORT lcd_data
	EXPORT initialize_lcd
	EXPORT update_lcd
	EXPORT PrintUnsignedNumber
	EXPORT delay
	EXPORT delay50ms

	AREA lcd_code, CODE, READONLY

; =============================================================================
; Function: lcd_command
; Description: Send a command byte to the LCD controller
; Parameters:
;   R4 = 8-bit command to send
; Returns: None
; Notes: Sends command in 4-bit mode (2 nibbles), RS=0
; =============================================================================
lcd_command
	PUSH {LR,R4,R5,R6,R7,R8,R9,R10,R11}
	
	; --- Send Most Significant Nibble (upper 4 bits) ---
	AND R5, R4, #0xF0           ; Extract upper nibble
	LSR R5, R5, #4              ; Shift to lower 4 bits
	
	; Map nibble bits to GPIOA pins (custom pin mapping)
	AND R7, R5, #0x08           ; Extract bit 3
	LSL R10, R7, #8
	AND R7, R5, #0x04           ; Extract bit 2
	LSL R7, R7, #3
	ORR R10, R10, R7
	AND R7, R5, #0x02           ; Extract bit 1
	LSL R7, R7, #5
	ORR R10, R10, R7
	AND R7, R5, #0x01           ; Extract bit 0
	LSL R7, R7, #8
	ORR R10, R10, R7
	
	; Set control signals: RS=0 (command mode), EN=0
	LDR R11, =LCD_RS
	BIC R10, R10, R11           ; Clear RS (command mode)
	BIC R10, R10, #LCD_EN       ; Clear EN
	LDR R8, =GPIOA_ODR
	STR R10, [R8]
	BL delay                    ; Minimum 40ns setup time
	
	; Pulse EN high then low to latch data
	ORR R10, R10, #LCD_EN       ; Set EN=1
	STR R10, [R8]
	BL delay                    ; Minimum 230ns enable pulse width
	BIC R10, R10, #LCD_EN       ; Clear EN=0
	STR R10, [R8]
	BL delay                    ; Minimum 10ns hold time
	
	; --- Send Least Significant Nibble (lower 4 bits) ---
	AND R5, R4, #0x0F           ; Extract lower nibble
	
	; Map nibble bits to GPIOA pins
	AND R7, R5, #0x08
	LSL R10, R7, #8
	AND R7, R5, #0x04
	LSL R7, R7, #3
	ORR R10, R10, R7
	AND R7, R5, #0x02
	LSL R7, R7, #5
	ORR R10, R10, R7
	AND R7, R5, #0x01
	LSL R7, R7, #8
	ORR R10, R10, R7
	
	; Set control signals: RS=0, EN=0
	BIC R10, R10, #LCD_EN
	STR R10, [R8]
	BL delay
	BIC R10, R10, R11           ; Ensure RS=0
	STR R10, [R8]
	BL delay
	
	; Pulse EN high then low to latch data
	ORR R10, R10, #LCD_EN       ; Set EN=1
	STR R10, [R8]
	BL delay
	BIC R10, R10, #LCD_EN       ; Clear EN=0
	STR R10, [R8]
	BL delay
	
	POP {R11,R10,R9,R8,R7,R6,R5,R4,LR}
	BX LR

; =============================================================================
; Function: lcd_data
; Description: Send a data byte (character) to the LCD
; Parameters:
;   R4 = 8-bit ASCII character to display
; Returns: None
; Notes: Sends data in 4-bit mode (2 nibbles), RS=1
; =============================================================================
lcd_data
	PUSH {LR,R4,R5,R6,R7,R8,R9,R10,R11}
	
	; --- Send Most Significant Nibble ---
	AND R5, R4, #0xF0           ; Extract upper nibble
	LSR R5, R5, #4
	
	; Map nibble bits to GPIOA pins
	AND R7, R5, #0x08
	LSL R10, R7, #8
	AND R7, R5, #0x04
	LSL R7, R7, #3
	ORR R10, R10, R7
	AND R7, R5, #0x02
	LSL R7, R7, #5
	ORR R10, R10, R7
	AND R7, R5, #0x01
	LSL R7, R7, #8
	ORR R10, R10, R7
	
	; Set control signals: RS=1 (data mode), EN=0
	LDR R11, =LCD_RS
	ORR R10, R10, R11           ; Set RS=1 (data mode)
	BIC R10, R10, #LCD_EN
	LDR R8, =GPIOA_ODR
	STR R10, [R8]
	BL delay
	
	; Pulse EN high then low
	ORR R10, R10, #LCD_EN
	STR R10, [R8]
	BL delay
	BIC R10, R10, #LCD_EN
	STR R10, [R8]
	BL delay
	
	; --- Send Least Significant Nibble ---
	AND R5, R4, #0x0F
	
	; Map nibble bits to GPIOA pins
	AND R7, R5, #0x08
	LSL R10, R7, #8
	AND R7, R5, #0x04
	LSL R7, R7, #3
	ORR R10, R10, R7
	AND R7, R5, #0x02
	LSL R7, R7, #5
	ORR R10, R10, R7
	AND R7, R5, #0x01
	LSL R7, R7, #8
	ORR R10, R10, R7
	
	; Set control signals: RS=1, EN=0
	ORR R10, R10, R11           ; Keep RS=1
	BIC R6, R6, #LCD_EN
	LDR R8, =GPIOA_ODR
	STR R10, [R8]
	BL delay50ms                ; Longer delay for data write
	
	; Pulse EN high then low
	ORR R10, R10, #LCD_EN
	STR R10, [R8]
	BL delay50ms
	BIC R10, R10, #LCD_EN
	STR R10, [R8]
	BL delay50ms
	
	POP {R11,R10,R9,R8,R7,R6,R5,R4,LR}
	BX LR

; =============================================================================
; Function: lcd_init
; Description: Initialize LCD in 4-bit mode with display on, cursor on
; Parameters: None
; Returns: None
; Notes: Follows HD44780 initialization sequence for 4-bit mode
; =============================================================================
lcd_init
	PUSH {LR,R4}
	
	MOV R4, #0x33               ; Initialize to 8-bit mode first
	BL lcd_command
	MOV R4, #0x32               ; Switch to 4-bit mode
	BL lcd_command
	MOV R4, #0x20               ; 4-bit mode, 1 line (will be overridden)
	BL lcd_command
	MOV R4, #0x0E               ; Display ON, cursor ON, blink OFF
	BL lcd_command
	MOV R4, #0x01               ; Clear display
	BL lcd_command
	BL delay                    ; Wait for clear to complete
	MOV R4, #0x06               ; Entry mode: increment cursor, no shift
	BL lcd_command
	
	POP {R4,LR}
	BX LR

; =============================================================================
; Function: delay
; Description: General purpose delay routine
; Parameters: None
; Returns: None
; Notes: Delay duration ~100ms (approximate, depends on clock)
; =============================================================================
delay
	PUSH {LR,R0,R1}
	LDR R0, =1                  ; Outer loop counter
d_L1
	LDR R1, =100000             ; Inner loop counter (100,000 iterations)
d_L2
	SUBS R1, R1, #1
	BNE d_L2
	SUBS R0, R0, #1
	BNE d_L1
	POP {R1,R0,LR}
	BX LR

; =============================================================================
; Function: delay50ms
; Description: Precision 50ms delay using Timer 2
; Parameters: None
; Returns: None
; Notes: Uses TIM2 with prescaler for accurate timing
; =============================================================================
delay50ms
	PUSH {LR,R0,R1,R2,R3,R4,R5,R7}
	
	LDR R0, =RCC_APB1ENR
	LDR R1, =TIM2_ARR
	LDR R2, =TIM2_SR
	LDR R3, =TIM2_CR1
	MOV R5, #0x00               ; Stop counting value
	MOV R6, #0x01               ; Start counting value
	LDR R7, =TIM2_PSC
	
	; Enable TIM2 clock
	LDR R4, [R0]
	ORR R4, R4, #0x01
	STR R4, [R0]
	
	; Configure prescaler (72MHz / 2001 = 36kHz)
	LDR R4, =2000               ; Prescaler value (2001 counting from 0)
	STR R4, [R7]
	
	; Configure auto-reload for 50ms (36kHz / 500 = 72Hz = 13.9ms per cycle)
	LDR R4, =499                ; 500 counts for delay
	STR R4, [R1]
	
	; Clear Update Interrupt Flag
	MOV R4, #0x00
	STR R4, [R2]
	
	; Start counting
	STR R6, [R3]
	
	; Wait for UIF (Update Interrupt Flag) to set
wait_timer
	LDR R4, [R2]
	AND R4, R4, #0x01           ; Check UIF bit
	CMP R4, #0x01
	BNE wait_timer
	
	; Stop counting
	STR R5, [R3]
	
	POP {R7,R5,R4,R3,R2,R1,R0,LR}
	BX LR

; =============================================================================
; Function: initialize_lcd
; Description: Display initial screen with octave and timbre (duty cycle) info
; Parameters:
;   R8 = Current duty cycle value (0-20)
;   R9 = Current octave (0 or 1)
; Returns: None
; Notes: Displays "OCT:X TIMBRE:XX%" on LCD
; =============================================================================
initialize_lcd
	PUSH {LR, R0-R10}
	
	; Set cursor to beginning of first line
	MOV R4, #0x80
	BL lcd_command
	
	; Display "OCT: "
	MOV R4, #'O'
	BL lcd_data
	MOV R4, #'C'
	BL lcd_data
	MOV R4, #'T'
	BL lcd_data
	MOV R4, #':'
	BL lcd_data
	
	; Display octave value (0 or 1)
	ADD R4, R9, #'0'            ; Convert number to ASCII
	BL lcd_data
	
	; Display space
	MOV R4, #' '
	BL lcd_data
	
	; Display "TIMBRE:"
	MOV R4, #'T'
	BL lcd_data
	MOV R4, #'I'
	BL lcd_data
	MOV R4, #'M'
	BL lcd_data
	MOV R4, #'B'
	BL lcd_data
	MOV R4, #'R'
	BL lcd_data
	MOV R4, #'E'
	BL lcd_data
	MOV R4, #':'
	BL lcd_data
	
	; Display duty cycle as percentage (0-100%)
	MOV R0, #5                  ; Each unit = 5%
	MUL R0, R8, R0              ; Convert to percentage
	BL PrintUnsignedNumber
	
	MOV R4, #'%'
	BL lcd_data
	
	POP {R0-R10, LR}
	BX LR

; =============================================================================
; Function: update_lcd
; Description: Update octave and duty cycle values on LCD
; Parameters:
;   R8 = Current duty cycle value (0-20)
;   R9 = Current octave (0 or 1)
; Returns: None
; Notes: Only updates the numeric values, not the entire display
; =============================================================================
update_lcd
	PUSH {LR, R0-R10}
	
	; Position cursor at octave display location (column 4)
	MOV R4, #0x84
	BL lcd_command
	
	; Print octave value (0 or 1)
	ADD R4, R9, #'0'
	BL lcd_data
	
	; Position cursor at duty cycle display location (column 13)
	MOV R4, #0x8D
	BL lcd_command
	
	; Print duty cycle percentage (0-100%)
	MOV R0, #5
	MUL R0, R8, R0
	BL PrintUnsignedNumber
	
	POP {R0-R10, LR}
	BX LR

; =============================================================================
; Function: PrintUnsignedNumber
; Description: Print a 2-digit unsigned number to LCD
; Parameters:
;   R0 = Number to print (0-99)
; Returns: None
; Notes: Suppresses leading zero for numbers < 10
; =============================================================================
PrintUnsignedNumber
	PUSH {LR, R1-R3}
	
	MOV R1, #10
	UDIV R2, R0, R1             ; R2 = tens digit
	MLS R3, R2, R1, R0          ; R3 = units digit (R0 - R2*10)
	
	; Only print tens digit if non-zero
	CMP R2, #0
	BEQ skip_tens
	ADD R4, R2, #'0'            ; Convert to ASCII
	BL lcd_data
	
skip_tens
	ADD R4, R3, #'0'            ; Convert units to ASCII
	BL lcd_data
	
	POP {R1-R3, LR}
	BX LR

	END
