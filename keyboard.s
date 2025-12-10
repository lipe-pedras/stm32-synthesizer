        ; -----------------------------------------
        ; keyboard.s
        ; Rotinas de leitura do teclado
        ; -----------------------------------------

        EXPORT read_keyboard

        ; Importa endereços usados no arquivo
        IMPORT GPIOA_IDR
        IMPORT GPIOB_IDR
        IMPORT GPIOC_IDR

        AREA keyboard, CODE, READONLY

; -----------------------------------------------------
; Function: read_keyboard
; Return: R0 = stable state of the 17 buttons (bitmask)
; Debounce ~5 ms (manual)
; -----------------------------------------------------
read_keyboard
    PUSH {LR, R4}

read1
    BL read_raw_keys     ; R0 = raw read
    MOV R4, R10          ; store first read

    BL debounce_delay

    BL read_raw_keys     ; R0 = second read

    CMP R10, R4
    BNE read1            ; if different, bounce ? retry

    POP {LR, R4}
    BX LR


; -----------------------------------------------------
; Function: read_raw_keys
; Leitura direta nos registradores GPIO
; Retorna R0 com o bitmask final (usa R10 internamente)
; -----------------------------------------------------
read_raw_keys
    PUSH {R1-R3}

    MOV R10, #0       ; reset bitmask

    ; ----- GPIOA -----
    LDR R1, =GPIOA_IDR
    LDR R2, [R1]

    TST R2, #(1<<3)
    ORREQ R10, R10, #(1<<8)

    TST R2, #(1<<4)
    ORREQ R10, R10, #(1<<9)

    TST R2, #(1<<7)
    ORREQ R10, R10, #(1<<14)

    ; ----- GPIOB -----
    LDR R1, =GPIOB_IDR
    LDR R2, [R1]

    TST R2, #(1<<3)
    ORREQ R10, R10, #(1<<7)

    TST R2, #(1<<4)
    ORREQ R10, R10, #(1<<6)

    TST R2, #(1<<5)
    ORREQ R10, R10, #(1<<5)

    TST R2, #(1<<8)
    ORREQ R10, R10, #(1<<10)

    TST R2, #(1<<9)
    ORREQ R10, R10, #(1<<11)

    TST R2, #(1<<10)
    ORREQ R10, R10, #(1<<13)

    TST R2, #(1<<11)
    ORREQ R10, R10, #(1<<12)

    TST R2, #(1<<12)
    ORREQ R10, R10, #(1<<1)

    TST R2, #(1<<13)
    ORREQ R10, R10, #(1<<2)

    TST R2, #(1<<14)
    ORREQ R10, R10, #(1<<3)

    TST R2, #(1<<15)
    ORREQ R10, R10, #(1<<4)

    ; ----- GPIOC -----
    LDR R1, =GPIOC_IDR
    LDR R2, [R1]

    TST R2, #(1<<15)
    ORREQ R10, R10, #(1<<15)

    TST R2, #(1<<14)
    ORREQ R10, R10, #(1<<16)

    TST R2, #(1<<13)
    ORREQ R10, R10, #(1<<17)

    POP {R1-R3}
    BX LR


; -----------------------------------------------------
; debounce_delay — 5 ms
; -----------------------------------------------------
debounce_delay
    PUSH {LR, R0}
    LDR R0, =360000

loop_delay_debounce
    SUBS R0, R0, #1
    BNE loop_delay_debounce

    POP {LR, R0}
    BX LR

        END
