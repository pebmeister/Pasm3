
            .basic_hdr

            jsr     Init

Loop:
            jsr     GetKey
            jsr     ProcessKey

            jsr     CREATE_MODEL_MATRIX
            jsr     TRANSFORM_AND_PROJECT   

            jsr     HGRCls
            jsr     DRAW_MODEL
            jmp     Loop

; -------------------------------------------------------------
Init:
            lda     #$36
            sta     $01                 ; Configure C64 memory banking:
                                        ; LORAM=0, HIRAM=1, CHAREN=1
                                        ; BASIC ROM disabled, KERNAL and I/O enabled.             

            jsr     InitGraphics
            jsr     InitConfig
            jsr     InitializeOctahedronModel

            jsr     CREATE_MODEL_MATRIX
            jsr     TRANSFORM_AND_PROJECT   
            jsr     DRAW_MODEL

            rts

; -------------------------------------------------------------
InitGraphics:
            lda     #COLOR_BLACK
            sta     BORDER
            sta     BorderSV

            lda     #0
            sta     GrahicsMode
            jsr     SwitchToHGR         ; Turn on graphics memory

            lda     #COLOR_YELLOW
            jsr     _HGRFColor
            lda     #COLOR_BLACK
            jsr     _HGRBColor

            jsr     HGRCls
            jsr     ClearColor
            rts
; -------------------------------------------------------------
GetKey:
            jsr     GETIN
            beq     GetKey
            rts