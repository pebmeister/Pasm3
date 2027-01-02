        Screen_W            .word $0000, $0140    ; 320
        Screen_H            .word $0000, $00C8    ; 200
        Fov                 .word $0000, $01F4    ; 500
        Near_Plane          .word $0000, $0001    ; 1
        Far_Plane           .word $0000, $0064    ; 100

        Rx                  .byte $00             ; 0
        Ry                  .byte $00             ; 0   
        Rz                  .byte $00             ; 0

        Tx                  .word $0000, $0000    ; 0
        Ty                  .word $0000, $0000    ; 0
        Tz                  .word $0000, $0010    ; 16

        Sx                  .word $0000, $0001    ; 1
        Sy                  .word $0000, $0001    ; 1   
        Sz                  .word $0000, $0001    ; 1

; Active projection configuration
NEAR                .ds 4
FAR                 .ds 4
FV                  .ds 4
SCWIDTH             .ds 4
SCHEIGHT            .ds 4

;----------------------------------------------------
; InitConfig
;
; Set intial values and invalidate cache
;----------------------------------------------------

InitConfig:
        ldx     Rx
        stx     ROT_X_ANGLE
        inx
        stx     ROT_X_ANGLE_

        ldx     Ry
        stx     ROT_Y_ANGLE
        inx
        stx     ROT_Y_ANGLE_

        ldx     Rz
        stx     ROT_Z_ANGLE
        inx
        stx     ROT_Z_ANGLE_
        
        ldy     #$00
@Loop
        ; Scale X
        lda     Sx, y
        sta     SCALE_X, y
        tax        
        inx
        txa
        sta     SCALE_X_, y 

        ; Scale Y
        lda     Sy, y
        sta     SCALE_Y, y
        tax        
        inx
        txa
        sta     SCALE_Y_, y 

        ; Scale Z
        lda     Sz, y
        sta     SCALE_Z, y
        tax        
        inx
        txa
        sta     SCALE_Z_, y

        ; Trans X
        lda     Tx, y
        sta     TRANS_X, y
        tax        
        inx
        txa
        sta     TRANS_X_, y

        ; Trans Y
        lda     Ty, y
        sta     TRANS_Y, y
        tax        
        inx
        txa
        sta     TRANS_Y_, y

        ; Trans Z
        lda     Tz, y
        sta     TRANS_Z, y
        tax        
        inx
        txa
        sta     TRANS_Z_, y

        lda     Near_Plane, y
        sta     NEAR, y
        
        lda     Far_Plane, y
        sta     FAR, y

        lda     Fov, y
        sta     FV, y
        
        lda     Screen_W, y
        sta     SCWIDTH, y

        lda     Screen_H, y
        sta     SCHEIGHT, y
        
        iny
        cpy     #$04
        bne     @Loop
        rts

;----------------------------------------------------
; InitConfig
;
; Set intial values and invalidate cache
;----------------------------------------------------

ResetConfig:
        ldx     Rx
        stx     ROT_X_ANGLE
        ldx     Ry
        stx     ROT_Y_ANGLE
        ldx     Rz
        stx     ROT_Z_ANGLE
        ldy     #$00
@Loop
        ; Scale X
        lda     Sx, y
        sta     SCALE_X, y
        ; Scale Y
        lda     Sy, y
        sta     SCALE_Y, y
        ; Scale Z
        lda     Sz, y
        sta     SCALE_Z, y
        ; Trans X
        lda     Tx, y
        sta     TRANS_X, y
        ; Trans Y
        lda     Ty, y
        sta     TRANS_Y, y
        ; Trans Z
        lda     Tz, y
        sta     TRANS_Z, y
        ; Near Plane
        lda     Near_Plane, y
        sta     NEAR, y
        ; Far Plane
        lda     Far_Plane, y
        sta     FAR, y
        ; Field of View
        lda     Fov, y
        sta     FV, y
        ; screen width        
        lda     Screen_W, y
        sta     SCWIDTH, y
        ; screen height
        lda     Screen_H, y
        sta     SCHEIGHT, y
        
        iny
        cpy     #$04
        bne     @Loop
        rts


ROT_DELTA:   
            .byte   5
SCALE_DELTA:
            .word   $199a, $0000        ; 0.1
TRANS_DELTA:
            .word   $199a, $0000        ; 0.1
NEAR_DELTA:
            .word   $0000, $0001        ; 1.0
FAR_DELTA:
            .word   $0000, $0001        ; 1.0
FOV_DELTA:
            .word   $0000, $0010        ; 16.0
WIDTH_DELTA:
            .word   $0000, $0010        ; 16.0
HEIGHT_DELTA:
            .word   $0000, $0010        ; 16.0
