
;============================================================================
; FIX16_CMP TEST
;
; FIX16_CMP:
;   C = 1 when A >= B (signed comparison)
;   C = 0 when A < B
;
;============================================================================

Test_FIX16_CMP:

            ; Set operand A pointer
            lda     #<FIX16_CMP_term_a
            sta     FIX16_A_PTR
            lda     #>FIX16_CMP_term_a
            sta     FIX16_A_PTR + 1

            ; Set operand B pointer
            lda     #<FIX16_CMP_term_b
            sta     FIX16_B_PTR
            lda     #>FIX16_CMP_term_b
            sta     FIX16_B_PTR + 1

            ; Set display result pointer
            lda     #<FIX16_C
            sta     FIX16_RESULT_PTR
            lda     #>FIX16_C
            sta     FIX16_RESULT_PTR + 1

            ; Set expected result pointer
            lda     #<FIX16_CMP_expected
            sta     FIX_EXPECTED_RESULT_PTR
            lda     #>FIX16_CMP_expected
            sta     FIX_EXPECTED_RESULT_PTR + 1

            ; Set test name
            lda     #'C'
            sta     Test_Fix16_Name
            lda     #'M'
            sta     Test_Fix16_Name + 1
            lda     #'P'
            sta     Test_Fix16_Name + 2
            lda     #' '
            sta     Test_Fix16_Name + 3

            lda     #NUM_FIX16_CMP_TESTS
            sta     FIX16_NUM_TESTS

            ; Display test header
            jsr     Display_FIX16_PG

            lda     #0
            sta     FIX16_TEST_NUM

;----------------------------------------------------------------------------
; Test loop
;----------------------------------------------------------------------------

@TestLoop:

            ; Perform comparison
            jsr     FIX16_CMP

            ; Capture carry immediately after the call
            php
            pla
            and     #$01
            sta     FIX16_CMP_ACTUAL

            ; Presume test passed
            lda     #KEY_GREEN
            sta     FIX16_RESULT
            lda     #'P'
            sta     FIX16_RESULT + 1

            ; Compare actual carry with expected result
            ldy     #0
            lda     (FIX_EXPECTED_RESULT_PTR),y
            cmp     FIX16_CMP_ACTUAL
            beq     @TestPassed

            ; Test failed
            lda     #KEY_RED
            sta     FIX16_RESULT
            lda     #'F'
            sta     FIX16_RESULT + 1

@TestPassed:

            ; Convert comparison result into FIX16 for display.
            ; C = 1 -> 1.0
            ; C = 0 -> 0.0

            lda     #0
            sta     FIX16_C
            sta     FIX16_C + 1
            sta     FIX16_C + 2
            sta     FIX16_C + 3

            lda     FIX16_CMP_ACTUAL
            beq     @DisplayResult

            lda     #1
            sta     FIX16_C + 2

@DisplayResult:

            ; Copy operands and result into display variables
            jsr     CopyFix16Terms

            ; Display test case
            jsr     Test_FIX16_Display_Terms

            ; Next test
            inc     FIX16_TEST_NUM
            lda     FIX16_TEST_NUM
            cmp     FIX16_NUM_TESTS
            beq     @TestDone

            ; Advance operand A pointer by 4
            clc
            lda     FIX16_A_PTR
            adc     #4
            sta     FIX16_A_PTR
            lda     FIX16_A_PTR + 1
            adc     #0
            sta     FIX16_A_PTR + 1

            ; Advance operand B pointer by 4
            clc
            lda     FIX16_B_PTR
            adc     #4
            sta     FIX16_B_PTR
            lda     FIX16_B_PTR + 1
            adc     #0
            sta     FIX16_B_PTR + 1

            ; Advance expected result pointer by 1
            inc     FIX_EXPECTED_RESULT_PTR
            bne     @TestLoop
            inc     FIX_EXPECTED_RESULT_PTR + 1

            jmp     @TestLoop

@TestDone:
            jsr     Getkey
            rts


;============================================================================
; FIX16_CMP TEST DATA
;============================================================================

NUM_FIX16_CMP_TESTS = 15

;----------------------------------------------------------------------------
; Operand A
;----------------------------------------------------------------------------

FIX16_CMP_term_a:

            .word   $8000, $0001    ; [0]  +1.5000
            .word   $4000, $0001    ; [1]  +1.2500
            .word   $8000, $fffe    ; [2]  -1.5000
            .word   $8000, $fffd    ; [3]  -2.5000
            .word   $8000, $0001    ; [4]  +1.5000
            .word   $8000, $fffe    ; [5]  -1.5000
            .word   $0000, $0000    ; [6]   0.0000
            .word   $0000, $0000    ; [7]   0.0000
            .word   $0000, $0000    ; [8]   0.0000
            .word   $4000, $0000    ; [9]  +0.2500
            .word   $c000, $ffff    ; [10] -0.2500
            .word   $0000, $ffff    ; [11] -1.0000
            .word   $0000, $0001    ; [12] +1.0000
            .word   $ffff, $7fff    ; [13] +32767.99998
            .word   $0000, $8000    ; [14] -32768.0000


;----------------------------------------------------------------------------
; Operand B
;----------------------------------------------------------------------------

FIX16_CMP_term_b:

            .word   $4000, $0001    ; [0]  +1.2500
            .word   $8000, $0001    ; [1]  +1.5000
            .word   $8000, $fffd    ; [2]  -2.5000
            .word   $8000, $fffe    ; [3]  -1.5000
            .word   $8000, $0001    ; [4]  +1.5000
            .word   $8000, $fffe    ; [5]  -1.5000
            .word   $0000, $0000    ; [6]   0.0000
            .word   $4000, $0000    ; [7]  +0.2500
            .word   $c000, $ffff    ; [8]  -0.2500
            .word   $0000, $0000    ; [9]   0.0000
            .word   $0000, $0000    ; [10]  0.0000
            .word   $ffff, $fffe    ; [11] -1.000015
            .word   $0001, $0001    ; [12] +1.000015
            .word   $0000, $8000    ; [13] -32768.0000
            .word   $ffff, $7fff    ; [14] +32767.99998


;----------------------------------------------------------------------------
; Expected carry result
;
; 1 = A >= B
; 0 = A < B
;----------------------------------------------------------------------------

FIX16_CMP_expected:

            .byte   1               ; [0]  +1.50 >= +1.25
            .byte   0               ; [1]  +1.25 <  +1.50
            .byte   1               ; [2]  -1.50 >= -2.50
            .byte   0               ; [3]  -2.50 <  -1.50
            .byte   1               ; [4]  Equal positive
            .byte   1               ; [5]  Equal negative
            .byte   1               ; [6]  Zero == zero
            .byte   0               ; [7]  Zero < positive
            .byte   1               ; [8]  Zero > negative
            .byte   1               ; [9]  Positive > zero
            .byte   0               ; [10] Negative < zero
            .byte   1               ; [11] -1.0 > -1.000015
            .byte   0               ; [12] +1.0 < +1.000015
            .byte   1               ; [13] Maximum > minimum
            .byte   0               ; [14] Minimum < maximum


;----------------------------------------------------------------------------
; Test workspace
;----------------------------------------------------------------------------

FIX16_CMP_ACTUAL:
            .byte   0
