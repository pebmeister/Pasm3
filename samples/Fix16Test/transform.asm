
;============================================================================
; CREATE TRANSFORM MATRIX
;
; Builds the final 4x4 transformation matrix using:
;
;       TRANSFORM_MATRIX = TRANSLATION_MATRIX * ROT_SCALE_MATRIX
;
;       ROT_SCALE_MATRIX = ROT_MATRIX * SCALING_MATRIX
;
; Matrix multiplication is only performed when the corresponding input
; matrices have changed. This avoids rebuilding matrices unnecessarily.
;
; Dirty flags:
;
;       @ROT_SCALE_Flag
;           Indicates that ROT_MATRIX and/or SCALING_MATRIX have changed.
;
;           Set by:
;               BUILD_ROTATION_MATRIX
;               BUILD_SCALE_MATRIX
;
;           When non-zero:
;               ROT_SCALE_MATRIX is rebuilt.
;               @Translation_Flag is also set to indicate that the final
;               TRANSFORM_MATRIX must be rebuilt.
;
;       @Translation_Flag
;           Indicates that TRANSLATION_MATRIX has changed, or that
;           ROT_SCALE_MATRIX has been rebuilt.
;
;           Set by:
;               BUILD_TRANSLATION
;               CREATE_TRANSFORM_MATRIX (when ROT_SCALE_MATRIX is rebuilt)
;
;           When non-zero:
;               TRANSFORM_MATRIX is rebuilt.
;
;       @Transform_Flag
;           Output flag indicating whether TRANSFORM_MATRIX was rebuilt
;           during this call.
;
;           Cleared at the start of the routine.
;           Set to 1 after the final MAT4_MUL completes.
;
;           The caller can use this flag to determine whether the
;           transformation matrix contains new data.
;
; Processing:
;
;       1. Clear all dirty/output flags.
;       2. Check and rebuild the rotation matrix if necessary.
;       3. Check and rebuild the scaling matrix if necessary.
;       4. Check and rebuild the translation matrix if necessary.
;       5. Rebuild ROT_SCALE_MATRIX only when rotation or scale changed.
;       6. Rebuild TRANSFORM_MATRIX only when translation or ROT_SCALE
;          changed.
;
; Inputs:
;       Rotation, scale and translation parameters used by the
;       individual matrix-building routines.
;
; Outputs:
;       ROT_SCALE_MATRIX
;       TRANSFORM_MATRIX
;       @Transform_Flag
;
;============================================================================

CREATE_TRANSFORM_MATRIX:
            lda     #$00
            sta     @ROT_Scale_Flag
            sta     @Transform_Flag
            sta     @Translation_Flag

            jsr     BUILD_ROTATION_MATRIX
            jsr     BUILD_SCALE_MATRIX
            jsr     BUILD_TRANSLATION

            ; check if ROT_MATRIX or SCALING_MATRIX changed
            lda     @ROT_SCALE_Flag
            beq     @BUILD_TRANSFORM_MAT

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
            ; check if TRANSLATION_MATRIX or @ROT_SCALE_MATRIX changed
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

@ROT_Scale_Flag     .byte   0
@Translation_Flag   .byte   0
@Transform_Flag     .byte   0

@ROT_SCALE_MATRIX   .ds     64
TRANSFORM_MATRIX    .ds     64
