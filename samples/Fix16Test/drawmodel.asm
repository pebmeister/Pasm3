;============================================================================
; DRAW_MODEL
; Draw all model faces as wireframe polygons.
; Uses MODEL_PTR, FACE_PTR, PROJECT_VERTEX_PTR, VERTEX_VISIBILITY,
;      PROJECTION_VECTORS and the _LINE argument variables.
;============================================================================
DRAW_MODEL:
        ; FACE_PTR = MODEL_PTR + 1 + (vertex_count * 12)
        ldy     #0
        lda     (MODEL_PTR),y
        sta     @NUM_VERTS
        lda     MODEL_PTR
        sta     FACE_PTR
        lda     MODEL_PTR+1
        sta     FACE_PTR+1
        jsr     @ADVANCE_FACE_PTR       ; skip vertex count

@SKIP_VERTICES:
        lda     @NUM_VERTS
        beq     @READ_FACE_COUNT
        clc
        lda     FACE_PTR
        adc     #12
        sta     FACE_PTR
        bcc     @SKIP_VERT_NO_CARRY
        inc     FACE_PTR+1
@SKIP_VERT_NO_CARRY:
        dec     @NUM_VERTS
        jmp     @SKIP_VERTICES

@READ_FACE_COUNT:
        ldy     #0
        lda     (FACE_PTR),y
        sta     @NUM_FACES
        jsr     @ADVANCE_FACE_PTR       ; first face record
        lda     #0
        sta     @FACE_INDEX

@FACE_LOOP:
        lda     @FACE_INDEX
        cmp     @NUM_FACES
        beq     @DONE

        ldy     #0
        lda     (FACE_PTR),y
        sta     @NUM_FACE_VERTS
        jsr     @ADVANCE_FACE_PTR       ; first vertex index

        ; A face with fewer than two vertices has no edges.
        lda     @NUM_FACE_VERTS
        cmp     #2
        bcs     @FACE_HAS_EDGES
        sta     @SKIP_COUNT
@SKIP_BAD_FACE:
        lda     @SKIP_COUNT
        beq     @NEXT_FACE
        jsr     @ADVANCE_FACE_PTR
        dec     @SKIP_COUNT
        jmp     @SKIP_BAD_FACE

@FACE_HAS_EDGES:
        ldy     #0
        lda     (FACE_PTR),y
        sta     @FIRST_INDEX
        sta     @PREVIOUS_INDEX
        jsr     @ADVANCE_FACE_PTR
        lda     #1
        sta     @FACE_VERT_INDEX

@FACE_EDGE_LOOP:
        lda     @FACE_VERT_INDEX
        cmp     @NUM_FACE_VERTS
        beq     @CLOSE_FACE

        ldy     #0
        lda     (FACE_PTR),y
        sta     @CURRENT_INDEX
        jsr     @DRAW_EDGE
        lda     @CURRENT_INDEX
        sta     @PREVIOUS_INDEX
        jsr     @ADVANCE_FACE_PTR
        inc     @FACE_VERT_INDEX
        jmp     @FACE_EDGE_LOOP

@CLOSE_FACE:
        lda     @FIRST_INDEX
        sta     @CURRENT_INDEX
        jsr     @DRAW_EDGE

@NEXT_FACE:
        inc     @FACE_INDEX
        jmp     @FACE_LOOP

@DONE:
        rts

; Advance FACE_PTR by one byte.
@ADVANCE_FACE_PTR:
        inc     FACE_PTR
        bne     @ADVANCE_FACE_DONE
        inc     FACE_PTR+1
@ADVANCE_FACE_DONE:
        rts

; Draw PREVIOUS_INDEX -> CURRENT_INDEX, only when both are visible.
@DRAW_EDGE:
        ldy     @PREVIOUS_INDEX
        lda     VERTEX_VISIBILITY,y
        beq     @DRAW_EDGE_DONE
        ldy     @CURRENT_INDEX
        lda     VERTEX_VISIBILITY,y
        beq     @DRAW_EDGE_DONE

        lda     @PREVIOUS_INDEX
        jsr     @SET_PROJECTED_PTR
        ldy     #2
        lda     (PROJECT_VERTEX_PTR),y
        sta     X0
        iny
        lda     (PROJECT_VERTEX_PTR),y
        sta     X0+1
        ldy     #6
        lda     (PROJECT_VERTEX_PTR),y
        sta     Y0

        lda     @CURRENT_INDEX
        jsr     @SET_PROJECTED_PTR
        ldy     #2
        lda     (PROJECT_VERTEX_PTR),y
        sta     X1
        iny
        lda     (PROJECT_VERTEX_PTR),y
        sta     X1+1
        ldy     #6
        lda     (PROJECT_VERTEX_PTR),y
        sta     Y1

        jsr     _LINE
@DRAW_EDGE_DONE:
        rts

; Set PROJECT_VERTEX_PTR = PROJECTION_VECTORS + A*12.
@SET_PROJECTED_PTR:
        sta     @PTR_INDEX
        lda     #<PROJECTION_VECTORS
        sta     PROJECT_VERTEX_PTR
        lda     #>PROJECTION_VECTORS
        sta     PROJECT_VERTEX_PTR+1
@PTR_ADD_LOOP:
        lda     @PTR_INDEX
        beq     @PTR_ADD_DONE
        clc
        lda     PROJECT_VERTEX_PTR
        adc     #12
        sta     PROJECT_VERTEX_PTR
        bcc     @PTR_ADD_NO_CARRY
        inc     PROJECT_VERTEX_PTR+1
@PTR_ADD_NO_CARRY:
        dec     @PTR_INDEX
        jmp     @PTR_ADD_LOOP
@PTR_ADD_DONE:
        rts

@NUM_VERTS:         .byte 0
@NUM_FACES:         .byte 0
@FACE_INDEX:        .byte 0
@NUM_FACE_VERTS:    .byte 0
@FACE_VERT_INDEX:   .byte 0
@FIRST_INDEX:       .byte 0
@PREVIOUS_INDEX:    .byte 0
@CURRENT_INDEX:     .byte 0
@PTR_INDEX:         .byte 0
@SKIP_COUNT:        .byte 0
