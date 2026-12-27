;============================================================================
; FIX16_ADD
; Computes: (FIX16_RESULT_PTR) = (FIX16_A_PTR) + (FIX16_B_PTR)
; Uses php/plp so cpy #4 does not overwrite the borrow (Carry) flag.
; Leaves final borrow flag intact on exit (C = 1 means no unsigned borrow).
;============================================================================
FIX16_ADD:
            clc
            php                     ; initial C = 0 on stack
            ldy     #0
@FIX16_ADD_LOOP:
            plp                     ; restore carry for this byte
            lda     (FIX16_A_PTR), y
            adc     (FIX16_B_PTR), y
            sta     (FIX16_RESULT_PTR), y
            php                     ; save carry before cpy clobbers it
            iny
            cpy     #4
            bne     @FIX16_ADD_LOOP
            plp                     ; pop final carry (also leaves C accurate on exit!)
            rts
            
;============================================================================
; FIX16_SUB
; Computes: (FIX16_RESULT_PTR) = (FIX16_A_PTR) - (FIX16_B_PTR)
; Uses php/plp so cpy #4 does not overwrite the borrow (Carry) flag.
; Leaves final borrow flag intact on exit (C = 1 means no unsigned borrow).
;============================================================================
FIX16_SUB:
            sec                     ; initial borrow = 0 (C = 1 on 6502)
            php                     ; push initial C = 1 onto stack
            ldy     #0
@FIX16_SUB_LOOP:
            plp                     ; restore borrow flag for this byte
            lda     (FIX16_A_PTR), y
            sbc     (FIX16_B_PTR), y
            sta     (FIX16_RESULT_PTR), y
            php                     ; save borrow flag before cpy clobbers it
            iny
            cpy     #4
            bne     @FIX16_SUB_LOOP
            plp                     ; pop final borrow flag (leaves C accurate on exit)
            rts
            
;********************************************
;* FIX16_MUL
;*
;* Signed 16.16 fixed-point multiplication
;*
;* Inputs:
;*   FIX16_A_PTR      -> operand A (4 bytes)
;*   FIX16_B_PTR      -> operand B (4 bytes)
;*   FIX16_RESULT_PTR -> destination (4 bytes)
;*
;* Uses the original 32-iteration shift/add
;* algorithm.
;*
;* Source operands are preserved.
;********************************************

FIX16_MUL:
            ; Copy operand A to working storage
            ldy     #0
            lda     (FIX16_A_PTR),y
            sta     FIX16_WORK_A
            iny
            lda     (FIX16_A_PTR),y
            sta     FIX16_WORK_A+1
            iny
            lda     (FIX16_A_PTR),y
            sta     FIX16_WORK_A+2
            iny
            lda     (FIX16_A_PTR),y
            sta     FIX16_WORK_A+3

            ; Copy operand B to working storage
            ldy     #0
            lda     (FIX16_B_PTR),y
            sta     FIX16_WORK_B
            iny
            lda     (FIX16_B_PTR),y
            sta     FIX16_WORK_B+1
            iny
            lda     (FIX16_B_PTR),y
            sta     FIX16_WORK_B+2
            iny
            lda     (FIX16_B_PTR),y
            sta     FIX16_WORK_B+3

            ; Determine result sign
            lda     #0
            sta     FIX16_SIGN

            ; If A is negative, negate working A
            lda     FIX16_WORK_A+3
            bpl     @F16M_CheckB

            inc     FIX16_SIGN

            lda     #0
            sec
            sbc     FIX16_WORK_A
            sta     FIX16_WORK_A
            lda     #0
            sbc     FIX16_WORK_A+1
            sta     FIX16_WORK_A+1
            lda     #0
            sbc     FIX16_WORK_A+2
            sta     FIX16_WORK_A+2
            lda     #0
            sbc     FIX16_WORK_A+3
            sta     FIX16_WORK_A+3

@F16M_CheckB:

            ; If B is negative, negate working B
            lda     FIX16_WORK_B+3
            bpl     @F16M_Start

            lda     FIX16_SIGN
            eor     #1
            sta     FIX16_SIGN

            lda     #0
            sec
            sbc     FIX16_WORK_B
            sta     FIX16_WORK_B
            lda     #0
            sbc     FIX16_WORK_B+1
            sta     FIX16_WORK_B+1
            lda     #0
            sbc     FIX16_WORK_B+2
            sta     FIX16_WORK_B+2
            lda     #0
            sbc     FIX16_WORK_B+3
            sta     FIX16_WORK_B+3

@F16M_Start:

            ; Clear product accumulator
            lda     #0
            sta     FIX16_WORK_RESULT
            sta     FIX16_WORK_RESULT+1
            sta     FIX16_WORK_RESULT+2
            sta     FIX16_WORK_RESULT+3

            ldx     #32

@F16M_MulLoop:

            ; Shift multiplier right.
            ; Carry indicates whether to add A.
            lda     FIX16_WORK_B
            lsr
            bcc     @F16M_NoAdd

            clc
            lda     FIX16_WORK_RESULT
            adc     FIX16_WORK_A
            sta     FIX16_WORK_RESULT
            lda     FIX16_WORK_RESULT+1
            adc     FIX16_WORK_A+1
            sta     FIX16_WORK_RESULT+1
            lda     FIX16_WORK_RESULT+2
            adc     FIX16_WORK_A+2
            sta     FIX16_WORK_RESULT+2
            lda     FIX16_WORK_RESULT+3
            adc     FIX16_WORK_A+3
            sta     FIX16_WORK_RESULT+3

@F16M_NoAdd:

            ; Shift combined 64-bit product/multiplier
            lsr     FIX16_WORK_RESULT+3
            ror     FIX16_WORK_RESULT+2
            ror     FIX16_WORK_RESULT+1
            ror     FIX16_WORK_RESULT
            ror     FIX16_WORK_B+3
            ror     FIX16_WORK_B+2
            ror     FIX16_WORK_B+1
            ror     FIX16_WORK_B

            dex
            bne     @F16M_MulLoop

            ; Extract the 16.16 result
            lda     FIX16_WORK_RESULT+1
            sta     FIX16_WORK_RESULT+3
            lda     FIX16_WORK_RESULT
            sta     FIX16_WORK_RESULT+2
            lda     FIX16_WORK_B+3
            sta     FIX16_WORK_RESULT+1
            lda     FIX16_WORK_B+2
            sta     FIX16_WORK_RESULT

            ; Negate result if signs differed
            lda     FIX16_SIGN
            beq     @F16M_StoreResult

            lda     #0
            sec
            sbc     FIX16_WORK_RESULT
            sta     FIX16_WORK_RESULT
            lda     #0
            sbc     FIX16_WORK_RESULT+1
            sta     FIX16_WORK_RESULT+1
            lda     #0
            sbc     FIX16_WORK_RESULT+2
            sta     FIX16_WORK_RESULT+2
            lda     #0
            sbc     FIX16_WORK_RESULT+3
            sta     FIX16_WORK_RESULT+3

@F16M_StoreResult:

            ; Copy result to caller's destination
            ldy     #0
            lda     FIX16_WORK_RESULT
            sta     (FIX16_RESULT_PTR),y
            iny
            lda     FIX16_WORK_RESULT+1
            sta     (FIX16_RESULT_PTR),y
            iny
            lda     FIX16_WORK_RESULT+2
            sta     (FIX16_RESULT_PTR),y
            iny
            lda     FIX16_WORK_RESULT+3
            sta     (FIX16_RESULT_PTR),y

            rts

;********************************************
;* FIX16_DIV                                *
;* Signed 16.16 division                    *
;*                                          *
;* A / B = RESULT                           *
;*                                          *
;* Inputs:                                  *
;*   FIX16_A_PTR      -> Dividend           *
;*   FIX16_B_PTR      -> Divisor            *
;*   FIX16_RESULT_PTR -> Result             *
;*                                          *
;* Zero Page (9 bytes):                     *
;*   DIV_REM          .ds  5                *
;*   DIV_QUOT         .ds  4                *
;*                                          *
;* Normal RAM (10 bytes):                   *
;*   @DIV_A_ABS        .ds 4                 *
;*   @DIV_B_ABS        .ds 4                 *
;*   @DIV_SIGN         .ds 1                 *
;*   @DIV_CARRY        .ds 1                 *
;********************************************

FIX16_DIV:
            ;------------------------------------
            ; Determine result sign
            ;------------------------------------
            lda     #0
            sta     @DIV_SIGN

            ldy     #3
            lda     (FIX16_A_PTR),y
            and     #$80
            sta     @DIV_SIGN

            lda     (FIX16_B_PTR),y
            and     #$80
            beq     @SignReady

            lda     @DIV_SIGN
            eor     #$80
            sta     @DIV_SIGN

@SignReady:
            ;------------------------------------
            ; Copy |Dividend| into RAM
            ;------------------------------------
            ldy     #0
@CopyDividend:
            lda     (FIX16_A_PTR),y
            sta     @DIV_A_ABS,y
            iny
            cpy     #4
            bne     @CopyDividend

            lda     @DIV_A_ABS+3
            bpl     @DividendReady

            sec
            lda     #0
            sbc     @DIV_A_ABS
            sta     @DIV_A_ABS
            lda     #0
            sbc     @DIV_A_ABS+1
            sta     @DIV_A_ABS+1
            lda     #0
            sbc     @DIV_A_ABS+2
            sta     @DIV_A_ABS+2
            lda     #0
            sbc     @DIV_A_ABS+3
            sta     @DIV_A_ABS+3

@DividendReady:
            ;------------------------------------
            ; Copy |Divisor| into RAM
            ;------------------------------------
            ldy     #0
@CopyDivisor:
            lda     (FIX16_B_PTR),y
            sta     @DIV_B_ABS,y
            iny
            cpy     #4
            bne     @CopyDivisor

            lda     @DIV_B_ABS+3
            bpl     @DivisorReady

            sec
            lda     #0
            sbc     @DIV_B_ABS
            sta     @DIV_B_ABS
            lda     #0
            sbc     @DIV_B_ABS+1
            sta     @DIV_B_ABS+1
            lda     #0
            sbc     @DIV_B_ABS+2
            sta     @DIV_B_ABS+2
            lda     #0
            sbc     @DIV_B_ABS+3
            sta     @DIV_B_ABS+3

@DivisorReady:
            ;------------------------------------
            ; Division by zero check
            ;------------------------------------
            lda     @DIV_B_ABS
            ora     @DIV_B_ABS+1
            ora     @DIV_B_ABS+2
            ora     @DIV_B_ABS+3
            bne     @InitState
            jmp     @DivZero

@InitState:
            ;------------------------------------
            ; Clear remainder (5) and quotient (4)
            ;------------------------------------
            lda     #0
            sta     DIV_REM
            sta     DIV_REM+1
            sta     DIV_REM+2
            sta     DIV_REM+3
            sta     DIV_REM+4
            sta     DIV_QUOT
            sta     DIV_QUOT+1
            sta     DIV_QUOT+2
            sta     DIV_QUOT+3

            ;------------------------------------
            ; Process 48 bits
            ;------------------------------------
            ldx     #48

@DivLoop:
            ; Shift next dividend bit out into Carry
            asl     @DIV_A_ABS
            rol     @DIV_A_ABS+1
            rol     @DIV_A_ABS+2
            rol     @DIV_A_ABS+3

            lda     #0
            rol
            sta     @DIV_CARRY

            ; Remainder = remainder * 2 + incoming bit
            asl     DIV_REM
            rol     DIV_REM+1
            rol     DIV_REM+2
            rol     DIV_REM+3
            rol     DIV_REM+4

            lda     DIV_REM
            ora     @DIV_CARRY
            sta     DIV_REM

            ; Shift quotient left
            asl     DIV_QUOT
            rol     DIV_QUOT+1
            rol     DIV_QUOT+2
            rol     DIV_QUOT+3

            ; Compare remainder (DIV_REM+4..0) against divisor (@DIV_B_ABS+3..0)
            lda     DIV_REM+4
            bne     @DivSubtract

            lda     DIV_REM+3
            cmp     @DIV_B_ABS+3
            bcc     @DivNext
            bne     @DivSubtract

            lda     DIV_REM+2
            cmp     @DIV_B_ABS+2
            bcc     @DivNext
            bne     @DivSubtract

            lda     DIV_REM+1
            cmp     @DIV_B_ABS+1
            bcc     @DivNext
            bne     @DivSubtract

            lda     DIV_REM
            cmp     @DIV_B_ABS
            bcc     @DivNext

@DivSubtract:
            ; Remainder -= divisor
            sec
            lda     DIV_REM
            sbc     @DIV_B_ABS
            sta     DIV_REM

            lda     DIV_REM+1
            sbc     @DIV_B_ABS+1
            sta     DIV_REM+1

            lda     DIV_REM+2
            sbc     @DIV_B_ABS+2
            sta     DIV_REM+2

            lda     DIV_REM+3
            sbc     @DIV_B_ABS+3
            sta     DIV_REM+3

            lda     DIV_REM+4
            sbc     #0
            sta     DIV_REM+4

            ; Set quotient bit 0
            lda     DIV_QUOT
            ora     #1
            sta     DIV_QUOT

@DivNext:
            dex
            bne     @DivLoop

            ;------------------------------------
            ; Apply result sign
            ;------------------------------------
            lda     @DIV_SIGN
            beq     @CopyResult

            sec
            lda     #0
            sbc     DIV_QUOT
            sta     DIV_QUOT
            lda     #0
            sbc     DIV_QUOT+1
            sta     DIV_QUOT+1
            lda     #0
            sbc     DIV_QUOT+2
            sta     DIV_QUOT+2
            lda     #0
            sbc     DIV_QUOT+3
            sta     DIV_QUOT+3

@CopyResult:
            ;------------------------------------
            ; Copy 32-bit quotient to destination
            ;------------------------------------
            ldy     #0
@CopyOutput:
            lda     DIV_QUOT,y
            sta     (FIX16_RESULT_PTR),y
            iny
            cpy     #4
            bne     @CopyOutput
            rts

@DivZero:
            ldy     #0
            lda     #0
@ClearOutput:
            sta     (FIX16_RESULT_PTR),y
            iny
            cpy     #4
            bne     @ClearOutput
            rts
@DIV_A_ABS        .ds 4
@DIV_B_ABS        .ds 4
@DIV_SIGN         .ds 1
@DIV_CARRY        .ds 1

;============================================================================
; FIX16_CMP
;
; Signed 16.16 comparison
;
; Inputs:
;       FIX16_A_PTR -> Value A
;       FIX16_B_PTR -> Value B
;
; Output:
;       C = 1  A >= B
;       C = 0  A < B
;
; Preserves both source values.
; Clobbers A and Y.
;============================================================================

FIX16_CMP:
        ldy     #3

        lda     (FIX16_A_PTR),y
        eor     (FIX16_B_PTR),y
        bmi     @DifferentSigns

        ; Same sign: compare from most significant byte.
        lda     (FIX16_A_PTR),y
        cmp     (FIX16_B_PTR),y
        bne     @Done

        dey
@Compare:
        lda     (FIX16_A_PTR),y
        cmp     (FIX16_B_PTR),y
        bne     @Done

        dey
        bpl     @Compare

        ; Values are equal.
        sec
        rts

@DifferentSigns:
        ; A negative and B positive -> A < B.
        ; A positive and B negative -> A > B.
        lda     (FIX16_A_PTR),y
        bmi     @Less

        sec
        rts

@Less:
        clc

@Done:
        rts
    
;============================================================================
; FIX16_DIV2
;
; Divide signed 16.16 value by 2.
;
; Input:
;       FIX16_A_PTR -> value
;
; Output:
;       Value divided by 2 in place.
;
; Clobbers:
;       A, Y
;============================================================================

FIX16_DIV2:
        ldy     #3
        lda     (FIX16_A_PTR),y
        cmp     #$80             ; Determine sign
        ror     a
        sta     (FIX16_A_PTR),y

        dey
@Shift:
        lda     (FIX16_A_PTR),y
        ror     a
        sta     (FIX16_A_PTR),y

        dey
        bpl     @Shift

        rts

FIX16_A:      .word   0, 0
FIX16_B:      .word   0, 0
FIX16_C:      .word   0, 0
