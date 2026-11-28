Test_FIX16_SUB:
            ; load splash screen
            jsr     Display_FIX16_SUB_PG

            ; initalize test number
            lda     #0
            sta     FIX16_SUB_TEST_NUM

            ; set up the fix16 parameters
            jsr     Init_FIX16_SUB_Terms

            ; Set the expected results ptr
            lda     #<FIX16_SUB_expected
            sta     FIX_EXPECTED_RESULT_PTR
            lda     #>FIX16_SUB_expected
            sta     FIX_EXPECTED_RESULT_PTR + 1

Test_FIX16_SUB_Loop:            
            ; perform the subtraction
            jsr     FIX16_SUB

            ; Check the results
            ; Presume passed
            lda     #KEY_GREEN
            sta     FIX16_SUB_RESULT
            lda     #'P'
            sta     FIX16_SUB_RESULT + 1

            ; check each of the 4 bytes of the result
            ldy     #0
Test_FIX16_SUB_Result_Loop:
            lda     (FIX_EXPECTED_RESULT_PTR), y
            cmp     (FIX16_RESULT_PTR), y
            beq     Test_FIX16_SUB_Match

            ; FAIL!!!!!
            lda     #KEY_RED
            sta     FIX16_SUB_RESULT
            lda     #'F'
            sta     FIX16_SUB_RESULT + 1
            
            ; EXIT no need to check more
            jmp     Test_FIX16_SUB_Display_Result

Test_FIX16_SUB_Match:
            ; increment to check the next byte of the result
            iny
            cpy     #4
            bne     Test_FIX16_SUB_Result_Loop

; Display the result of this test
Test_FIX16_SUB_Display_Result:
            ; copy the parameters to local terms for display
            jsr     CopyFix16Terms
            jsr     Test_FIX16_SUB_Display_Terms

            ; go to the next test case
            inc     FIX16_SUB_TEST_NUM
            lda     FIX16_SUB_TEST_NUM
            cmp     #NUM_FIX16_SUB_TESTS
            ; if we are done the exit
            beq     Test_FIX16_SUB_Done

            ; Increment the Parameter pointers by 4 (size of FIX16)
            clc
            lda     FIX16_A_PTR
            adc     #4
            sta     FIX16_A_PTR
            lda     FIX16_A_PTR + 1
            adc     #0
            sta     FIX16_A_PTR + 1

            clc
            lda     FIX16_B_PTR
            adc     #4
            sta     FIX16_B_PTR
            lda     FIX16_B_PTR + 1
            adc     #0
            sta     FIX16_B_PTR + 1

            clc
            lda     FIX_EXPECTED_RESULT_PTR
            adc     #4
            sta     FIX_EXPECTED_RESULT_PTR
            lda     FIX_EXPECTED_RESULT_PTR + 1
            adc     #0
            sta     FIX_EXPECTED_RESULT_PTR + 1

            lda     #<FIX16_C
            sta     FIX16_RESULT_PTR
            lda     #>FIX16_C
            sta     FIX16_RESULT_PTR + 1

            jmp     Test_FIX16_SUB_Loop

Test_FIX16_SUB_Done:
            rts

Display_FIX16_SUB_PG:
            lda     #<Test_FIX16_SUB_PG
            sta     TXPTR
            lda     #>Test_FIX16_SUB_PG
            sta     TXPTR + 1
            jsr     DisplayPage
            rts

Test_FIX16_SUB_Display_Terms:
            lda     #<Test_FIX16_SUB_TERM_PG
            sta     TXPTR
            lda     #>Test_FIX16_SUB_TERM_PG
            sta     TXPTR + 1
            jsr     DisplayPage
            rts

FIX16_SUB_TEST_NUM:
            .byte   0
 
;============================================================================
;
;FIX16_SUB Test Vectors (10 cases, Q16.16 little-endian 32-bit values)
;
; Each entry is 4 bytes (two .word directives: low word, high word).
;
;============================================================================:
            NUM_FIX16_SUB_TESTS = 10

FIX16_SUB_term_a:
            .word   $8000, $0005        ; [0] +5.5000  ($00058000)
            .word   $4000, $0002        ; [1] +2.2500  ($00024000)
            .word   $8000, $fffe        ; [2] -1.5000  ($FFFE8000)
            .word   $8000, $fffc        ; [3] -3.5000  ($FFFC8000)
            .word   $8000, $0003        ; [4] +3.5000  ($00038000)
            .word   $8000, $fffc        ; [5] -3.5000  ($FFFC8000)
            .word   $8000, $0004        ; [6] +4.5000  ($00048000)
            .word   $e000, $fff9        ; [7] -6.1250  ($FFF9E000)
            .word   $0000, $0000        ; [8]  0.0000  ($00000000)
            .word   $4000, $fff7        ; [9] -8.7500  ($FFF74000)

FIX16_SUB_term_b:
            .word   $4000, $0002        ; [0] +2.2500  ($00024000)
            .word   $8000, $0005        ; [1] +5.5000  ($00058000)
            .word   $c000, $fffd        ; [2] -2.2500  ($FFFDC000)
            .word   $c000, $fffe        ; [3] -1.2500  ($FFFEC000)
            .word   $c000, $fffe        ; [4] -1.2500  ($FFFEC000)
            .word   $4000, $0001        ; [5] +1.2500  ($00014000)
            .word   $8000, $0004        ; [6] +4.5000  ($00048000)
            .word   $e000, $fff9        ; [7] -6.1250  ($FFF9E000)
            .word   $8000, $fffd        ; [8] -2.5000  ($FFFD8000)
            .word   $0000, $0000        ; [9]  0.0000  ($00000000)

FIX16_SUB_expected:
            .word   $4000, $0003        ; [0] +3.2500  ($00034000)
            .word   $c000, $fffc        ; [1] -3.2500  ($FFFCC000)
            .word   $c000, $0000        ; [2] +0.7500  ($0000C000)
            .word   $c000, $fffd        ; [3] -2.2500  ($FFFDC000)
            .word   $c000, $0004        ; [4] +4.7500  ($0004C000)
            .word   $4000, $fffb        ; [5] -4.7500  ($FFFB4000)
            .word   $0000, $0000        ; [6]  0.0000  ($00000000)
            .word   $0000, $0000        ; [7]  0.0000  ($00000000)
            .word   $8000, $0002        ; [8] +2.5000  ($00028000)
            .word   $4000, $fff7        ; [9] -8.7500  ($FFF74000)


Test_FIX16_SUB_PG:
            .byte   BRD_C, COLOR_GREEN
            .byte   SCR_C, COLOR_BLUE
            .byte   CLS
            .byte   STRING, KEY_YELLOW, KEY_REVERSE_ON, "FIX16 SUB TEST", KEY_REVERSE_OFF, 0
            .byte   NEXTROW
            .byte   NEXTROW
            .byte   STRING, KEY_YELLOW, "FIX A",0
            .byte   TAB, 7
            .byte   STRING, "FIX B",0
            .byte   TAB, 15
            .byte   STRING, "RESULT",0
            .byte   ENDPAGE

Test_FIX16_SUB_TERM_PG:
            .byte   NEXTROW
            .byte   STRING, KEY_WHITE, 0
            .byte   FIX16
            .word   FIX16_A
            .byte   TAB, 7
            .byte   FIX16
            .word   FIX16_B
            .byte   TAB, 15
            .byte   FIX16
            .word   FIX16_C
            .byte   TAB, 25
            .byte   STRING

FIX16_SUB_RESULT:
            .byte   KEY_WHITE, "P", KEY_WHITE, 0

            .byte   ENDPAGE

Init_FIX16_SUB_Terms:
            lda     #<FIX16_SUB_term_a
            sta     FIX16_A_PTR
            lda     #>FIX16_SUB_term_a
            sta     FIX16_A_PTR + 1

            lda     #<FIX16_SUB_term_b
            sta     FIX16_B_PTR
            lda     #>FIX16_SUB_term_b
            sta     FIX16_B_PTR + 1

            lda     #<FIX16_C
            sta     FIX16_RESULT_PTR
            lda     #>FIX16_C
            sta     FIX16_RESULT_PTR + 1
            rts
