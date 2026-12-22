NUM_FIX16_DIV2_TESTS = 8

Test_FIX16_DIV2:
        lda     #<FIX16_DIV2_TEST_DATA
        sta     FIX16_A_PTR
        sta     FIX16_B_PTR
        lda     #>FIX16_DIV2_TEST_DATA
        sta     FIX16_A_PTR + 1
        sta     FIX16_B_PTR + 1
        lda     #<FIX16_C
        sta     FIX16_RESULT_PTR
        lda     #>FIX16_C
        sta     FIX16_RESULT_PTR + 1

        lda     #<FIX16_DIV2_EXPECTED
        sta     FIX_EXPECTED_RESULT_PTR
        lda     #>FIX16_DIV2_EXPECTED
        sta     FIX_EXPECTED_RESULT_PTR + 1

        lda     #<TestFix16Div2
        sta     Test_Fix16_Routine
        lda     #>TestFix16Div2
        sta     Test_Fix16_Routine + 1

        lda     #'D'
        sta     Test_Fix16_Name
        lda     #'I'
        sta     Test_Fix16_Name + 1
        lda     #'V'
        sta     Test_Fix16_Name + 2
        lda     #'2'
        sta     Test_Fix16_Name + 3
        
        lda     #NUM_FIX16_DIV2_TESTS
        sta     FIX16_NUM_TESTS
        jmp     Test_FIX16

TestFix16Div2:
        ldy     #0
@copyData
        lda     (FIX16_A_PTR),y
        sta     FIX16_C, y
        iny
        cpy     #$04
        bne     @copyData
        
        lda     #<FIX16_C
        sta     FIX16_A_PTR
        lda     #>FIX16_C
        sta     FIX16_A_PTR + 1
        jsr     FIX16_DIV2
        lda     FIX16_B_PTR
        sta     FIX16_A_PTR
        lda     FIX16_B_PTR + 1
        sta     FIX16_A_PTR + 1
        rts
        
TESTDATA  .ds 4

FIX16_DIV2_TEST_DATA:
    .word $0000, $0000    ; 0
    .word $0000, $0001    ; 1
    .word $0000, $FFFF    ; -1
    .word $0000, $0002    ; 2
    .word $0000, $FFFE    ; -2
    .word $8000, $0000    ; 0.5
    .word $8000, $FFFF    ; -0.5
    .word $0000, $7FFF    ; 32767
    
FIX16_DIV2_EXPECTED:
    .word $0000, $0000    ; 0
    .word $8000, $0000    ; 0.5
    .word $8000, $FFFF    ; -0.5
    .word $0000, $0001    ; 1
    .word $0000, $FFFF    ; -1
    .word $4000, $0000    ; 0.25
    .word $C000, $FFFF    ; -0.25
    .word $8000, $3FFF    ; 16383.5
    