;********************************************
;* GET_SINE                                 *
;* Lookup 16.16 Sine value from table       *
;* \1 Angle (8-bit index 0-255)             *
;* \2 Destination (32-bit variable)         *
;* Destroys A, Y, FIXPTR, TEMP16            *
;********************************************
            .macro  GET_SINE
            lda     \1
            jsr     LookupSineTable
            ldy     #0
            lda     (FIXPTR),y
            sta     \2
            iny
            lda     (FIXPTR),y
            sta     \2+1
            iny
            lda     (FIXPTR),y
            sta     \2+2
            iny
            lda     (FIXPTR),y
            sta     \2+3
            .endm

;********************************************
;* GET_COSINE                               *
;* Lookup 16.16 Cosine value from table     *
;* (\+64 phase shift for 90° cosine offset) *
;* \1 Angle (8-bit index 0-255)             *
;* \2 Destination (32-bit variable)         *
;* Destroys A, Y, FIXPTR, TEMP16            *
;********************************************
            .macro  GET_COSINE
            lda     \1
            clc
            adc     #64
            jsr     LookupSineTable
            ldy     #0
            lda     (FIXPTR),y
            sta     \2
            iny
            lda     (FIXPTR),y
            sta     \2+1
            iny
            lda     (FIXPTR),y
            sta     \2+2
            iny
            lda     (FIXPTR),y
            sta     \2+3
            .endm
            
;********************************************
; ROTATION_X
; Build 4x4 X rotation matrix in ROT_X_MATRIX.
; ROT_X_ANGLE (0..255)
;********************************************
ROTATION_X
            GET_SINE ROT_X_ANGLE, ROT_SINE
            GET_COSINE ROT_X_ANGLE, ROT_COSINE
            jsr     NEG_ROT_SINE

            lda     #0
            ldx     #0
@ClearX
            sta     ROT_X_MATRIX,x
            inx
            cpx     #64
            bne     @ClearX

            ; Diagonal 1.0 at (0,0) = offset 0 and (3,3) = offset 60
            lda     #1
            sta     ROT_X_MATRIX+2
            sta     ROT_X_MATRIX+62

            ; Row 1: [0, cos, -sin, 0] -> offsets 20 and 24
            ; Row 2: [0, sin, cos, 0]  -> offsets 36 and 40
            ldx     #0
@CopyXVals
            lda     ROT_COSINE,x
            sta     ROT_X_MATRIX+20,x
            sta     ROT_X_MATRIX+40,x

            lda     ROT_NEG_SINE,x
            sta     ROT_X_MATRIX+24,x

            lda     ROT_SINE,x
            sta     ROT_X_MATRIX+36,x

            inx
            cpx     #4
            bne     @CopyXVals
            rts
                        
;********************************************
; ROTATION_Y
; Build 4x4 Y rotation matrix in ROT_Y_MATRIX.
; ROT_Y_ANGLE (0..255)
;********************************************
ROTATION_Y
            GET_SINE ROT_Y_ANGLE, ROT_SINE
            GET_COSINE ROT_Y_ANGLE, ROT_COSINE
            jsr     NEG_ROT_SINE

            lda     #0
            ldx     #0
@ClearY
            sta     ROT_Y_MATRIX,x
            inx
            cpx     #64
            bne     @ClearY

            ; Diagonal 1.0 at (1,1) = offset 20 and (3,3) = offset 60
            lda     #1
            sta     ROT_Y_MATRIX+22
            sta     ROT_Y_MATRIX+62

            ; Row 0: [cos, 0, sin, 0]  -> offsets 0 and 8
            ; Row 2: [-sin, 0, cos, 0] -> offsets 32 and 40
            ldx     #0
@CopyYVals
            lda     ROT_COSINE,x
            sta     ROT_Y_MATRIX,x
            sta     ROT_Y_MATRIX+40,x

            lda     ROT_SINE,x
            sta     ROT_Y_MATRIX+8,x

            lda     ROT_NEG_SINE,x
            sta     ROT_Y_MATRIX+32,x

            inx
            cpx     #4
            bne     @CopyYVals
            rts
            
;********************************************
; ROTATION_Z
; Build 4x4 Z rotation matrix in ROT_Z_MATRIX.
; ROT_Z_ANGLE (0..255)
;********************************************
ROTATION_Z
            GET_SINE ROT_Z_ANGLE, ROT_SINE
            GET_COSINE ROT_Z_ANGLE, ROT_COSINE
            jsr     NEG_ROT_SINE

            lda     #0
            ldx     #0
@ClearZ
            sta     ROT_Z_MATRIX,x
            inx
            cpx     #64
            bne     @ClearZ

            ; Diagonal 1.0 at (2,2) = offset 40 and (3,3) = offset 60
            lda     #1
            sta     ROT_Z_MATRIX+42
            sta     ROT_Z_MATRIX+62

            ; Row 0: [cos, -sin, 0, 0] -> offsets 0 and 4
            ; Row 1: [sin, cos, 0, 0]  -> offsets 16 and 20
            ldx     #0
@CopyZVals
            lda     ROT_COSINE,x
            sta     ROT_Z_MATRIX,x
            sta     ROT_Z_MATRIX+20,x

            lda     ROT_NEG_SINE,x
            sta     ROT_Z_MATRIX+4,x

            lda     ROT_SINE,x
            sta     ROT_Z_MATRIX+16,x

            inx
            cpx     #4
            bne     @CopyZVals
            rts
          
 ;********************************************
; NEG_ROT_SINE
; Compute 32-bit two's complement (-ROT_SINE)
; into ROT_NEG_SINE.
;********************************************
NEG_ROT_SINE
            lda     #0
            sec
            sbc     ROT_SINE
            sta     ROT_NEG_SINE

            lda     #0
            sbc     ROT_SINE+1
            sta     ROT_NEG_SINE+1

            lda     #0
            sbc     ROT_SINE+2
            sta     ROT_NEG_SINE+2

            lda     #0
            sbc     ROT_SINE+3
            sta     ROT_NEG_SINE+3
            rts

;============================================================================
; BUILD ROTATION MATRIX
;
; Rotation order:
;       ROTATION_MATRIX = ROT_Z * ROT_Y * ROT_X
;
; Flags:
;       $01 = X changed
;       $02 = Y changed
;       $04 = Z changed
;============================================================================

BUILD_ROTATION_MATRIX:

            lda     #$00
            sta     @RotFlags

            ;------------------------------------
            ; Check X rotation
            ;------------------------------------
            lda     ROT_X_ANGLE
            cmp     ROT_X_ANGLE_
            beq     @RotY

            ; Rotate X
            sta     ROT_X_ANGLE_
            jsr     ROTATION_X

            lda     @RotFlags
            ora     #$01
            sta     @RotFlags

@RotY:
            ;------------------------------------
            ; Check Y rotation
            ;------------------------------------
            lda     ROT_Y_ANGLE
            cmp     ROT_Y_ANGLE_
            beq     @RotZ

            ; Rotate Y
            sta     ROT_Y_ANGLE_
            jsr     ROTATION_Y

            lda     @RotFlags
            ora     #$02
            sta     @RotFlags

@RotZ:
            ;------------------------------------
            ; Check Z rotation
            ;------------------------------------
            lda     ROT_Z_ANGLE
            cmp     ROT_Z_ANGLE_
            beq     @Create_Rot_ZY

            ; Rotate Z
            sta     ROT_Z_ANGLE_
            jsr     ROTATION_Z

            lda     @RotFlags
            ora     #$04
            sta     @RotFlags

@Create_Rot_ZY:

            ;------------------------------------
            ; Rebuild ZY if Y or Z changed
            ;------------------------------------
            lda     @RotFlags
            and     #$06
            beq     @Build_Final_Rotation

            ; MAT4_A_PTR = ROT_Z_MATRIX
            lda     #<ROT_Z_MATRIX
            sta     MAT4_A_PTR
            lda     #>ROT_Z_MATRIX
            sta     MAT4_A_PTR + 1

            ; MAT4_B_PTR = ROT_Y_MATRIX
            lda     #<ROT_Y_MATRIX
            sta     MAT4_B_PTR
            lda     #>ROT_Y_MATRIX
            sta     MAT4_B_PTR + 1

            ; MAT4_C_PTR = ROT_ZY_MATRIX
            lda     #<ROT_ZY_MATRIX
            sta     MAT4_C_PTR
            lda     #>ROT_ZY_MATRIX
            sta     MAT4_C_PTR + 1

            ; ROT_ZY_MATRIX = ROT_Z_MATRIX * ROT_Y_MATRIX
            jsr     MAT4_MUL


@Build_Final_Rotation:

            ;------------------------------------
            ; Rebuild final rotation if anything
            ; changed
            ;------------------------------------
            lda     @RotFlags
            beq     @Done_Rotation

            ; MAT4_A_PTR = ROT_ZY_MATRIX
            lda     #<ROT_ZY_MATRIX
            sta     MAT4_A_PTR
            lda     #>ROT_ZY_MATRIX
            sta     MAT4_A_PTR + 1

            ; MAT4_B_PTR = ROT_X_MATRIX
            lda     #<ROT_X_MATRIX
            sta     MAT4_B_PTR
            lda     #>ROT_X_MATRIX
            sta     MAT4_B_PTR + 1

            ; MAT4_C_PTR = ROT_MATRIX
            lda     #<ROT_MATRIX
            sta     MAT4_C_PTR
            lda     #>ROT_MATRIX
            sta     MAT4_C_PTR + 1

            ; ROT_MATRIX = ROT_ZY_MATRIX * ROT_X_MATRIX
            jsr     MAT4_MUL

            ; Set flag so we have a new ROT_MATRIX
            lda     #$01
            sta     CREATE_TRANSFORM_MATRIX@ROT_SCALE_Flag
            
@Done_Rotation:
            rts

;============================================================================
; ROTATION MATRIX WORKING STORAGE
;============================================================================

@RotFlags:      .byte   0

ROT_X_ANGLE     .byte   0
ROT_Y_ANGLE     .byte   0
ROT_Z_ANGLE     .byte   0

; new rot angle - for caching
ROT_X_ANGLE_    .byte   0
ROT_Y_ANGLE_    .byte   0
ROT_Z_ANGLE_    .byte   0

ROT_SINE        .word   0, 0
ROT_NEG_SINE    .word   0, 0
ROT_COSINE      .word   0, 0

ROT_X_MATRIX    .ds     64
ROT_Y_MATRIX    .ds     64
ROT_Z_MATRIX    .ds     64

ROT_ZY_MATRIX:  .ds     64
ROT_MATRIX      .ds     64
