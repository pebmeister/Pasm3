;****************************************************************************
; Test_VEC3_MAT4_MUL
; Verifies VEC3_MAT4_MUL across 4 Q16.16 cases using MAT4_A_PTR,
; VEC3_IN_PTR, and VEC3_OUT_PTR.
;****************************************************************************

Test_VEC3_MAT4_MUL:
            jsr     Display_VEC3_MAT4_PG

            lda     #0
            sta     VEC3_MAT4_TEST_NUM


            lda     #<VEC3_MAT4_mats
            sta     MAT4_A_PTR
            lda     #>VEC3_MAT4_mats
            sta     MAT4_A_PTR + 1

            lda     #<VEC3_MAT4_vecs_in
            sta     VEC3_IN_PTR
            lda     #>VEC3_MAT4_vecs_in
            sta     VEC3_IN_PTR + 1

            lda     #<VEC3_MAT4_vecs_exp
            sta     VEC3_EXP_PTR
            lda     #>VEC3_MAT4_vecs_exp
            sta     VEC3_EXP_PTR + 1

@Test_VEC3_MAT4_Loop:
            lda     #<VEC3_TEST_OUT
            sta     VEC3_OUT_PTR
            lda     #>VEC3_TEST_OUT
            sta     VEC3_OUT_PTR + 1

            jsr     VEC3_MAT4_MUL

            ; Presume pass
            lda     #KEY_GREEN
            sta     VEC3_MAT4_RESULT
            lda     #'P'
            sta     VEC3_MAT4_RESULT + 1

            ; Compare all 12 bytes (3 Q16.16 components x 4 bytes)
            ldy     #0
@Test_VEC3_MAT4_Cmp:
            lda     (VEC3_EXP_PTR), y
            cmp     (VEC3_OUT_PTR), y
            beq     @Test_VEC3_MAT4_Match

            lda     #KEY_RED
            sta     VEC3_MAT4_RESULT
            lda     #'F'
            sta     VEC3_MAT4_RESULT + 1
            jmp     @Test_VEC3_MAT4_Show

@Test_VEC3_MAT4_Match:
            iny
            cpy     #12
            bne     @Test_VEC3_MAT4_Cmp

@Test_VEC3_MAT4_Show:
            jsr     Display_VEC3_MAT4_Case

            inc     VEC3_MAT4_TEST_NUM
            lda     VEC3_MAT4_TEST_NUM
            cmp     #NUM_VEC3_MAT4_TESTS
            beq     @Test_VEC3_MAT4_Done

            ; Advance MAT4_A_PTR by 64 bytes
            clc
            lda     MAT4_A_PTR
            adc     #64
            sta     MAT4_A_PTR
            bcc     @Advance_VEC3_IN_PTR
            inc     MAT4_A_PTR + 1
@Advance_VEC3_IN_PTR:
            ; Advance VEC3_IN_PTR by 12 bytes
            clc
            lda     VEC3_IN_PTR
            adc     #12
            sta     VEC3_IN_PTR
            bcc     @Advance_VEC3_EXP_PTR
            inc     VEC3_IN_PTR + 1
@Advance_VEC3_EXP_PTR:
            ; Advance VEC3_EXP_PTR by 12 bytes
            clc
            lda     VEC3_EXP_PTR
            adc     #12
            sta     VEC3_EXP_PTR
            bcc     @Test_VEC3_MAT4_Loop_End
            inc     VEC3_EXP_PTR + 1            
@Test_VEC3_MAT4_Loop_End:
            jmp     @Test_VEC3_MAT4_Loop

@Test_VEC3_MAT4_Done:
            rts

Display_VEC3_MAT4_PG:
            lda     #<Test_VEC3_MAT4_PG
            sta     TXPTR
            lda     #>Test_VEC3_MAT4_PG
            sta     TXPTR + 1
            jsr     DisplayPage
            rts

Display_VEC3_MAT4_Case:
            lda     #<Test_VEC3_MAT4_CASE_PG
            sta     TXPTR
            lda     #>Test_VEC3_MAT4_CASE_PG
            sta     TXPTR + 1
            jsr     DisplayPage
            rts

VEC3_MAT4_TEST_NUM:
            .byte   0

Test_VEC3_MAT4_PG:
            .byte   BRD_C, COLOR_GREEN
            .byte   SCR_C, COLOR_BLUE
            .byte   CLS
            .byte   STRING, KEY_YELLOW, KEY_REVERSE_ON, "VEC3 MAT4 MUL TEST", KEY_REVERSE_OFF, 0
            .byte   NEXTROW
            .byte   ENDPAGE

Test_VEC3_MAT4_CASE_PG:
            .byte   NEXTROW
            .byte   STRING, KEY_WHITE, "CASE ", 0
            .byte   STRING
VEC3_MAT4_RESULT:
            .byte   KEY_WHITE, "P", KEY_WHITE, 0
            .byte   ENDPAGE

VEC3_TEST_OUT:
            .word   $0000, $0000
            .word   $0000, $0000
            .word   $0000, $0000

;============================================================================
; Test Vectors (4 cases)
; Each MAT4 is 64 bytes (row-major, 16 Q16.16 values: low word, high word).
; Each VEC3 is 12 bytes (X, Y, Z Q16.16 values: low word, high word).
;============================================================================
            NUM_VEC3_MAT4_TESTS = 4

VEC3_MAT4_mats:
            ; [0] Identity + translation (+3.0, +5.0, -2.5)
            .word   $0000,$0001,   $0000,$0000,   $0000,$0000,   $0000,$0003
            .word   $0000,$0000,   $0000,$0001,   $0000,$0000,   $0000,$0005
            .word   $0000,$0000,   $0000,$0000,   $0000,$0001,   $8000,$fffd
            .word   $0000,$0000,   $0000,$0000,   $0000,$0000,   $0000,$0001

            ; [1] Scale by (2.0, -0.5, 0.25)
            .word   $0000,$0002,   $0000,$0000,   $0000,$0000,   $0000,$0000
            .word   $0000,$0000,   $8000,$ffff,   $0000,$0000,   $0000,$0000
            .word   $0000,$0000,   $0000,$0000,   $4000,$0000,   $0000,$0000
            .word   $0000,$0000,   $0000,$0000,   $0000,$0000,   $0000,$0001
            
            ; [2] Identity X,Y,Z with W' = 0.25 * Z (for Z=8.0 -> W'=2.0)
            .word   $0000,$0001,   $0000,$0000,   $0000,$0000,   $0000,$0000
            .word   $0000,$0000,   $0000,$0001,   $0000,$0000,   $0000,$0000
            .word   $0000,$0000,   $0000,$0000,   $0000,$0001,   $0000,$0000
            .word   $0000,$0000,   $0000,$0000,   $4000,$0000,   $0000,$0000

            ; [3] Identity X,Y,Z with W' = 0.0
            .word   $0000,$0001,   $0000,$0000,   $0000,$0000,   $0000,$0000
            .word   $0000,$0000,   $0000,$0001,   $0000,$0000,   $0000,$0000
            .word   $0000,$0000,   $0000,$0000,   $0000,$0001,   $0000,$0000
            .word   $0000,$0000,   $0000,$0000,   $0000,$0000,   $0000,$0000

VEC3_MAT4_vecs_in:
            ; [0] (1.5, -2.0, 4.0)
            .word   $8000,$0001,   $0000,$fffe,   $0000,$0004
            ; [1] (-2.0, 3.0, -4.0)
            .word   $0000,$fffe,   $0000,$0003,   $0000,$fffc
            ; [2] (4.0, -6.0, 8.0)
            .word   $0000,$0004,   $0000,$fffa,   $0000,$0008
            ; [3] (5.0, -3.0, 2.0)
            .word   $0000,$0005,   $0000,$fffd,   $0000,$0002

VEC3_MAT4_vecs_exp:
            ; [0] (4.5, 3.0, 1.5)
            .word   $8000,$0004,   $0000,$0003,   $8000,$0001
            ; [1] (-4.0, -1.5, -1.0)
            .word   $0000,$fffc,   $8000,$fffe,   $0000,$ffff
            ; [2] (2.0, -3.0, 4.0)
            .word   $0000,$0002,   $0000,$fffd,   $0000,$0004
            ; [3] (5.0, -3.0, 2.0)
            .word   $0000,$0005,   $0000,$fffd,   $0000,$0002
            