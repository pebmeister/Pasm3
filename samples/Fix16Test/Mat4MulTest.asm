;============================================================================
; MAT4_MUL TEST
;============================================================================

Test_MAT4_MUL:
            ;------------------------------------
            ; Perform A * B -> C
            ;------------------------------------

            ; CALL_MAT4_MUL MAT4_TEST_A, MAT4_TEST_B, MAT4_TEST_RESULT
            lda     #<MAT4_MUL_term_a
            sta     MAT4_A_PTR
            lda     #>MAT4_MUL_term_a
            sta     MAT4_A_PTR + 1
            lda     #<MAT4_MUL_term_b
            sta     MAT4_B_PTR
            lda     #>MAT4_MUL_term_b
            sta     MAT4_B_PTR + 1
            lda     #<MAT4_TEST_RESULT
            sta     MAT4_C_PTR
            lda     #>MAT4_TEST_RESULT
            sta     MAT4_C_PTR + 1
            jsr     MAT4_MUL

            ;------------------------------------
            ; Compare all 16 matrix elements
            ;------------------------------------

            lda     #<MAT4_TEST_RESULT
            sta     MAT4_A_PTR
            lda     #>MAT4_TEST_RESULT
            sta     MAT4_A_PTR + 1

            lda     #<MAT4_TEST_EXPECTED
            sta     MAT4_B_PTR
            lda     #>MAT4_TEST_EXPECTED
            sta     MAT4_B_PTR + 1
            ldx     #0              ; add this so X always starts at 0
@Check:
            ldy     #0

            lda     (MAT4_A_PTR),y
            cmp     (MAT4_B_PTR),y
            bne     @Fail

            iny
            lda     (MAT4_A_PTR),y
            cmp     (MAT4_B_PTR),y
            bne     @Fail

            iny
            lda     (MAT4_A_PTR),y
            cmp     (MAT4_B_PTR),y
            bne     @Fail

            iny
            lda     (MAT4_A_PTR),y
            cmp     (MAT4_B_PTR),y
            bne     @Fail

            ; Next 32-bit matrix element
            clc
            lda     MAT4_A_PTR
            adc     #4
            sta     MAT4_A_PTR
            bcc     @ResultNoCarry
            inc     MAT4_A_PTR + 1

@ResultNoCarry:
            clc
            lda     MAT4_B_PTR
            adc     #4
            sta     MAT4_B_PTR
            bcc     @ExpectedNoCarry
            inc     MAT4_B_PTR + 1

@ExpectedNoCarry:
            inx
            cpx     #16
            bne     @Check

            ;------------------------------------
            ; PASS
            ;------------------------------------

            lda     #'P'
            sta     Test_MAT4_RESULT
            jmp     @TestDone

@Fail:
            lda     #'F'
            sta     Test_MAT4_RESULT

@TestDone
            jsr     Display_MAT4_PG
            rts

Display_MAT4_PG:
            lda     #<Test_MAT4_PG
            sta     TXPTR
            lda     #>Test_MAT4_PG
            sta     TXPTR + 1
            jsr     DisplayPage
            rts

Test_MAT4_PG:
            .byte   BRD_C, COLOR_GREEN
            .byte   SCR_C, COLOR_BLUE
            .byte   CLS
            .byte   STRING, KEY_YELLOW, KEY_REVERSE_ON, "MAT4 MUL TEST", KEY_REVERSE_OFF, " ", 0
            .byte   STRING, 
Test_MAT4_RESULT:            
            .byte   "  ", 0
            .byte   NEXTROW

MAT4_MUL_term_a:
            .word   $0000,$0001       ; 1.0
            .word   $0000,$0002       ; 2.0
            .word   $0000,$0003       ; 3.0
            .word   $0000,$0004       ; 4.0

            .word   $0000,$0005       ; 5.0
            .word   $0000,$0006       ; 6.0
            .word   $0000,$0007       ; 7.0
            .word   $0000,$0008       ; 8.0

            .word   $0000,$0009       ; 9.0
            .word   $0000,$000a       ; 10.0
            .word   $0000,$000b       ; 11.0
            .word   $0000,$000c       ; 12.0

            .word   $0000,$000d       ; 13.0
            .word   $0000,$000e       ; 14.0
            .word   $0000,$000f       ; 15.0
            .word   $0000,$0010       ; 16.0

MAT4_MUL_term_b:
            .word   $0000,$0010       ; 16.0
            .word   $0000,$000f       ; 15.0
            .word   $0000,$000e       ; 14.0
            .word   $0000,$000d       ; 13.0

            .word   $0000,$000c       ; 12.0
            .word   $0000,$000b       ; 11.0
            .word   $0000,$000a       ; 10.0
            .word   $0000,$0009       ; 9.0

            .word   $0000,$0008       ; 8.0
            .word   $0000,$0007       ; 7.0
            .word   $0000,$0006       ; 6.0
            .word   $0000,$0005       ; 5.0

            .word   $0000,$0004       ; 4.0
            .word   $0000,$0003       ; 3.0
            .word   $0000,$0002       ; 2.0
            .word   $0000,$0001       ; 1.0

MAT4_TEST_EXPECTED:
            .word   $0000,$0050       ; 80.0
            .word   $0000,$0046       ; 70.0
            .word   $0000,$003c       ; 60.0
            .word   $0000,$0032       ; 50.0

            .word   $0000,$00f0       ; 240.0
            .word   $0000,$00d6       ; 214.0
            .word   $0000,$00bc       ; 188.0
            .word   $0000,$00a2       ; 162.0

            .word   $0000,$0190       ; 400.0
            .word   $0000,$0166       ; 358.0
            .word   $0000,$013c       ; 316.0
            .word   $0000,$0112       ; 274.0

            .word   $0000,$0230       ; 560.0
            .word   $0000,$01f6       ; 502.0
            .word   $0000,$01bc       ; 444.0
            .word   $0000,$0182       ; 386.0
        
MAT4_TEST_RESULT:
            .word   $0000,$0000
            .word   $0000,$0000
            .word   $0000,$0000
            .word   $0000,$0000

            .word   $0000,$0000
            .word   $0000,$0000
            .word   $0000,$0000
            .word   $0000,$0000

            .word   $0000,$0000
            .word   $0000,$0000
            .word   $0000,$0000
            .word   $0000,$0000

            .word   $0000,$0000
            .word   $0000,$0000
            .word   $0000,$0000
            .word   $0000,$0000
