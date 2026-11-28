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
            ldx     #0
            lda     #0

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
