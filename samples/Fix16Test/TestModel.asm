Test_MODEL:
            
            lda    MODEL_PTR
            sta    MD_EXP_PTR
            lda    MODEL_PTR + 1
            sta    MD_EXP_PTR + 1
            
            ldy    #$00
            lda    MODEL_PTR, y
            sta    NUMVERTICES, y

            clc
            lda     MD_EXP_PTR
            adc     #1
            sta     MD_EXP_PTR
            bcc     @X_
            inc     MD_EXP_PTR + 1
@X_:
            lda    MODEL_PTR
            sta    Test_Display_VertexPG@VERT_X
            lda    MODEL_PTR + 1
            sta    Test_Display_VertexPG@VERT_X + 1

            clc
            lda     MD_EXP_PTR
            adc     #4
            sta     MD_EXP_PTR
            bcc     @Y_
            inc     MD_EXP_PTR + 1
@Y_:
            lda    MODEL_PTR
            sta    Test_Display_VertexPG@VERT_Y
            lda    MODEL_PTR + 1
            sta    Test_Display_VertexPG@VERT_Y + 1

            clc
            lda     MD_EXP_PTR
            adc     #4
            sta     MD_EXP_PTR
            bcc     @Z_
            inc     MD_EXP_PTR + 1
@Z_:
            lda    MODEL_PTR
            sta    Test_Display_VertexPG@VERT_Z
            lda    MODEL_PTR + 1
            sta    Test_Display_VertexPG@VERT_Z + 1


            lda     #<Test_Model_PG
            sta     TXPTR
            lda     #>Test_Model_PG
            sta     TXPTR + 1

            jsr     DisplayPage
            jsr     GetKey 
            rts

Test_Model_PG:
            .byte   BRD_C, COLOR_GREEN
            .byte   SCR_C, COLOR_BLUE
            .byte   CLS
            .byte   STRING, KEY_YELLOW, KEY_REVERSE_ON, "MODEL ", KEY_REVERSE_OFF, 0
            .byte   NEXTROW
            .byte   STRING, "NUMVERTICES: ", 0
            .byte   INT8_I
@NUMVERTICES
            .byte  0
            .byte   NEXTROW
            .byte   STRING, "NUMFACES: ", 0
            .byte   INT8_I
@NUMFACES
            .byte  0 
            .byte   ENDPAGE

Test_Display_VertexPG:
            .byte   NEXTROW
            .byte  STRING, "X: ", 0
            .byte  FIX16
@VERT_X
            .word 0
            .byte  TAB, 12
            .byte  STRING, "Y: ", 0 
            .byte  FIX16
@VERT_Y
            .word 0
            .byte  TAB, 12
            .byte  STRING, "Z: ", 0 
            .byte  FIX16
@VERT_Z
            .word 0
            .byte  ENDPAGE

