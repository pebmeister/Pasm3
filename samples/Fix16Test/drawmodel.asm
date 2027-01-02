;============================================================================
; DRAW_MODEL
; Draw visible model faces as wireframe polygons.
;
; Back-face culling:
;   CROSS = (X1-X0)*(Y2-Y0) - (Y1-Y0)*(X2-X0)
;   CROSS > 0  : visible
;   CROSS <= 0 : culled
;
; Uses:
;   MODEL_PTR, FACE_PTR, PROJECT_VERTEX_PTR
;   VERTEX_VISIBILITY, PROJECTION_VECTORS
;   FIX16_A_PTR, FIX16_B_PTR, FIX16_RESULT_PTR
;   X0, X1, Y0, Y1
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
        jsr     @ADVANCE_FACE_PTR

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
        jsr     @ADVANCE_FACE_PTR

        lda     #0
        sta     @FACE_INDEX

@FACE_LOOP:
        lda     @FACE_INDEX
        cmp     @NUM_FACES
        bne     @CONTINUE
        jmp     @DONE
@CONTINUE
        ldy     #0
        lda     (FACE_PTR),y
        sta     @NUM_FACE_VERTS
        jsr     @ADVANCE_FACE_PTR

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

        ; Test the face before drawing its edges.
        ; FACE_PTR now points at the second vertex index.
        jsr     @TEST_FACE
        beq     @SKIP_CULLED_FACE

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
        jmp     @NEXT_FACE

@SKIP_CULLED_FACE:
        ; FACE_PTR currently points at the second index.
        ; Skip the remaining NUM_FACE_VERTS - 1 indices.
        lda     @NUM_FACE_VERTS
        sec
        sbc     #1
        sta     @SKIP_COUNT

@SKIP_CULLED_INDICES:
        lda     @SKIP_COUNT
        beq     @NEXT_FACE
        jsr     @ADVANCE_FACE_PTR
        dec     @SKIP_COUNT
        jmp     @SKIP_CULLED_INDICES

@NEXT_FACE:
        inc     @FACE_INDEX
        jmp     @FACE_LOOP

@DONE:
        rts


;----------------------------------------------------------------------------
; Advance FACE_PTR by one byte.
;----------------------------------------------------------------------------
@ADVANCE_FACE_PTR:
        inc     FACE_PTR
        bne     @ADVANCE_FACE_DONE
        inc     FACE_PTR+1
@ADVANCE_FACE_DONE:
        rts


;----------------------------------------------------------------------------
; Draw PREVIOUS_INDEX -> CURRENT_INDEX, only when both are visible.
;----------------------------------------------------------------------------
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


;----------------------------------------------------------------------------
; Set PROJECT_VERTEX_PTR = PROJECTION_VECTORS + A*12.
;----------------------------------------------------------------------------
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


;----------------------------------------------------------------------------
; TEST_FACE
;
; FACE_PTR points at the second vertex index.
; Reads the first three indices using a separate pointer so FACE_PTR
; remains unchanged for the normal drawing loop.
;
; Returns:
;   A = 1 : face visible
;   A = 0 : face culled
;
; Faces with fewer than three vertices are not culled.
;----------------------------------------------------------------------------
@TEST_FACE:
        lda     @NUM_FACE_VERTS
        cmp     #3
        bcs     @TEST_FACE_HAS_THREE
        lda     #1
        rts

@TEST_FACE_HAS_THREE:
        ; CULL_FACE_PTR = FACE_PTR - 1 (first vertex index).
        sec
        lda     FACE_PTR
        sbc     #1
        sta     CULL_FACE_PTR
        lda     FACE_PTR+1
        sbc     #0
        sta     CULL_FACE_PTR+1

        ; Read first three face indices.
        ldy     #0
        lda     (CULL_FACE_PTR),y
        sta     @CULL_INDEX0

        iny
        lda     (CULL_FACE_PTR),y
        sta     @CULL_INDEX1

        iny
        lda     (CULL_FACE_PTR),y
        sta     @CULL_INDEX2

        ; All three vertices must be visible.
        ldy     @CULL_INDEX0
        lda     VERTEX_VISIBILITY,y
        bne     @VIS1
        jmp     @FACE_NOT_VISIBLE
@VIS1
        ldy     @CULL_INDEX1
        lda     VERTEX_VISIBILITY,y
        bne     @VIS2
        jmp     @FACE_NOT_VISIBLE
@VIS2
        ldy     @CULL_INDEX2
        lda     VERTEX_VISIBILITY,y
        bne     @VISABLE
        jmp     @FACE_NOT_VISIBLE
@VISABLE
        ; Load projected X/Y for vertex 0.
        lda     @CULL_INDEX0
        jsr     @LOAD_CULL_VERTEX

        ldy     #0
@COPY_V0:
        lda     @CULL_X,y
        sta     @FACE_X0,y
        lda     @CULL_Y,y
        sta     @FACE_Y0,y
        iny
        cpy     #4
        bne     @COPY_V0

        ; Load projected X/Y for vertex 1.
        lda     @CULL_INDEX1
        jsr     @LOAD_CULL_VERTEX

        ldy     #0
@COPY_V1:
        lda     @CULL_X,y
        sta     @FACE_X1,y
        lda     @CULL_Y,y
        sta     @FACE_Y1,y
        iny
        cpy     #4
        bne     @COPY_V1

        ; Load projected X/Y for vertex 2.
        lda     @CULL_INDEX2
        jsr     @LOAD_CULL_VERTEX

        ldy     #0
@COPY_V2:
        lda     @CULL_X,y
        sta     @FACE_X2,y
        lda     @CULL_Y,y
        sta     @FACE_Y2,y
        iny
        cpy     #4
        bne     @COPY_V2

        ; DX1 = X1 - X0
        lda     #<@FACE_X1
        sta     FIX16_A_PTR
        lda     #>@FACE_X1
        sta     FIX16_A_PTR+1

        lda     #<@FACE_X0
        sta     FIX16_B_PTR
        lda     #>@FACE_X0
        sta     FIX16_B_PTR+1

        lda     #<@FACE_DX1
        sta     FIX16_RESULT_PTR
        lda     #>@FACE_DX1
        sta     FIX16_RESULT_PTR+1

        jsr     FIX16_SUB

        ; DY1 = Y1 - Y0
        lda     #<@FACE_Y1
        sta     FIX16_A_PTR
        lda     #>@FACE_Y1
        sta     FIX16_A_PTR+1

        lda     #<@FACE_Y0
        sta     FIX16_B_PTR
        lda     #>@FACE_Y0
        sta     FIX16_B_PTR+1

        lda     #<@FACE_DY1
        sta     FIX16_RESULT_PTR
        lda     #>@FACE_DY1
        sta     FIX16_RESULT_PTR+1

        jsr     FIX16_SUB

        ; DX2 = X2 - X0
        lda     #<@FACE_X2
        sta     FIX16_A_PTR
        lda     #>@FACE_X2
        sta     FIX16_A_PTR+1

        lda     #<@FACE_X0
        sta     FIX16_B_PTR
        lda     #>@FACE_X0
        sta     FIX16_B_PTR+1

        lda     #<@FACE_DX2
        sta     FIX16_RESULT_PTR
        lda     #>@FACE_DX2
        sta     FIX16_RESULT_PTR+1

        jsr     FIX16_SUB

        ; DY2 = Y2 - Y0
        lda     #<@FACE_Y2
        sta     FIX16_A_PTR
        lda     #>@FACE_Y2
        sta     FIX16_A_PTR+1

        lda     #<@FACE_Y0
        sta     FIX16_B_PTR
        lda     #>@FACE_Y0
        sta     FIX16_B_PTR+1

        lda     #<@FACE_DY2
        sta     FIX16_RESULT_PTR
        lda     #>@FACE_DY2
        sta     FIX16_RESULT_PTR+1

        jsr     FIX16_SUB

        ; PRODUCT_A = DX1 * DY2
        lda     #<@FACE_DX1
        sta     FIX16_A_PTR
        lda     #>@FACE_DX1
        sta     FIX16_A_PTR+1

        lda     #<@FACE_DY2
        sta     FIX16_B_PTR
        lda     #>@FACE_DY2
        sta     FIX16_B_PTR+1

        lda     #<@FACE_PRODUCT_A
        sta     FIX16_RESULT_PTR
        lda     #>@FACE_PRODUCT_A
        sta     FIX16_RESULT_PTR+1

        jsr     FIX16_MUL

        ; PRODUCT_B = DY1 * DX2
        lda     #<@FACE_DY1
        sta     FIX16_A_PTR
        lda     #>@FACE_DY1
        sta     FIX16_A_PTR+1

        lda     #<@FACE_DX2
        sta     FIX16_B_PTR
        lda     #>@FACE_DX2
        sta     FIX16_B_PTR+1

        lda     #<@FACE_PRODUCT_B
        sta     FIX16_RESULT_PTR
        lda     #>@FACE_PRODUCT_B
        sta     FIX16_RESULT_PTR+1

        jsr     FIX16_MUL

        ; CROSS = PRODUCT_A - PRODUCT_B
        lda     #<@FACE_PRODUCT_A
        sta     FIX16_A_PTR
        lda     #>@FACE_PRODUCT_A
        sta     FIX16_A_PTR+1

        lda     #<@FACE_PRODUCT_B
        sta     FIX16_B_PTR
        lda     #>@FACE_PRODUCT_B
        sta     FIX16_B_PTR+1

        lda     #<@FACE_CROSS
        sta     FIX16_RESULT_PTR
        lda     #>@FACE_CROSS
        sta     FIX16_RESULT_PTR+1

        jsr     FIX16_SUB

        ; Old TEST_FACE behaviour: strictly positive is visible.
        lda     @FACE_CROSS+3
        bmi     @FACE_NOT_VISIBLE

        ora     @FACE_CROSS
        ora     @FACE_CROSS+1
        ora     @FACE_CROSS+2
        beq     @FACE_NOT_VISIBLE

        lda     #1
        rts

@FACE_NOT_VISIBLE:
        lda     #0
        rts


;----------------------------------------------------------------------------
; Load projected vertex X and Y into @CULL_X and @CULL_Y.
;
; Input:
;   A = vertex index
;
; Projected vertex layout:
;   X = offsets 0..3
;   Y = offsets 4..7
;----------------------------------------------------------------------------
@LOAD_CULL_VERTEX:
        jsr     @SET_PROJECTED_PTR

        ldy     #0
@LOAD_CULL_X:
        lda     (PROJECT_VERTEX_PTR),y
        sta     @CULL_X,y
        iny
        cpy     #4
        bne     @LOAD_CULL_X

        ldy     #4
@LOAD_CULL_Y:
        lda     (PROJECT_VERTEX_PTR),y
        sta     @CULL_Y-4,y
        iny
        cpy     #8
        bne     @LOAD_CULL_Y

        rts


;----------------------------------------------------------------------------
; DRAW_MODEL private storage
;----------------------------------------------------------------------------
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

@CULL_INDEX0:       .byte 0
@CULL_INDEX1:       .byte 0
@CULL_INDEX2:       .byte 0

@CULL_X:            .ds 4
@CULL_Y:            .ds 4

@FACE_X0:           .ds 4
@FACE_Y0:           .ds 4
@FACE_X1:           .ds 4
@FACE_Y1:           .ds 4
@FACE_X2:           .ds 4
@FACE_Y2:           .ds 4

@FACE_DX1:          .ds 4
@FACE_DY1:          .ds 4
@FACE_DX2:          .ds 4
@FACE_DY2:          .ds 4

@FACE_PRODUCT_A:    .ds 4
@FACE_PRODUCT_B:    .ds 4
@FACE_CROSS:        .ds 4
