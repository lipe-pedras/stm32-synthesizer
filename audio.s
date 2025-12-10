; =============================================================================
; audio.s
; Audio Synthesis and Control Module
; =============================================================================
; This module handles audio generation using PWM (Pulse Width Modulation)
; through Timer 3. It provides functions for:
; - Playing musical notes based on keyboard input
; - Adjusting octave (pitch shift)
; - Adjusting duty cycle (timbre control)
; - Reading potentiometer for pitch bend effect
; - Playing predefined melodies
; =============================================================================

; -----------------------------------------------------------------------------
; Import hardware configuration constants
; -----------------------------------------------------------------------------
	IMPORT TIM3_ARR
	IMPORT TIM3_CR1
	IMPORT TIM3_CCR3
	IMPORT TIM3_CCER
	IMPORT ADC1_CR2
	IMPORT ADC1_SR
	IMPORT ADC1_DR
	IMPORT valores
	IMPORT up

; -----------------------------------------------------------------------------
; Import LCD functions
; -----------------------------------------------------------------------------
	IMPORT lcd_command
	IMPORT lcd_data
	IMPORT initialize_lcd

; -----------------------------------------------------------------------------
; Export audio functions for use in other modules
; -----------------------------------------------------------------------------
	EXPORT play_note
	EXPORT play_up
	EXPORT duty_cycle
	EXPORT octave
	EXPORT potentiometer

	AREA audio_code, CODE, READONLY

; =============================================================================
; Function: play_note
; Description: Generate PWM audio output based on button state
; Parameters:
;   R10 = Button state bitmask (bits 5-17 for notes, others for controls)
;   R7  = Pitch bend value (0-255, from potentiometer)
;   R8  = Duty cycle value (0-20, affects timbre)
;   R9  = Octave shift (0 or 1, divides frequency by 2^octave)
; Returns: None
; Notes: Uses Timer 3 channel 3 for PWM output on buzzer
; =============================================================================
play_note
	PUSH {R0,R1,R2,R3,R4,R5,R6}
	
	LDR R0, =TIM3_ARR           ; Timer auto-reload register (period)
	LDR R1, =valores            ; Note frequency lookup table
	
	MOV R3, #(1 << 4)           ; Start from bit 5 (first note button)
	MOV R5, #0                  ; Note index counter
	
	; --- Scan buttons to find which note is pressed ---
test_key
	LSL R3, R3, #1              ; Move to next bit
	ADD R5, R5, #1              ; Increment note index
	CMP R5, #13                 ; Check if past last note
	BEQ buzzer                  ; If yes, evaluate result
	TST R10, R3                 ; Test if this button is pressed
	BEQ test_key                ; If not, continue scanning
	
buzzer
	; Check if any note button is actually pressed
	LDR R2, =0x3EFE0            ; Mask for note buttons (bits 5-17)
	AND R2, R10, R2
	CMP R2, #0
	BEQ nothing_pressed         ; No buttons pressed - silence
	
	; --- A note button is pressed - calculate frequency ---
	
	; Load base note period from lookup table
	LDRH R2, [R1, R5, LSL #1]   ; R2 = base period (halfword)
	LSR R2, R2, R9              ; Apply octave shift (divide by 2^octave)
	MOV R3, R2                  ; R3 = current note period
	
	; --- Apply pitch bend (interpolate to next note) ---
	ADD R4, R5, #1              ; R4 = next note index
	CMP R4, #14                 ; Check table bounds
	BGE no_next_note
	
	; Load next note period for interpolation
	LDRH R4, [R1, R4, LSL #1]   ; R4 = next note period
	LSR R4, R4, R9              ; Apply same octave shift
	B continue_interp
	
no_next_note
	MOV R4, R3                  ; No next note - use same (no bend)
	
continue_interp
	; Linear interpolation: period = current + (next-current) * bend/256
	SUB R4, R4, R3              ; R4 = period difference
	MUL R4, R4, R7              ; Apply pitch bend factor (0-255)
	LSR R4, R4, #8              ; Normalize (divide by 256)
	ADD R2, R3, R4              ; R2 = final interpolated period
	
	; Set timer period (frequency)
	STR R2, [R0]
	
	; --- Calculate and set duty cycle (PWM pulse width) ---
	LDR R0, =TIM3_CCR3          ; Compare register (duty cycle)
	MOV R3, #20                 ; Divide period into 20 steps
	UDIV R2, R2, R3             ; R2 = period/20
	MUL R2, R2, R8              ; R2 = (period/20) * duty_cycle
	STR R2, [R0]                ; Set PWM duty cycle
	
	; --- Enable PWM output ---
	LDR R0, =TIM3_CR1
	MOV R1, #0x01               ; Enable counter
	STR R1, [R0]
	
	LDR R0, =TIM3_CCER
	MOV R1, #0x0100             ; Enable channel 3 output
	STR R1, [R0]
	
	B end_play_note
	
	; --- No buttons pressed - turn off sound ---
nothing_pressed
	LDR R0, =TIM3_CCR3
	MOV R2, #0                  ; Set duty cycle to 0
	STR R2, [R0]
	
	; Disable PWM timer
	LDR R0, =TIM3_CR1
	MOV R1, #0x00               ; Disable counter
	STR R1, [R0]
	
	LDR R0, =TIM3_CCER
	MOV R1, #0                  ; Disable channel output
	STR R1, [R0]
	
end_play_note
	POP {R6,R5,R4,R3,R2,R1,R0}
	BX LR

; =============================================================================
; Function: duty_cycle
; Description: Adjust PWM duty cycle based on button input
; Parameters:
;   R10 = Button state (bit 3 = decrease, bit 4 = increase)
;   R8  = Current duty cycle value (0-20)
; Returns:
;   R8  = Updated duty cycle value
; Notes: Modifies timbre of the sound (tone color)
; =============================================================================
duty_cycle
	TST R10, #(1<<3)            ; Check duty cycle down button
	SUBNE R8, R8, #1            ; Decrease duty cycle
	
	TST R10, #(1<<4)            ; Check duty cycle up button
	ADDNE R8, R8, #1            ; Increase duty cycle
	
	BX LR

; =============================================================================
; Function: octave
; Description: Set octave based on button input
; Parameters:
;   R10 = Button state (bit 1 = octave 0, bit 2 = octave 1)
;   R9  = Current octave value
; Returns:
;   R9  = Updated octave value (0 or 1)
; Notes: Octave 1 plays notes one octave higher (halves period)
; =============================================================================
octave
	TST R10, #(1<<1)            ; Check octave 0 button
	MOVNE R9, #0                ; Set to octave 0
	
	TST R10, #(1<<2)            ; Check octave 1 button
	MOVNE R9, #1                ; Set to octave 1
	
	BX LR

; =============================================================================
; Function: potentiometer
; Description: Read ADC value from potentiometer for pitch bend
; Parameters: None
; Returns:
;   R7 = Pitch bend value (0-255)
; Notes: Uses ADC1 channel 9 (PB1), continuous conversion mode
; =============================================================================
potentiometer
	PUSH {LR,R0,R1,R2}
	
	; Start ADC conversion
	LDR R0, =ADC1_CR2
	LDR R1, [R0]
	ORR R1, R1, #0x01           ; Set ADON bit (start conversion)
	STR R1, [R0]
	
	; Wait for conversion to complete
	LDR R0, =ADC1_SR            ; ADC status register
wait_conversion
	LDR R1, [R0]
	TST R1, #0x02               ; Check EOC (End of Conversion) flag
	BEQ wait_conversion
	
	; Read conversion result (12-bit value: 0-4095)
	LDR R0, =ADC1_DR
	LDR R1, [R0]
	
	; Scale from 12-bit (0-4095) to 8-bit (0-255)
	MOV R0, #16
	UDIV R7, R1, R0             ; R7 = ADC_value / 16
	
	POP {R2,R1,R0,LR}
	BX LR

; =============================================================================
; Function: play_up
; Description: Play the "UP" melody sequence
; Parameters:
;   R10 = Button state (bit 12 triggers melody)
; Returns: None
; Notes: Plays a predefined 27-note melody, displays "UP" on LCD during playback
; Register usage during execution:
;   R9 = Octave override for specific notes
;   R3 = Pointer to melody data
;   R4 = Note index (0-26)
;   R5 = Total note count (27)
;   R7 = Pitch bend disabled (set to 0)
; =============================================================================
play_up
	PUSH {LR, R0-R7, R9}        ; Save all used registers
	
	; --- Display "UP" message on LCD ---
	MOV R4, #0x80               ; Position cursor at start of line
	BL lcd_command
	
	; Clear left side of display (7 spaces)
	MOV R3, #0
clear_left
	ADD R3, R3, #1
	MOV R4, #' '
	BL lcd_data
	CMP R3, #7
	BNE clear_left
	
	; Display "UP" text
	MOV R4, #'U'
	BL lcd_data
	MOV R4, #'P'
	BL lcd_data
	
	; Clear right side of display (7 spaces)
	MOV R3, #0
clear_right
	ADD R3, R3, #1
	MOV R4, #' '
	BL lcd_data
	CMP R3, #7
	BNE clear_right
	
	; --- Initialize melody playback ---
	LDR R3, =up                 ; Load pointer to melody table
	MOV R4, #0                  ; Start at note index 0
	MOV R5, #27                 ; Total number of notes in melody
	MOV R7, #0                  ; Disable pitch bend for melody
	
	; --- Play each note in sequence ---
play_up_loop
	MOV R9, #1                  ; Default octave = 1
	CMP R4, R5                  ; Check if all notes played
	BEQ play_up_done
	
	; Special octave handling for specific notes
	CMP R4, #18                 ; Note 18 uses octave 0
	MOVEQ R9, #0
	
	CMP R4, #22                 ; Note 22 uses octave 0
	MOVEQ R9, #0
	
	; Load next note from melody table and play it
	LDR R10, [R3], #4           ; Load button state, advance pointer
	BL play_note                ; Play the note
	
	; --- Delay between notes ---
	MOV R0, #5                  ; Number of delay iterations
play_up_delay_loop
	LDR R1, =720000             ; Inner loop count (~100ms)
play_up_mini_delay
	SUBS R1, R1, #1
	BNE play_up_mini_delay
	SUBS R0, R0, #1
	BNE play_up_delay_loop
	
	; Move to next note
	ADD R4, R4, #1
	B play_up_loop
	
	; --- Melody complete - restore display ---
play_up_done
	BL initialize_lcd           ; Restore normal LCD display
	POP {LR, R0-R7, R9}         ; Restore saved registers
	BX LR

	END
