            Test_Fix16_Routine = Test_FIX16@Test_FIX16_Loop + 1
            
Test_FIX16:
            ; load splash screen
            jsr     Display_FIX16_PG

            ; initalize test number
            lda     #0
            sta     FIX16_TEST_NUM

@Test_FIX16_Loop: 
           
            ; perform the operation
            jsr     $0000

            ; Check the results
            ; Presume passed
            lda     #KEY_GREEN
            sta     FIX16_RESULT
            lda     #'P'
            sta     FIX16_RESULT + 1

            ; check each of the 4 bytes of the result
            ldy     #0
            
@Test_FIX16_Result_Loop:
            lda     (FIX_EXPECTED_RESULT_PTR), y
            cmp     (FIX16_RESULT_PTR), y
            beq     @Test_FIX16_Match

            ; FAIL!!!!!
            lda     #KEY_RED
            sta     FIX16_RESULT
            lda     #'F'
            sta     FIX16_RESULT + 1
            
            ; EXIT no need to check more
            jmp     @Test_FIX16_Display_Result

@Test_FIX16_Match:
            ; increment to check the next byte of the result
            iny
            cpy     #4
            bne     @Test_FIX16_Result_Loop

; Display the result of this test
@Test_FIX16_Display_Result:
            ; copy the parameters to local terms for display
            jsr     CopyFix16Terms
            jsr     Test_FIX16_Display_Terms

            ; go to the next test case
            inc     FIX16_TEST_NUM
            lda     FIX16_TEST_NUM
            cmp     FIX16_NUM_TESTS
            ; if we are done the exit
            beq     @Test_FIX16_Done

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

            jmp     @Test_FIX16_Loop

@Test_FIX16_Done:
            jsr    GetKey
            rts

Display_FIX16_PG:
            lda     #<Test_FIX16_PG
            sta     TXPTR
            lda     #>Test_FIX16_PG
            sta     TXPTR + 1
            jsr     DisplayPage
            rts

Test_FIX16_Display_Terms:
            lda     #<Test_FIX16_TERM_PG
            sta     TXPTR
            lda     #>Test_FIX16_TERM_PG
            sta     TXPTR + 1
            jsr     DisplayPage
            rts

FIX16_TEST_NUM:
            .byte   0
FIX16_NUM_TESTS 
            .byte 1


Test_FIX16_PG:
            .byte   BRD_C, COLOR_GREEN
            .byte   SCR_C, COLOR_BLUE
            .byte   CLS
            .byte   STRING, KEY_YELLOW, KEY_REVERSE_ON, "FIX16 ", 0
            .byte   STRING, 
Test_Fix16_Name:            
            .byte   "      TEST", KEY_REVERSE_OFF, 0
            .byte   NEXTROW
            .byte   NEXTROW
            .byte   STRING, KEY_YELLOW, "FIX A",0
            .byte   TAB, 7
            .byte   STRING, "FIX B",0
            .byte   TAB, 18
            .byte   STRING, "RESULT",0
            .byte   ENDPAGE

Test_FIX16_TERM_PG:
            .byte   NEXTROW
            .byte   STRING, KEY_WHITE, 0
            .byte   FIX16
            .word   FIX16_A
            .byte   TAB, 7
            .byte   FIX16
            .word   FIX16_B
            .byte   TAB, 18
            .byte   FIX16
            .word   FIX16_C
            .byte   TAB, 27
            .byte   STRING

FIX16_RESULT:
            .byte   KEY_WHITE, "P", KEY_WHITE, 0

            .byte   ENDPAGE

CopyFix16Terms:
            ldy     #0
CopyFix16Terms_Loop:
            lda     (FIX16_A_PTR), y
            sta     FIX16_A, y
            lda     (FIX16_B_PTR), y
            sta     FIX16_B, y
            lda     (FIX16_RESULT_PTR), y
            sta     FIX16_C, y
            iny
            cpy     #4
            bne     CopyFix16Terms_Loop
            rts
