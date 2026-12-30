
            .basic_hdr

            jsr     Init        

Loop:            
            .ifdef __TEST__
                jsr     SwitchToText
                jsr     Test_PROJECT_VERTICES
                jsr     Test_FIX16_ADD
                jsr     Test_FIX16_SUB
                jsr     Test_FIX16_MUL
                jsr     Test_FIX16_DIV
                jsr     Test_MAT4_MUL
                jsr     Test_VEC3_MAT4_MUL
                jsr     Test_ROTATION_X
                jsr     Test_ROTATION_Y
                jsr     Test_ROTATION_Z
                jsr     Test_CONFIG
                jsr     Test_MODEL
                jsr     Test_FIX16_DIV2
                jsr     Test_FIX16_CMP
            .endif

            inc     Border
            jmp     Loop
GetKey:
            jsr     GETIN
            beq     GetKey
            rts
Init:
            lda     #$36
            sta     $01                 ; Configure C64 memory banking:
                                        ; LORAM=0, HIRAM=1, CHAREN=1
                                        ; BASIC ROM disabled, KERNAL and I/O enabled.             

            jsr     InitGraphics
            jsr     InitConfig
            jsr     InitializeCubeModel

            jsr     CREATE_MODEL_MATRIX
            jsr     TRANSFORM_AND_PROJECT   
            jsr     DRAW_MODEL
            
            jsr     GetKey

            rts

InitGraphics:
            lda     #COLOR_BLACK
            sta     BORDER
            sta     BorderSV

            lda     #0
            sta     GrahicsMode
            jsr     SwitchToHGR         ; Turn on graphics memory

            lda     #COLOR_WHITE
            jsr     _HGRFColor
            lda     #COLOR_BLACK
            jsr     _HGRBColor

            jsr     HGRCls
            jsr     ClearColor

;            MOVE16I X0, 50
;            MOVE8I  Y0, 10
;            MOVE16I X1, 150
;            MOVE8I  Y1, 180
;            jsr     _LINE
            

            rts
