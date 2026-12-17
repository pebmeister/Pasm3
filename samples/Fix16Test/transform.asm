
CREATE_TRANSFORM_MATRIX:
            lda     #$00
            sta     @ROT_Scale_Flag
            sta     @Transform_Flag
            sta     @Translation_Flag

            jsr     BUILD_ROTATION_MATRIX
            jsr     BUILD_SCALE_MATRIX
            jsr     BUILD_TRANSLATION

            lda     @ROT_SCALE_Flag
            bne     @BUILD_TRANSFORM_MAT

            ; MAT4_A_PTR = ROT_MATRIX
            lda     #<ROT_MATRIX
            sta     MAT4_A_PTR
            lda     #>ROT_MATRIX
            sta     MAT4_A_PTR + 1

            ; MAT4_B_PTR = SCALING_MATRIX
            lda     #<SCALING_MATRIX
            sta     MAT4_B_PTR
            lda     #>SCALING_MATRIX
            sta     MAT4_B_PTR + 1

            ; MAT4_C_PTR = @ROT_SCALE_MATRIX
            lda     #<@ROT_SCALE_MATRIX
            sta     MAT4_C_PTR
            lda     #>@ROT_SCALE_MATRIX
            sta     MAT4_C_PTR + 1

            ; @ROT_SCALE_MATRIX = ROT_MATRIX * SCALING_MATRIX
            jsr     MAT4_MUL

            ;  set flag so we build Transform maxtrix
            lda     #02
            sta     @Translation_Flag

@BUILD_TRANSFORM_MAT
            lda     @Translation_Flag
            beq     @Done

            ; MAT4_A_PTR = TRANSLATION_MATRIX
            lda     #<TRANSLATION_MATRIX
            sta     MAT4_A_PTR
            lda     #>TRANSLATION_MATRIX
            sta     MAT4_A_PTR + 1

            ; MAT4_B_PTR = @ROT_SCALE_MATRIX
            lda     #<@ROT_SCALE_MATRIX
            sta     MAT4_B_PTR
            lda     #>@ROT_SCALE_MATRIX
            sta     MAT4_B_PTR + 1

            ; MAT4_C_PTR = TRANSFORM_MATRIX
            lda     #<TRANSFORM_MATRIX
            sta     MAT4_C_PTR
            lda     #>TRANSFORM_MATRIX
            sta     MAT4_C_PTR + 1

            ; TRANSFORM_MATRIX = TRANSLATION_MATRIX * @ROT_SCALE_MATRIX
            jsr     MAT4_MUL

            lda     #$01
            sta     @Transform_Flag
@Done
            rts

@ROT_SCALE_Flag     .byte   0
@Translation_Flag   .byte   0
@Transform_Flag     .byte   0

@ROT_SCALE_MATRIX   .ds     64
TRANSFORM_MATRIX    .ds     64
