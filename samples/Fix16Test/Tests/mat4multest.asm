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
            .macro   SV
            clc
            lda     TMP
            adc     #4
            sta     TMP
            bcc     @sv_tmp
            inc     TMP + 1
@sv_tmp
            lda     TMP
            sta     \1
            lda     TMP + 1
            sta     \1 + 1
            .endm 

 ; MAT_A
            lda     MAT4_A_PTR
            sta     TMP
            lda     MAT4_A_PTR + 1
            sta     TMP + 1
 
            lda     TMP
            sta     A00
            lda     TMP + 1
            sta     A00 + 1            
            SV A01
            SV A02
            SV A03            
            SV A10
            SV A11
            SV A12
            SV A13
            SV A20
            SV A21
            SV A22
            SV A23
            SV A30
            SV A31
            SV A32
            SV A33
            
 ; MAT_B
            lda     MAT4_B_PTR
            sta     TMP
            lda     MAT4_B_PTR + 1
            sta     TMP + 1
 
            lda     TMP
            sta     B00
            lda     TMP + 1
            sta     B00 + 1           
            SV B01
            SV B02
            SV B03
            SV B10
            SV B11
            SV B12
            SV B13
            SV B20
            SV B21
            SV B22
            SV B23
            SV B30
            SV B31
            SV B32
            SV B33
            
 ; MAT_C
            lda     MAT4_C_PTR
            sta     TMP
            lda     MAT4_C_PTR + 1
            sta     TMP + 1
  
            lda     TMP
            sta     C00
            lda     TMP + 1
            sta     C00 + 1            
            SV C01
            SV C02
            SV C03            
            SV C10
            SV C11
            SV C12
            SV C13            
            SV C20
            SV C21
            SV C22
            SV C23            
            SV C30
            SV C31
            SV C32
            SV C33
            
 ; MAT_EXP
            lda     MAT4_EXP_PTR
            sta     TMP
            lda     MAT4_EXP_PTR + 1
            sta     TMP + 1
 
            lda     TMP
            sta     E00
            lda     TMP + 1
            sta     E00 + 1            
            SV E01
            SV E02
            SV E03
            SV E10
            SV E11
            SV E12
            SV E13            
            SV E20
            SV E21
            SV E22
            SV E23            
            SV E30
            SV E31
            SV E32
            SV E33
            
            lda     #<Test_MAT4_MUL_CASE_PG
            sta     TXPTR
            lda     #>Test_MAT4_MUL_CASE_PG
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
            .byte   CLS
            .byte   STRING, KEY_WHITE, KEY_REVERSE_ON, "MAT4 A", KEY_REVERSE_OFF, KEY_YELLOW, 0
            .byte   NEXTROW

            .byte   FIX16
A00:
            .word   0
            .byte   SPC
            .byte   FIX16
A01:
            .word   0
            .byte   SPC
            .byte   FIX16
A02:
            .word   0
            .byte   SPC
            .byte   FIX16
A03:
            .word   0

            .byte   NEXTROW
            .byte   FIX16
A10:
            .word   0
            .byte   SPC
            .byte   FIX16
A11:
            .word   0
            .byte   SPC
            .byte   FIX16
A12:
            .word   0
            .byte   SPC
            .byte   FIX16
A13:
            .word   0

            .byte   NEXTROW            
            .byte   FIX16
A20:
            .word   0
            .byte   SPC            
            .byte   FIX16
A21:
            .word   0
            .byte   SPC            
            .byte   FIX16
A22:
            .word   0
            .byte   SPC            
            .byte   FIX16
A23:
            .word   0

            .byte   NEXTROW
            .byte   FIX16
A30:
            .word   0
            .byte   SPC
            .byte   FIX16
A31:
            .word   0
            .byte   SPC
            .byte   FIX16
A32:
            .word   0
            .byte   SPC
            .byte   FIX16
A33:
            .word   0

            .byte   NEXTROW
            .byte   NEXTROW
            .byte   STRING, KEY_WHITE, KEY_REVERSE_ON, "MAT4 B", KEY_REVERSE_OFF, KEY_YELLOW, 0
            .byte   NEXTROW

            .byte   FIX16
B00:
            .word   0
            .byte   SPC
            .byte   FIX16
B01:
            .word   0
            .byte   SPC
            .byte   FIX16
B02:
            .word   0
            .byte   SPC
            .byte   FIX16
B03:
            .word   0

            .byte   NEXTROW
            .byte   FIX16
B10:
            .word   0
            .byte   SPC
            .byte   FIX16
B11:
            .word   0
            .byte   SPC
            .byte   FIX16
B12:
            .word   0
            .byte   SPC
            .byte   FIX16
B13:
            .word   0

            .byte   NEXTROW            
            .byte   FIX16
B20:
            .word   0
            .byte   SPC            
            .byte   FIX16
B21:
            .word   0
            .byte   SPC            
            .byte   FIX16
B22:
            .word   0
            .byte   SPC            
            .byte   FIX16
B23:
            .word   0

            .byte   NEXTROW
            .byte   FIX16
B30:
            .word   0
            .byte   SPC
            .byte   FIX16
B31:
            .word   0
            .byte   SPC
            .byte   FIX16
B32:
            .word   0
            .byte   SPC
            .byte   FIX16
B33:
            .word   0

            .byte   NEXTROW
            .byte   NEXTROW
            .byte   STRING, KEY_WHITE, KEY_REVERSE_ON, "MAT4 C", KEY_REVERSE_OFF, KEY_YELLOW, 0
            .byte   NEXTROW

            .byte   FIX16
C00:
            .word   0
            .byte   SPC
            .byte   FIX16
C01:
            .word   0
            .byte   SPC
            .byte   FIX16
C02:
            .word   0
            .byte   SPC
            .byte   FIX16
C03:
            .word   0

            .byte   NEXTROW
            .byte   FIX16
C10:
            .word   0
            .byte   SPC
            .byte   FIX16
C11:
            .word   0
            .byte   SPC
            .byte   FIX16
C12:
            .word   0
            .byte   SPC
            .byte   FIX16
C13:
            .word   0

            .byte   NEXTROW            
            .byte   FIX16
C20:
            .word   0
            .byte   SPC            
            .byte   FIX16
C21:
            .word   0
            .byte   SPC            
            .byte   FIX16
C22:
            .word   0
            .byte   SPC            
            .byte   FIX16
C23:
            .word   0

            .byte   NEXTROW
            .byte   FIX16
C30:
            .word   0
            .byte   SPC
            .byte   FIX16
C31:
            .word   0
            .byte   SPC
            .byte   FIX16
C32:
            .word   0
            .byte   SPC
            .byte   FIX16
C33:
            .word   0

            .byte   NEXTROW
            .byte   NEXTROW
            .byte   STRING, KEY_WHITE, KEY_REVERSE_ON, "MAT4 EXPECTED", KEY_REVERSE_OFF, KEY_YELLOW, 0
            .byte   NEXTROW

            .byte   FIX16
E00:
            .word   0
            .byte   SPC
            .byte   FIX16
E01:
            .word   0
            .byte   SPC
            .byte   FIX16
E02:
            .word   0
            .byte   SPC
            .byte   FIX16
E03:
            .word   0

            .byte   NEXTROW
            .byte   FIX16
E10:
            .word   0
            .byte   SPC
            .byte   FIX16
E11:
            .word   0
            .byte   SPC
            .byte   FIX16
E12:
            .word   0
            .byte   SPC
            .byte   FIX16
E13:
            .word   0

            .byte   NEXTROW            
            .byte   FIX16
E20:
            .word   0
            .byte   SPC            
            .byte   FIX16
E21:
            .word   0
            .byte   SPC            
            .byte   FIX16
E22:
            .word   0
            .byte   SPC            
            .byte   FIX16
E23:
            .word   0

            .byte   NEXTROW
            .byte   FIX16
E30:
            .word   0
            .byte   SPC
            .byte   FIX16
E31:
            .word   0
            .byte   SPC
            .byte   FIX16
E32:
            .word   0
            .byte   SPC
            .byte   FIX16
E33:
            .word   0

            .byte   NEXTROW
            .byte   NEXTROW
            .byte   STRING            
Test_MAT4_MUL_RESULT:
            .byte   KEY_WHITE, "P", KEY_WHITE, 0
            .byte   ENDPAGE

            
            NUM_MAT4_MUL_TESTS = 3
            
MAT4_MUL_term_a:
            ;------------------------------------------------
            ; CASE 0
            ;------------------------------------------------
            .word $0000, $0001    ; 1
            .word $0000, $0002    ; 2
            .word $0000, $0003    ; 3
            .word $0000, $0004    ; 4
            .word $0000, $0005    ; 5
            .word $0000, $0006    ; 6
            .word $0000, $0007    ; 7
            .word $0000, $0008    ; 8
            .word $0000, $0009    ; 9
            .word $0000, $000A    ; 10
            .word $0000, $000B    ; 11
            .word $0000, $000C    ; 12
            .word $0000, $000D    ; 13
            .word $0000, $000E    ; 14
            .word $0000, $000F    ; 15
            .word $0000, $0010    ; 16

            ;------------------------------------------------
            ; CASE 1
            ;------------------------------------------------
            .word $0000, $0001    ; 1
            .word $0000, $0002    ; 2
            .word $0000, $FFFF    ; -1
            .word $0000, $0003    ; 3
            .word $0000, $0000    ; 0
            .word $0000, $FFFE    ; -2
            .word $0000, $0004    ; 4
            .word $0000, $0001    ; 1
            .word $0000, $0005    ; 5
            .word $0000, $0000    ; 0
            .word $0000, $0002    ; 2
            .word $0000, $FFFD    ; -3
            .word $0000, $FFFF    ; -1
            .word $0000, $0003    ; 3
            .word $0000, $0000    ; 0
            .word $0000, $0002    ; 2

            ;------------------------------------------------
            ; CASE 2
            ;------------------------------------------------
            .word $8000, $0001    ; 1.5
            .word $8000, $FFFF    ; -0.5
            .word $0000, $0002    ; 2
            .word $4000, $0000    ; 0.25
            .word $0000, $FFFE    ; -2
            .word $4000, $0001    ; 1.25
            .word $8000, $0000    ; 0.5
            .word $0000, $FFFF    ; -1
            .word $C000, $0000    ; 0.75
            .word $C000, $FFFD    ; -2.25
            .word $8000, $0001    ; 1.5
            .word $0000, $0000    ; 0
            .word $0000, $FFFF    ; -1
            .word $8000, $0000    ; 0.5
            .word $C000, $FFFF    ; -0.25
            .word $0000, $0002    ; 2
            
MAT4_MUL_term_b:
            ;------------------------------------------------
            ; CASE 0
            ;------------------------------------------------
            .word $0000, $0010    ; 16
            .word $0000, $000F    ; 15
            .word $0000, $000E    ; 14
            .word $0000, $000D    ; 13
            .word $0000, $000C    ; 12
            .word $0000, $000B    ; 11
            .word $0000, $000A    ; 10
            .word $0000, $0009    ; 9
            .word $0000, $0008    ; 8
            .word $0000, $0007    ; 7
            .word $0000, $0006    ; 6
            .word $0000, $0005    ; 5
            .word $0000, $0004    ; 4
            .word $0000, $0003    ; 3
            .word $0000, $0002    ; 2
            .word $0000, $0001    ; 1
            
            ;------------------------------------------------
            ; CASE 1
            ;------------------------------------------------
            .word $0000, $0002    ; 2
            .word $0000, $FFFF    ; -1
            .word $0000, $0003    ; 3
            .word $0000, $0000    ; 0
            .word $0000, $0004    ; 4
            .word $0000, $0002    ; 2
            .word $0000, $FFFE    ; -2
            .word $0000, $0001    ; 1
            .word $0000, $0000    ; 0
            .word $0000, $0005    ; 5
            .word $0000, $0001    ; 1
            .word $0000, $FFFC    ; -4
            .word $0000, $FFFD    ; -3
            .word $0000, $0000    ; 0
            .word $0000, $0002    ; 2
            .word $0000, $0002    ; 2

            ;------------------------------------------------
            ; CASE 2
            ;------------------------------------------------
            .word $8000,$0000     ;  0.5
            .word $0000,$0002     ;  2.0
            .word $0000,$ffff     ; -1.0
            .word $0000,$0000     ;  0
            .word $8000,$0001     ;  1.5
            .word $c000,$ffff     ; -0.25
            .word $0000,$0002     ;  2.0
            .word $8000,$0000     ;  0.5
            .word $0000,$fffe     ; -2.0
            .word $0000,$0001     ;  1.0
            .word $c000,$0000     ;  0.75
            .word $8000,$fffe     ; -1.5
            .word $4000,$0000     ;  0.25
            .word $8000,$0000     ;  0.5
            .word $0000,$0001     ;  1.0
            .word $4000,$0001     ;  1.25
            
MAT4_TEST_EXPECTED:
            ;------------------------------------------------
            ; CASE 0
            ;------------------------------------------------
            .word $0000,$0050       ; 80
            .word $0000,$0046       ; 70
            .word $0000,$003c       ; 60
            .word $0000,$0032       ; 50
            .word $0000,$00f0       ; 240
            .word $0000,$00d6       ; 214
            .word $0000,$00bc       ; 188
            .word $0000,$00a2       ; 162
            .word $0000,$0190       ; 400
            .word $0000,$0166       ; 358
            .word $0000,$013c       ; 316
            .word $0000,$0112       ; 274
            .word $0000,$0230       ; 560
            .word $0000,$01f6       ; 502
            .word $0000,$01bc       ; 444
            .word $0000,$0182       ; 386

            ;------------------------------------------------
            ; CASE 1
            ;------------------------------------------------
            .word $0000,$0001       ; 1
            .word $0000,$fffe       ; -2
            .word $0000,$0004       ; 4
            .word $0000,$000c       ; 12
            .word $0000,$fff5       ; -11
            .word $0000,$0010       ; 16
            .word $0000,$000a       ; 10
            .word $0000,$fff0       ; -16
            .word $0000,$0013       ; 19
            .word $0000,$0005       ; 5
            .word $0000,$000b       ; 11
            .word $0000,$fff2       ; -14
            .word $0000,$0004       ; 4
            .word $0000,$0007       ; 7
            .word $0000,$fffb       ; -5
            .word $0000,$0007       ; 7

            ;------------------------------------------------
            ; CASE 2
            ;------------------------------------------------
            .word $1000,$fffc       ; -3.9375
            .word $4000,$0005       ;  5.25
            .word $4000,$ffff       ; -0.75
            .word $1000,$fffd       ; -2.9375
            .word $a000,$ffff       ; -0.375
            .word $b000,$fffb       ; -4.3125
            .word $e000,$0003       ;  3.875
            .word $a000,$fffe       ; -1.375
            .word $0000,$fffa       ; -6.0
            .word $9000,$0003       ;  3.5625
            .word $e000,$fffb       ; -4.125
            .word $a000,$fffc       ; -3.375
            .word $4000,$0001       ;  1.25
            .word $a000,$fffe       ; -1.375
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



