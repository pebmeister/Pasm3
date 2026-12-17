
;============================================================================
; BUILD SCALE MATRIX
;
; Inputs:
;       SCALE_X_     signed 16.16
;       SCALE_Y_     signed 16.16
;       SCALE_Z_     signed 16.16
;
; Output:
;       SCALING_MATRIX
;
; Matrix:
;       [ SCALE_X    0       0       0 ]
;       [ 0          SCALE_Y 0       0 ]
;       [ 0          0       SCALEZ  0 ]
;       [ 0          0       0       1 ]
;
; Change detection:
;       Rebuild only when one or more scale values change.
;============================================================================

BUILD_SCALE_MATRIX:
            ;------------------------------------
            ; Compare SCALE_X
            ;------------------------------------
            ldy     #$00

@CheckScaleX:
            lda     SCALE_X, y
            cmp     SCALE_X_, y
            bne     @BuildMatrix
            iny
            cpy     #4
            bne     @CheckScaleX

            ;------------------------------------
            ; Compare SCALE_Y
            ;------------------------------------
            ldy     #$00

@CheckScaleY:
            lda     SCALE_Y, y
            cmp     SCALE_Y_, y
            bne     @BuildMatrix
            iny
            cpy     #4
            bne     @CheckScaleY

            ;------------------------------------
            ; Compare SCALEZ
            ;------------------------------------
            ldy     #$00

@CheckScaleZ:
            lda     SCALE_Z, y
            cmp     SCALE_Z_, y
            bne     @BuildMatrix
            iny
            cpy     #4
            bne     @CheckScaleZ

            ;------------------------------------
            ; Nothing changed
            ;------------------------------------
            rts


@BuildMatrix:
            ;------------------------------------
            ; Update cached scale values
            ;------------------------------------
            ldy     #$00

@CacheScaleX:
            lda     SCALE_X_, y
            sta     SCALE_X, y
            iny
            cpy     #4
            bne     @CacheScaleX

            ldy     #$00

@CacheScaleY:
            lda     SCALE_Y_, y
            sta     SCALE_Y, y
            iny
            cpy     #4
            bne     @CacheScaleY

            ldy     #$00

@CacheScaleZ:
            lda     SCALE_Z_, y
            sta     SCALE_Z, y
            iny
            cpy     #4
            bne     @CacheScaleZ

            ;------------------------------------
            ; Clear scaling matrix (64 bytes)
            ;------------------------------------
            lda     #$00
            ldx     #$00

@ClearMatrix:
            sta     SCALING_MATRIX, x
            inx
            cpx     #64
            bne     @ClearMatrix

            ;------------------------------------
            ; Copy SCALE_X to matrix offset 0
            ;------------------------------------
            ldx     #$00

@SetScaleX:
            lda     SCALE_X, x
            sta     SCALING_MATRIX, x
            inx
            cpx     #4
            bne     @SetScaleX

            ;------------------------------------
            ; Copy SCALE_Y to matrix offset 20
            ;------------------------------------
            ldx     #$00

@SetScaleY:
            lda     SCALE_Y, x
            sta     SCALING_MATRIX + 20, x
            inx
            cpx     #4
            bne     @SetScaleY

            ;------------------------------------
            ; Copy SCALEZ to matrix offset 40
            ;------------------------------------
            ldx     #$00

@SetScaleZ:
            lda     SCALE_Z, x
            sta     SCALING_MATRIX + 40, x
            inx
            cpx     #4
            bne     @SetScaleZ

            ;------------------------------------
            ; Set homogeneous coordinate to 1.0
            ; Offset 60
            ;------------------------------------
            lda     #$00
            sta     SCALING_MATRIX + 60
            sta     SCALING_MATRIX + 61

            lda     #$01
            sta     SCALING_MATRIX + 62

            lda     #$00
            sta     SCALING_MATRIX + 63

            rts

;============================================================================
; SCALE MATRIX WORKING STORAGE
;============================================================================

SCALE_X:        .ds     4
SCALE_Y:        .ds     4
SCALE_Z:        .ds     4

SCALE_X_:       .ds     4
SCALE_Y_:       .ds     4
SCALE_Z_:       .ds     4

SCALING_MATRIX  .ds     64
