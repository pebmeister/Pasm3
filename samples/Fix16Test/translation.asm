;============================================================================
; BUILD TRANSLATION MATRIX
;
; Inputs:
;       TRANS_X         New X translation (signed 16.16)
;       TRANS_Y         New Y translation (signed 16.16)
;       TRANS_Z         New Z translation (signed 16.16)
;
; Cached values:
;       TRANS_X_
;       TRANS_Y_
;       TRANS_Z_
;
; Output:
;       TRANSLATION_MATRIX
;============================================================================

BUILD_TRANSLATION:

            ;------------------------------------
            ; Check TRANS_X
            ;------------------------------------
            ldy     #$00
@CheckTrans:
            lda     TRANS_X, y
            cmp     TRANS_X_, y
            bne     @BuildMatrix
            lda     TRANS_Y, y
            cmp     TRANS_Y_, y
            bne     @BuildMatrix
            lda     TRANS_Z, y
            cmp     TRANS_Z_, y
            bne     @BuildMatrix
            iny
            cpy     #4
            bne     @CheckTrans

            rts                     ; Nothing changed

@BuildMatrix:
            ;------------------------------------
            ; Update cached values
            ;------------------------------------
            ldy     #$00
@CacheTrans:
            lda     TRANS_X, y
            sta     TRANS_X_, y
            lda     TRANS_Y, y
            sta     TRANS_Y_, y
            lda     TRANS_Z, y
            sta     TRANS_Z_, y
            iny
            cpy     #4
            bne     @CacheTrans

            ;------------------------------------
            ; Clear 64-byte matrix
            ;------------------------------------
            lda     #$00
            ldx     #$00
@ClearMatrix:
            sta     TRANSLATION_MATRIX, x
            inx
            cpx     #64
            bne     @ClearMatrix

            ;------------------------------------
            ; Set diagonal to 1.0
            ;------------------------------------
            lda     #$00
            sta     TRANSLATION_MATRIX
            sta     TRANSLATION_MATRIX + 1
            lda     #$01
            sta     TRANSLATION_MATRIX + 2
            lda     #$00
            sta     TRANSLATION_MATRIX + 3

            lda     #$00
            sta     TRANSLATION_MATRIX + 20
            sta     TRANSLATION_MATRIX + 21
            lda     #$01
            sta     TRANSLATION_MATRIX + 22
            lda     #$00
            sta     TRANSLATION_MATRIX + 23

            lda     #$00
            sta     TRANSLATION_MATRIX + 40
            sta     TRANSLATION_MATRIX + 41
            lda     #$01
            sta     TRANSLATION_MATRIX + 42
            lda     #$00
            sta     TRANSLATION_MATRIX + 43

            lda     #$00
            sta     TRANSLATION_MATRIX + 60
            sta     TRANSLATION_MATRIX + 61
            lda     #$01
            sta     TRANSLATION_MATRIX + 62
            lda     #$00
            sta     TRANSLATION_MATRIX + 63

            ;------------------------------------
            ; Copy TRANS_X to offset 12
            ;------------------------------------
            ldx     #$00
@SetTransX:
            lda     TRANS_X, x
            sta     TRANSLATION_MATRIX + 12, x
            inx
            cpx     #4
            bne     @SetTransX

            ;------------------------------------
            ; Copy TRANS_Y to offset 28
            ;------------------------------------
            ldx     #$00
@SetTransY:
            lda     TRANS_Y, x
            sta     TRANSLATION_MATRIX + 28, x
            inx
            cpx     #4
            bne     @SetTransY

            ;------------------------------------
            ; Copy TRANS_Z to offset 44
            ;------------------------------------
            ldx     #$00
@SetTransZ:
            lda     TRANS_Z, x
            sta     TRANSLATION_MATRIX + 44, x
            inx
            cpx     #4
            bne     @SetTransZ

            ; Set flag so we have a new TRANSLATION_MATRIX
            lda     #$01
            sta     CREATE_TRANSFORM_MATRIX@Translation_Flag

            rts

TRANS_X:            .ds     4
TRANS_Y:            .ds     4
TRANS_Z:            .ds     4

TRANS_X_:           .ds     4
TRANS_Y_:           .ds     4
TRANS_Z_:           .ds     4

TRANSLATION_MATRIX  .ds     64
