
Test_TRANSFORM_MATRIX:
            jsr     CREATE_TRANSFORM_MATRIX

            lda     #<TRANSFORM_MATRIX
            sta     TMP
            lda     #>TRANSFORM_MATRIX
            sta     TMP + 1
 
            lda     TMP
            sta     TR00
            lda     TMP + 1
            sta     TR00 + 1            
            SV TR01
            SV TR02
            SV TR03            
            SV TR10
            SV TR11
            SV TR12
            SV TR13
            SV TR20
            SV TR21
            SV TR22
            SV TR23
            SV TR30
            SV TR31
            SV TR32
            SV TR33

            lda     #<Test_TRANSFORM_MATRIX_PG
            sta     TXPTR
            lda     #>Test_TRANSFORM_MATRIX_PG
            sta     TXPTR + 1
            jsr     DisplayPage
            
            jsr     GetKey
            rts

Test_TRANSFORM_MATRIX_PG:
            .byte   BRD_C, COLOR_GREEN
            .byte   SCR_C, COLOR_BLUE
            .byte   CLS

            .byte   CLS
            .byte   STRING, KEY_WHITE, KEY_REVERSE_ON, "TRANSFORM MATRIX", KEY_REVERSE_OFF, KEY_YELLOW, 0
            .byte   NEXTROW

            .byte   FIX16
TR00:
            .word   0
            .byte   SPC
            .byte   FIX16
TR01:
            .word   0
            .byte   SPC
            .byte   FIX16
TR02:
            .word   0
            .byte   SPC
            .byte   FIX16
TR03:
            .word   0

            .byte   NEXTROW
            .byte   FIX16
TR10:
            .word   0
            .byte   SPC
            .byte   FIX16
TR11:
            .word   0
            .byte   SPC
            .byte   FIX16
TR12:
            .word   0
            .byte   SPC
            .byte   FIX16
TR13:
            .word   0

            .byte   NEXTROW            
            .byte   FIX16
TR20:
            .word   0
            .byte   SPC            
            .byte   FIX16
TR21:
            .word   0
            .byte   SPC            
            .byte   FIX16
TR22:
            .word   0
            .byte   SPC            
            .byte   FIX16
TR23:
            .word   0

            .byte   NEXTROW
            .byte   FIX16
TR30:
            .word   0
            .byte   SPC
            .byte   FIX16
TR31:
            .word   0
            .byte   SPC
            .byte   FIX16
TR32:
            .word   0
            .byte   SPC
            .byte   FIX16
TR33:
            .word   0

            .byte   ENDPAGE