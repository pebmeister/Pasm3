;============================================================================
; MAT4_MUL TEST
;============================================================================

Test_MAT4_MUL:
            jsr     Display_MAT4_MUL_PG
            
            lda     #0
            sta     MAT4_MUL_TEST_NUM
            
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
            lda     #<MAT4_TEST_EXPECTED
            sta     MAT4_EXP_PTR
            lda     #>MAT4_TEST_EXPECTED
            sta     MAT4_EXP_PTR + 1
            
@Test_MAT4_MUL_LOOP            
            lda     #<MAT4_TEST_RESULT
            sta     MAT4_C_PTR
            lda     #>MAT4_TEST_RESULT            
            sta     MAT4_C_PTR + 1
            
            jsr     MAT4_MUL

            ;------------------------------------
            ; Compare all 16 matrix elements (64 bytes)
            ;------------------------------------

            ldy     #0
@CheckLoop:

            lda     (MAT4_C_PTR),y
            cmp     (MAT4_EXP_PTR),y
            bne     @Fail

            iny
            lda     (MAT4_C_PTR),y
            cmp     (MAT4_EXP_PTR),y
            bne     @Fail

            iny
            lda     (MAT4_C_PTR),y
            cmp     (MAT4_EXP_PTR),y
            bne     @Fail

            iny
            lda     (MAT4_C_PTR),y
            cmp     (MAT4_EXP_PTR),y
            beq     @NextTerm

@Fail            
            lda     #KEY_RED
            sta     Test_MAT4_MUL_RESULT
            lda     #'F'
            sta     Test_MAT4_MUL_RESULT + 1
            jmp     @Case_Done

@NextTerm:
            iny
            cpy     #64
            bne     @CheckLoop

            lda     #KEY_GREEN
            sta     Test_MAT4_MUL_RESULT
            lda     #'P'
            sta     Test_MAT4_MUL_RESULT + 1

@Case_Done
            jsr     Display_MAT4_MUL_Case
 
            
            inc     MAT4_MUL_TEST_NUM
            lda     MAT4_MUL_TEST_NUM
            cmp     #NUM_MAT4_MUL_TESTS
            beq     @Exit

            clc
            lda     MAT4_A_PTR
            adc     #64
            sta     MAT4_A_PTR
            bcc     @MAT4_B_Inc
            inc     MAT4_A_PTR + 1

@MAT4_B_Inc:
            clc
            lda     MAT4_B_PTR
            adc     #64
            sta     MAT4_B_PTR
            bcc     @MAT4_EXP_Inc
            inc     MAT4_B_PTR + 1

@MAT4_EXP_Inc:
            clc
            lda     MAT4_EXP_PTR
            adc     #64
            sta     MAT4_EXP_PTR
            bcc     @Inc_Ptr_done
            inc     MAT4_EXP_PTR + 1
@Inc_Ptr_done            
            jmp     @Test_MAT4_MUL_LOOP
@Exit            
            rts


Display_MAT4_MUL_PG:
            lda     #<Test_MAT4_MUL_PG
            sta     TXPTR
            lda     #>Test_MAT4_MUL_PG
            sta     TXPTR + 1
            jsr     DisplayPage
            rts

Display_MAT4_MUL_Case:    
                          
                          
            ldy     #0
            lda     (MAT4_EXP_PTR),y
            sta     M00
            iny     
            lda     (MAT4_EXP_PTR),y
            sta     M00 + 1
            iny
            lda     (MAT4_EXP_PTR),y
            sta     M01
            iny     
            lda     (MAT4_EXP_PTR),y
            sta     M01 + 1

            lda     #<Test_DISPLAY_MAT_A_PG  ; Test_MAT4_MUL_CASE_PG
            sta     TXPTR
            lda     #>Test_DISPLAY_MAT_A_PG  ; Test_MAT4_MUL_CASE_PG
            sta     TXPTR + 1
            jsr     DisplayPage
            
            jsr     GetKey
            rts


MAT4_MUL_TEST_NUM:
            .byte   0

Test_MAT4_MUL_PG:
            .byte   BRD_C, COLOR_GREEN
            .byte   SCR_C, COLOR_BLUE
            .byte   CLS
            .byte   STRING, KEY_YELLOW, KEY_REVERSE_ON, "MAT4 MUL TEST", KEY_REVERSE_OFF, 0
            .byte   NEXTROW
            .byte   ENDPAGE

Test_MAT4_MUL_CASE_PG:
            .byte   NEXTROW
            .byte   STRING, KEY_WHITE, "CASE ", 0
            .byte   STRING
Test_MAT4_MUL_RESULT:
            .byte   KEY_WHITE, "P", KEY_WHITE, 0
            .byte   ENDPAGE
            
            NUM_MAT4_MUL_TESTS = 3
            
MAT4_MUL_term_a:
            ;------------------------------------------------
            ; CASE 0
            ;------------------------------------------------
            .word $0000,$0001
            .word $0000,$0002
            .word $0000,$0003
            .word $0000,$0004
            .word $0000,$0005
            .word $0000,$0006
            .word $0000,$0007
            .word $0000,$0008
            .word $0000,$0009
            .word $0000,$000a
            .word $0000,$000b
            .word $0000,$000c
            .word $0000,$000d
            .word $0000,$000e
            .word $0000,$000f
            .word $0000,$0010

            ;------------------------------------------------
            ; CASE 1
            ;------------------------------------------------
            .word $0000,$0001
            .word $0000,$0002
            .word $ffff,$ffff       ; -1
            .word $0000,$0003

            .word $0000,$0000
            .word $ffff,$fffe       ; -2
            .word $0000,$0004
            .word $0000,$0001

            .word $0000,$0005
            .word $0000,$0000
            .word $0000,$0002
            .word $ffff,$fffd       ; -3

            .word $ffff,$ffff       ; -1
            .word $0000,$0003
            .word $0000,$0000
            .word $0000,$0002

            ;------------------------------------------------
            ; CASE 2
            ;------------------------------------------------
            .word $8000,$0001       ;  1.5
            .word $8000,$ffff       ; -0.5
            .word $0000,$0002       ;  2.0
            .word $4000,$0000       ;  0.25

            .word $0000,$fffe       ; -2.0
            .word $4000,$0001       ;  1.25
            .word $8000,$0000       ;  0.5
            .word $0000,$ffff       ; -1.0

            .word $c000,$0000       ;  0.75
            .word $c000,$fffd       ; -2.25
            .word $8000,$0001       ;  1.5
            .word $0000,$0000       ;  0

            .word $0000,$ffff       ; -1.0
            .word $8000,$0000       ;  0.5
            .word $c000,$ffff       ; -0.25
            .word $0000,$0002       ;  2.0
            
MAT4_MUL_term_b:
            ;------------------------------------------------
            ; CASE 0
            ;------------------------------------------------
            .word $0000,$0010
            .word $0000,$000f
            .word $0000,$000e
            .word $0000,$000d
            .word $0000,$000c
            .word $0000,$000b
            .word $0000,$000a
            .word $0000,$0009
            .word $0000,$0008
            .word $0000,$0007
            .word $0000,$0006
            .word $0000,$0005
            .word $0000,$0004
            .word $0000,$0003
            .word $0000,$0002
            .word $0000,$0001

            ;------------------------------------------------
            ; CASE 1
            ;------------------------------------------------
            .word $0000,$0002
            .word $ffff,$ffff       ; -1
            .word $0000,$0003
            .word $0000,$0000

            .word $0000,$0004
            .word $0000,$0002
            .word $ffff,$fffe       ; -2
            .word $0000,$0001

            .word $0000,$0000
            .word $0000,$0005
            .word $0000,$0001
            .word $ffff,$fffc       ; -4

            .word $ffff,$fffd       ; -3
            .word $0000,$0000
            .word $0000,$0002
            .word $0000,$0002


            ;------------------------------------------------
            ; CASE 2
            ;------------------------------------------------
            .word $8000,$0000       ;  0.5
            .word $0000,$0002       ;  2.0
            .word $0000,$ffff       ; -1.0
            .word $0000,$0000       ;  0

            .word $8000,$0001       ;  1.5
            .word $c000,$ffff       ; -0.25
            .word $0000,$0002       ;  2.0
            .word $8000,$0000       ;  0.5

            .word $0000,$fffe       ; -2.0
            .word $0000,$0001       ;  1.0
            .word $c000,$0000       ;  0.75
            .word $8000,$fffe       ; -1.5

            .word $4000,$0000       ;  0.25
            .word $8000,$0000       ;  0.5
            .word $0000,$0001       ;  1.0
            .word $4000,$0001       ;  1.25
            
MAT4_TEST_EXPECTED:
            ;------------------------------------------------
            ; CASE 0
            ;------------------------------------------------
            .word $0000,$0050
            .word $0000,$0046
            .word $0000,$003c
            .word $0000,$0032

            .word $0000,$00f0
            .word $0000,$00d6
            .word $0000,$00bc
            .word $0000,$00a2

            .word $0000,$0190
            .word $0000,$0166
            .word $0000,$013c
            .word $0000,$0112

            .word $0000,$0230
            .word $0000,$01f6
            .word $0000,$01bc
            .word $0000,$0182

            ;------------------------------------------------
            ; CASE 1
            ;------------------------------------------------
            .word $0000,$0001
            .word $ffff,$fffe       ; -2
            .word $0000,$0004
            .word $0000,$000c

            .word $ffff,$fff5       ; -11
            .word $0000,$0010
            .word $0000,$000a
            .word $ffff,$fff0       ; -16

            .word $0000,$0013       ; 19
            .word $0000,$0005
            .word $0000,$000b
            .word $ffff,$fff2       ; -14

            .word $0000,$0004
            .word $0000,$0007
            .word $ffff,$fffb       ; -5
            .word $0000,$0007

            ;------------------------------------------------
            ; CASE 2
            ;------------------------------------------------
            .word $f000,$fffc       ; -3.9375
            .word $4000,$0005       ;  5.25
            .word $4000,$ffff       ; -0.75
            .word $f000,$fffd       ; -2.9375

            .word $a000,$ffff       ; -0.375
            .word $f000,$fffb       ; -4.3125
            .word $e000,$0003       ;  3.875
            .word $a000,$ffff       ; -1.375

            .word $0000,$fffa       ; -6.0
            .word $9000,$0003       ;  3.5625
            .word $e000,$fffb       ; -4.125
            .word $a000,$fffd       ; -3.375

            .word $4000,$0001       ;  1.25
            .word $a000,$ffff       ; -1.375
            .word $d000,$0003       ;  3.8125
            .word $2000,$0003       ;  3.125
            
        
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

Test_DISPLAY_MAT_A_PG:
            .byte   BRD_C, COLOR_GREEN
            .byte   SCR_C, COLOR_BLUE
            .byte   CLS
            .byte   STRING, KEY_YELLOW, KEY_REVERSE_ON, "MAT4", KEY_REVERSE_OFF, 0
            .byte   NEXTROW

            .byte   INT16_HEX_I
M00:
            .word   0
            .byte   INT16_HEX_I
M01:
            .word   0
            .byte   SPC
            .byte   SPC
            .byte  FIX16PTR
            .word  MAT4_EXP_PTR
            
            .byte   SPC
            .byte   NEXTROW
            .byte   ENDPAGE
