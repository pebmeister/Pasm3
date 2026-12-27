;============================================================================
; DRAW_MODEL
;
; Draws the model as wireframe polygons.
;
; Uses:
;   MODEL_PTR
;============================================================================

DRAW_MODEL:

            ;------------------------------------------------
            ; Locate the face data
            ;------------------------------------------------
            ldy     #0
            lda     (MODEL_PTR),y
            sta     @NUM_VERTS
            
            clc
            lda     MODEL_PTR
            adc     #1
            sta     MODEL_VERTEX_PTR
            lda     MODEL_PTR + 1
            adc     #0
            sta     MODEL_VERTEX_PTR + 1

            lda     #0
            sta     @CUR_VERT
@VERT_LOOP
            clc
            lda     MODEL_PTR
            adc     #12
            sta     MODEL_VERTEX_PTR
            lda     MODEL_PTR + 1
            adc     #0
            sta     MODEL_VERTEX_PTR + 1

            inc     @CUR_VERT
            lda     @CUR_VERT
            cmp     @NUM_VERTS
            bne     @VERT_LOOP
            
            lda     MODEL_VERTEX_PTR
            sta     FACE_PTR
            lda     MODEL_VERTEX_PTR + 1
            sta     FACE_PTR + 1
            
            ldy     #0
            lda     (FACE_PTR),y
            sta     @NUM_FACES

            clc
            lda     FACE_PTR
            adc     #1
            sta     FACE_PTR
            lda     FACE_PTR + 1
            adc     #0
            sta     FACE_PTR + 1
            
            lda     #0
            sta     @FACE_INDEX
            
@FACE_LOOP:
            ldy     #0
            lda     (FACE_PTR),y
            sta     @NUM_FACE_VERTS
            
            lda     #0
            sta     @FACE_VERT_INDEX

@FACE_VERT_LOOP
            inc     @FACE_VERT_INDEX
            lda     @FACE_VERT_INDEX
            cmp     @NUM_FACE_VERTS
            bne     @FACE_VERT_LOOP
            
                       
            inc     @FACE_INDEX
            lda     @FACE_INDEX
            cmp     @NUM_FACES
            bne     @FACE_LOOP
            
@NUM_VERTS          .byte   1
@CUR_VERT           .byte   0
@NUM_FACES          .byte   0
@FACE_INDEX         .byte   0
@FACE_NUM           .byte   0
@FIRST_FACE_INDEX   .byte   0
@NUM_FACE_VERTS
@FACE_VERT_INDEX    .byte   0

            
            .byte   0