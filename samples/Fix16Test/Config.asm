        Screen_Width        .word $0000, $0140    ; 320
        Screen_Height       .word $0000, $00C8    ; 200
        Fov                 .word $0000, $01F4    ; 500
        Near_Plane          .word $0000, $0001    ; 1
        Far_Plane           .word $0000, $0064    ; 100

        Tx                  .word $0000, $0000    ; 0
        Ty                  .word $0000, $0000    ; 0
        Tz                  .word $0000, $0007    ; 7

        Rx                  .word $0000, $0000    ; 0
        Ry                  .word $0000, $0000    ; 0   
        Rz                  .word $0000, $0000    ; 0

        Sx                  .word $0000, $0001    ; 1
        Sy                  .word $0000, $0001    ; 1   
        Sz                  .word $0000, $0001    ; 1

; initialize. 
; make intial values not match so it will 
; calculate the initial matrices  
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
        
        lda     Sx
        sta     SCALE_X
        inx
        sta     SCALE_X_ 

        lda     Sy
        sta     SCALE_Y
        inx
        sta     SCALE_Y_ 

        lda     Sz
        sta     SCALE_Z
        inx
        sta     SCALE_Z_

        rts