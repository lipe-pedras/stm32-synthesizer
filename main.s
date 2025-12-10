RCC_APB2ENR EQU 0x40021000+0x18
RCC_APB1ENR EQU 0x40021000+0x1C

JTAG_GPIO   EQU 0x02000000 ; remaps JTAG to GPIO
AFIO_MAPR   EQU 0x40010000+0x04	
	
GPIOB_CRL EQU 0x40010C00
GPIOB_CRH EQU 0x40010C00+0x04
GPIOB_IDR EQU 0x40010C00+0x08
GPIOB_ODR EQU 0x40010C00+0x0C
GPIOB_BSRR EQU 0X40010C00+0x10
GPIOB_BRR EQU 0x40010C00+0x14
	
GPIOA_CRL EQU 0x40010800
GPIOA_CRH EQU 0x40010800+0x04
GPIOA_IDR EQU 0x40010800+0x08
GPIOA_ODR EQU 0x40010800+0x0C
GPIOA_BSRR EQU 0x40010800+0x10
GPIOA_BRR EQU 0x40010800+0x14
	
GPIOC_CRL EQU 0x40011000
GPIOC_CRH EQU 0x40011000+0x04
GPIOC_IDR EQU 0x40011000+0x08
GPIOC_ODR EQU 0x40011000+0x0C
GPIOC_BSRR EQU 0x40011000+0x10
GPIOC_BRR EQU 0x40011000+0x14
	
TIM3_CR1 	EQU 0x40000400+0x00
TIM3_PSC    EQU 0x40000400+0x28
TIM3_CR2    EQU 0x40000400+0x04
TIM3_ARR    EQU 0x40000400+0x2C
TIM3_CCR1   EQU 0x40000400+0x34
TIM3_SR     EQU 0x40000400+0x10
TIM3_CCR2   EQU 0x40000400+0x38
TIM3_EGR    EQU 0x40000400+0x14
TIM3_CCR3   EQU 0x40000400+0x3C
TIM3_CCMR1  EQU 0x40000400+0x18
TIM3_CCR4   EQU 0x40000400+0x40
TIM3_CCMR2  EQU 0x40000400+0x1C
TIM3_CCER   EQU 0x40000400+0x20
TIM3_CNT 	EQU 0x40000400+0x24
	
TIM2_CR1 	EQU 0x40000000+0x00
TIM2_PSC    EQU 0x40000000+0x28
TIM2_CR2    EQU 0x40000000+0x04
TIM2_ARR    EQU 0x40000000+0x2C
TIM2_CCR1   EQU 0x40000000+0x34
TIM2_SR     EQU 0x40000000+0x10
TIM2_CCR2   EQU 0x40000000+0x38
TIM2_EGR    EQU 0x40000000+0x14
TIM2_CCR3   EQU 0x40000000+0x3C
TIM2_CCMR1  EQU 0x40000000+0x18
TIM2_CCR4   EQU 0x40000000+0x40
TIM2_CCMR2  EQU 0x40000000+0x1C
TIM2_CCER   EQU 0x40000000+0x20
TIM2_CNT 	EQU 0x40000000+0x24
	
LCD_EN EQU 0x1000
LCD_RS EQU 0x8000
	
ADC1_SR		EQU 0x40012400+0x00
ADC1_DR		EQU 0x40012400+0x4C
ADC1_CR2	EQU 0x40012400+0x08
ADC1_SMPR2	EQU 0x40012400+0x10
ADC1_SQR3	EQU 0x40012400+0x34
	
DO0   EQU  3816
RE0   EQU  3401
MI0   EQU  3030
FA0   EQU  2865
SOL0  EQU  2551
LA0   EQU  2272
SI0   EQU  2024
DOS0  EQU  3610
RES0  EQU  3215
FAS0  EQU  2702
SOLS0 EQU  2409
LAS0  EQU  2145

	EXPORT __main
	EXPORT GPIOA_IDR
	EXPORT GPIOB_IDR
	EXPORT GPIOC_IDR
	IMPORT read_keyboard
	AREA arr_notas, DATA, READONLY		
valores	DCW 0, DO0, RE0, MI0, FA0, SOL0, LA0, SI0, 0, DOS0, RES0, FAS0, SOLS0, LAS0
up		DCD (1<<8), (1<<10), (1<<8), (1<<7), (1<<7), 0, (1<<8), (1<<10), (1<<8), (1<<6), (1<<6), 0, (1<<6), (1<<8), (1<<6), (1<<5), (1<<5), 0, (1<<11), (1<<10), (1<<9), 0, (1<<11), (1<<10), (1<<9), (1<<8), (1<<6)

	AREA programa, CODE, READONLY
		
__main

	; Enable GPIOA, B, C clocks
	LDR R0, =RCC_APB2ENR
	LDR R1, [R0]
	ORR R1, R1, #0x1D
	ORR R1, R1, #0x208
	STR R1, [R0]
	
	; Remap JTAG pins to GPIO
    LDR R1, =AFIO_MAPR
    LDR R0, =JTAG_GPIO
    STR R0, [R1]
	
	; Configure GPIOA
	LDR R0, =GPIOA_CRL
	LDR R1, =0x83388333 ; PA0 used for PWM output
	STR R1, [R0]
	
	LDR R0, =GPIOA_CRH
	LDR R1, =0x34433443
	STR R1, [R0]
	
	LDR R0, =GPIOA_ODR
	LDR R1, [R0]
	LDR R2, =0x98 ; Set inputs as Pull-Up
	ORR R1, R1, R2
	STR R1, [R0]
	
	
	; Configure GPIOB
	LDR R0, =GPIOB_CRL
	LDR R1, =0x8844480B ; PB0 = buzzer output
	STR R1, [R0]
	
	LDR R0, =GPIOB_CRH
	LDR R1, =0x88888444 
	STR R1, [R0]
	
	; Configure GPIOC
	LDR R0, =GPIOC_CRH
	LDR R1, =0x44488888 
	STR R1, [R0]
	
	; Enable TIM3 clock
	LDR R0, =RCC_APB1ENR
	LDR R1, [R0]
	ORR R1, R1, #0x02
	STR R1, [R0]
	
	; Configure timer frequency = 1MHz, period = 1us
	LDR R0, =TIM3_PSC
	MOV R1, #71
	STR R1, [R0]
	
	; Set PWM1 mode with buffered CCR
	LDR R0, =TIM3_CCMR2
	MOV R1, #0x0068 
	STR R1, [R0]
	
	; Enable channel 3 (TIM3)
	LDR R0, =TIM3_CCER
	MOV R1, #0x0100 
	STR R1, [R0]
	
	LDR R0,=ADC1_CR2 ; Enable ADC1
	LDR R1,[R0]
	ORR R1,R1,#0x01	; Continuous conversion mode
	STR R1,[R0]
	LDR R0,=ADC1_SQR3 ; Configure sampling sequence
	MOV R1,#0x09 ; Sample 0 uses channel 9 (PB1)
	STR R1,[R0]
	LDR R0,=ADC1_SMPR2 
	MOV R1,#0x0000
	STR R1,[R0]
	
	; Initialize LCD
    BL lcd_init
	
	MOV R9, #0
	MOV R8, #5
	BL initialize_lcd
	
loop
	BL read_keyboard
	BL play_note
	BL duty_cycle
	BL octave
	BL potentiometer
	TST R10, #(1<<12)
	BLNE play_up
	
	AND R0, R10, #0x1E
	CMP R0, #0
	BLNE update_lcd
	
	B loop
	
	LTORG

play_up
    PUSH {LR, R0-R7, R9}        ; Preserve used registers (includes R9 = octave)
	
	MOV R4, #0x80
	BL lcd_command
	
	MOV R3, #0
clear_left
	ADD R3, R3, #1
	MOV R4, #' '
	BL lcd_data
	CMP R3, #7
	BNE clear_left
	
	MOV R4, #'U'
	BL lcd_data
	
	MOV R4, #'P'
	BL lcd_data
	
	MOV R3, #0
clear_right
	ADD R3, R3, #1
	MOV R4, #' '
	BL lcd_data
	CMP R3, #7
	BNE clear_right
	
    LDR R3, =up                 ; Pointer to 'up' melody table
    MOV R4, #0                  ; Index (0..26)
    MOV R5, #27                 ; Number of notes in 'up' melody
	MOV R7, #0                  ; Disable pitch bend

play_up_loop
	MOV R9, #1
    CMP R4, R5
    BEQ play_up_done
	
	CMP R4, #18
	MOVEQ R9, #0
	
	CMP R4, #22
	MOVEQ R9, #0

    LDR R10, [R3], #4
	BL play_note
	
    MOV R0, #5
play_up_delay_loop
	LDR R1, =720000
play_up_mini_delay
	SUBS R1, R1, #1
	BNE play_up_mini_delay
	SUBS R0, R0, #1
    BNE play_up_delay_loop

    ; Next note index
    ADD R4, R4, #1
    B play_up_loop

play_up_done
	BL initialize_lcd
    POP {LR, R0-R7, R9}
    BX LR
	
	LTORG

lcd_command
	 PUSH {LR,R4,R5,R6,R7,R8,R9,R10,R11}
	 ; Most significant nibble
	 AND R5,R4,#0xF0            ; Remove least significant nibble
	 LSR R5,R5,#4
	 AND R7,R5,#0x08            ; Extract bit 7
	 LSL R10,R7,#8
	 AND R7,R5,#0x04            ; Extract bit 6
	 LSL R7,R7,#3
	 ORR R10,R10,R7
	 AND R7,R5,#0x02            ; Extract bit 5
	 LSL R7,R7,#5
	 ORR R10,R10,R7
	 AND R7,R5,#0x01            ; Extract bit 4
	 LSL R7,R7,#8
	 ORR R10,R10,R7
	 
	 LDR R11,=LCD_RS
	 BIC  R10,R10,R11
	 BIC R10, R10, #LCD_EN
	 LDR R8,=GPIOA_ODR
	 STR R10,[R8]                ; EN=0, RS=0
	 BL  delay                  ; Minimum 40ns
	 ORR R10,R10, #LCD_EN         ; EN=1, RS=0, RW=0
	 STR R10,[R8]
	 BL delay                   ; Minimum 230ns
	 BIC R10,R10,#LCD_EN
	 STR R10,[R8]                ; EN=0, RS=0, RW=0
	 BL delay                   ; Minimum 10ns
	
	; Least significant nibble
	 AND R5,R4,#0x0F
	 AND R7,R5,#0x08            ; Extract bit 7
	 LSL R10,R7,#8
	 AND R7,R5,#0x04            ; Extract bit 6
	 LSL R7,R7,#3
	 ORR R10,R10,R7
	 AND R7,R5,#0x02            ; Extract bit 5
	 LSL R7,R7,#5
	 ORR R10,R10,R7
	 AND R7,R5,#0x01            ; Extract bit 4
	 LSL R7,R7,#8
	 ORR R10,R10,R7
	 
	 LDR R11,=LCD_RS
	 BIC R6,R6,R11
	 BIC R10, R10, #LCD_EN
	 LDR R9,=GPIOA_ODR
	 STR R10,[R8]                ; EN=0, RS=0
	 BL  delay                  ; Minimum 40ns
	 BIC  R10, R10, R11
	 STR R10,[R8]
	 BL  delay                  ; Minimum 40ns
	 ORR R10,R10, #LCD_EN         ; EN=1, RS=0, RW=0
	 STR R10,[R8]
	 BL delay                   ; Minimum 230ns
	 BIC R10,R10,#LCD_EN
	 STR R10,[R8]
	 BL delay                   ; Minimum 10ns
	 POP {R11,R10,R9,R8,R7,R6,R5,R4,LR}
	 BX  LR

lcd_data
	 PUSH {LR,R4,R5,R6,R7,R8,R9,R10,R11}
	 AND R5,R4,#0xF0            ; Remove least significant nibble
	 LSR R5,R5,#4
	 AND R7,R5,#0x08            ; Extract bit 7
	 LSL R10,R7,#8
	 AND R7,R5,#0x04            ; Extract bit 6
	 LSL R7,R7,#3
	 ORR R10,R10,R7
	 AND R7,R5,#0x02            ; Extract bit 5
	 LSL R7,R7,#5
	 ORR R10,R10,R7
	 AND R7,R5,#0x01            ; Extract bit 4
	 LSL R7,R7,#8
	 ORR R10,R10,R7

	 LDR R11,=LCD_RS
	 ORR R10, R10, R11
	 BIC R10, R10, #LCD_EN
	 LDR R8,=GPIOA_ODR
	 STR R10,[R8]                ; EN=0, RS=1
	 BL  delay                  ; Minimum 40ns
	 ORR R10,R10, #LCD_EN         ; EN=1, RS=1, RW=0
	 STR R10,[R8]
	 BL delay                   ; Minimum 230ns
	 BIC R10,R10,#LCD_EN
	 STR R10,[R8]
	 BL delay                   ; Minimum 10ns

	 AND R5,R4,#0x0F
	 AND R7,R5,#0x08            ; Extract bit 7
	 LSL R10,R7,#8
	 AND R7,R5,#0x04            ; Extract bit 6
	 LSL R7,R7,#3
	 ORR R10,R10,R7
	 AND R7,R5,#0x02            ; Extract bit 5
	 LSL R7,R7,#5
	 ORR R10,R10,R7
	 AND R7,R5,#0x01            ; Extract bit 4
	 LSL R7,R7,#8
	 ORR R10,R10,R7
	 
	 ORR R10, R10, R11
	 BIC R6, R6, #LCD_EN
	 LDR R8,=GPIOA_ODR
	 STR R10,[R8]                ; EN=0, RS=1
	 BL  delay50ms                 ; Minimum 40ns
	 ORR R10,R10, #LCD_EN         ; EN=1, RS=1, RW=0
	 STR R10,[R8]
	 BL delay50ms                   ; Minimum 230ns
	 BIC R10,R10,#LCD_EN
	 STR R10,[R8]
	 BL delay50ms                   ; Minimum 10ns
	 POP {R11,R10,R9,R8,R7,R6,R5,R4,LR}
	 BX  LR

lcd_init
	PUSH {LR,R4}
	MOV R4,#0x33
	BL   lcd_command
	MOV R4,#0x32
	BL   lcd_command
	MOV R4,#0x20
	BL   lcd_command
	MOV R4,#0x0E
	BL   lcd_command
	MOV R4,#0x01
	BL   lcd_command
	BL   delay
	MOV R4,#0x06
	BL   lcd_command
	POP {R4,LR}
	BX   LR   
	
delay
    PUSH {LR,R0,R1}
	LDR R0,= 1         ; R0 = 1, modify for different delays
d_L1	LDR R1,= 100000	; R1 = 100,000 (inner loop count)
d_L2	SUBS R1,R1,#1		
	BNE	d_L2			
	SUBS R0,R0,#1
	BNE d_L1
    POP {R1,R0,LR}
	BX	LR
	
delay50ms
    PUSH {LR,R0,R1,R2,R3,R4,R5,R7}
    LDR R0,=RCC_APB1ENR
    LDR R1,=TIM2_ARR
    LDR R2,=TIM2_SR
    LDR R3,=TIM2_CR1
    MOV R5,#0x00        ; Stop counting
    MOV R6,#0x01        ; Start counting
    LDR R7,=TIM2_PSC
    
    ; Enable TIM2 clock
    LDR R4,[R0]
    ORR R4,R4,#0x01
    STR R4,[R0]
    
    ; Configure prescaler
    LDR R4,=2000        ; Prescaler value (2001 values including 0)
    STR R4,[R7]
    
    ; Configure auto-reload value
    LDR R4,=499         ; 500 counts for 50ms delay
    STR R4,[R1]
    
    ; Clear UIF (Update Interrupt Flag)
    MOV R4,#0x00
    STR R4,[R2]         ; Clear UIF bit
    
    ; Start counting
    STR R6,[R3]         ; Start counting (CEN=1)
    
    ; Monitor UIF bit
wait_timer 
    LDR R4,[R2]         ; Load SR register value
    AND R4,R4,#0x01
    CMP R4,#0x01
    BNE wait_timer
    
    ; Stop counting
    STR R5,[R3]         ; Stop the counter
    POP {R7,R5,R4,R3,R2,R1,R0,LR}
    BX LR

play_note
	PUSH {R0,R1,R2,R3,R4,R5,R6}
	LDR R0, =TIM3_ARR
	LDR R1, =valores
	
	MOV R3, #(1 << 4)
	MOV R5, #0
	
test_key
	LSL R3, R3, #1
	ADD R5, R5,#1
	CMP R5, #13
	BEQ buzzer
	TST R10, R3
	BEQ test_key
	
buzzer
	LDR R2, =0x3EFE0
	AND R2, R10, R2
	CMP R2, #0
	BEQ nothing_pressed
	
	;-------------------
	; Button pressed
	;-------------------
    LDRH R2, [R1, R5, LSL #1]    ; R2 = base period
    LSR  R2, R2, R9              ; Apply octave shift
    MOV  R3, R2                  ; R3 = current_note

    ADD  R4, R5, #1
    CMP  R4, #14                 ; Table bounds check
    BGE  no_next_note

    LDRH R4, [R1, R4, LSL #1]    ; R4 = next note period
    LSR  R4, R4, R9
    B    continue_interp

no_next_note
    MOV  R4, R3                  ; Repeat same note (delta=0)

continue_interp
    SUB R4, R4, R3               ; Calculate period difference
    MUL R4, R4, R7               ; Apply pitch bend (R7 = 0-255)
    LSR R4, R4, #8               ; Normalize
    ADD R2, R3, R4               ; Final period value
    STR R2, [R0]                 ; Set timer auto-reload
	
	LDR R0, =TIM3_CCR3
	MOV R3, #20
	UDIV R2, R2, R3              ; Divide period by 20
	MUL R2, R2, R8               ; Apply duty_cycle
	STR R2, [R0]                 ; Set PWM duty cycle
	
	; Start PWM timer
	LDR R0, =TIM3_CR1
	CMP R10, #0
	MOV R1, #0x01
	STR R1, [R0]                 ; Enable counter

	LDR R0, = TIM3_CCER
	MOV R1, #0x0100 
	STR R1, [R0]                 ; Enable channel 3 output
	B end_play_note
	
nothing_pressed
	LDR R0, =TIM3_CCR3
	MOV R2, #0
	STR R2, [R0]                 ; Set duty cycle to 0

	; Stop PWM timer
	LDR R0, =TIM3_CR1
	MOV R1, #0x00
	STR R1, [R0]                 ; Disable counter
	
	LDR R0, = TIM3_CCER
	MOV R1, #0
	STR R1, [R0]                 ; Disable channel output
	
end_play_note
	POP {R6,R5,R4,R3,R2,R1,R0}
	BX LR
	
duty_cycle
	TST R10, #(1<<3)             ; Check duty_cycle down button
	SUBNE R8, R8, #1             ; Decrease duty_cycle
	
	TST R10, #(1<<4)             ; Check duty_cycle up button
	ADDNE R8, R8, #1             ; Increase duty_cycle

	BX LR
	
octave
	TST R10, #(1<<1)             ; Check octave 0 button
	MOVNE R9, #0                 ; Set to octave 0
	
	TST R10, #(1<<2)             ; Check octave 1 button
	MOVNE R9, #1                 ; Set to octave 1
	
	BX LR
	
update_lcd
	PUSH {LR, R0-R10}
    MOV R4, #0x84                ; Position cursor at octave display
	BL lcd_command
	
    ; Print octave value (0 or 1)
    ADD R4, R9, #'0'
    BL lcd_data

	MOV R4, #0x8D                ; Position cursor at duty_cycle display
	BL lcd_command
	
    ; Print duty_cycle percentage (0-100%)
    MOV R0, #5
	MUL R0, R8, R0               ; Convert to percentage
    BL PrintUnsignedNumber

    POP {R0-R10, LR}
    BX LR
	
initialize_lcd
    PUSH {LR, R0-R10}
    MOV R4, #0x80                ; Set cursor to start of first line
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
    ADD R4, R9, #'0'
    BL lcd_data

    ; Display "duty_cycle: "
    MOV R4, #' '
    BL lcd_data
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

    ; Display duty_cycle percentage (0-100%)
    MOV R0, #5
	MUL R0, R8, R0
    BL PrintUnsignedNumber

    MOV R4, #'%'
    BL lcd_data

    POP {R0-R10, LR}
    BX LR
	
PrintUnsignedNumber
    PUSH {LR, R1-R3}

    MOV R1, #10
    UDIV R2, R0, R1      ; Calculate tens digit
    MLS  R3, R2, R1, R0  ; Calculate units digit

    CMP R2, #0           ; Check if tens digit is zero
    BEQ skip_tens
    ADD R4, R2, #'0'     ; Convert to ASCII
    BL lcd_data

skip_tens
    ADD R4, R3, #'0'     ; Convert units to ASCII
    BL lcd_data

    POP {R1-R3, LR}
    BX LR
	
potentiometer
    PUSH {LR,R0,R1,R2}
    LDR R0,=ADC1_CR2
    LDR R1,[R0]
    ORR R1,R1,#0x01      ; Start ADC conversion
    STR R1,[R0]
    
    LDR R0,=ADC1_SR      ; Status register
wait_conversion
	LDR R1,[R0]
    TST R1,#0x02         ; Check EOC (End of Conversion) flag
    BEQ wait_conversion
    
    LDR R0,=ADC1_DR      ; Read conversion result
    LDR R1,[R0]
    MOV R0,#16
    UDIV R7,R1,R0        ; Scale to 0-255 for pitch bend
    POP {R2,R1,R0,LR}
    BX LR
	
	END