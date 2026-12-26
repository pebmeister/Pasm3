;============================================================================
; DRAW_MODEL
;
; Draws the model as wireframe polygons.
;
; Uses:
;   MODEL_PTR
;   PROJECT_VERTEX_COUNT
;   PROJECTION_VECTORS
;   VERTEX_VISIBILITY
;
; Calls:
;   _LINE
;
; Model layout:
;   +0                  Vertex count
;   +1                  Vertex data (12 bytes each)
;   +1+(12*count)       Face count
;   Following           Face definitions
;
;============================================================================

DRAW_MODEL:

        ;------------------------------------------------
        ; Locate the face data
        ;------------------------------------------------

        lda     MODEL_PTR
        sta     DRAW_FACE_PTR
        lda     MODEL_PTR + 1
        sta     DRAW_FACE_PTR + 1

        ; Skip vertex count
        inc     DRAW_FACE_PTR
        bne     @SKIP_VERTICES_START
        inc     DRAW_FACE_PTR + 1

@SKIP_VERTICES_START:
        ldy     #0
        lda     (DRAW_FACE_PTR),y
        sta     DRAW_SKIP_COUNT

        ; Advance past all vertex records
@SKIP_VERTICES:
        lda     DRAW_SKIP_COUNT
        beq     @GET_FACE_COUNT

        clc
        lda     DRAW_FACE_PTR
        adc     #12
        sta     DRAW_FACE_PTR
        lda     DRAW_FACE_PTR + 1
        adc     #0
        sta     DRAW_FACE_PTR + 1

        dec     DRAW_SKIP_COUNT
        jmp     @SKIP_VERTICES

        ;------------------------------------------------
        ; Read face count
        ;------------------------------------------------

@GET_FACE_COUNT:
        ldy     #0
        lda     (DRAW_FACE_PTR),y
        sta     DRAW_FACE_COUNT

        ; Advance past face count
        inc     DRAW_FACE_PTR
        bne     @FACE_LOOP
        inc     DRAW_FACE_PTR + 1

        ;------------------------------------------------
        ; Process faces
        ;------------------------------------------------

@FACE_LOOP:
        lda     DRAW_FACE_COUNT
        bne     @DRAW_CONTINUE
        jmp     @DRAW_DONE
@DRAW_CONTINUE
        ; Read number of vertices in this face
        ldy     #0
        lda     (DRAW_FACE_PTR),y
        sta     DRAW_FACE_VERT_COUNT

        ; Advance past face vertex count
        inc     DRAW_FACE_PTR
        bne     @CHECK_FACE_SIZE
        inc     DRAW_FACE_PTR + 1

@CHECK_FACE_SIZE:
        lda     DRAW_FACE_VERT_COUNT
        cmp     #2
        bcs     @CONTINUE_FACE  
        jmp     @NEXT_FACE

@CONTINUE_FACE
        ;------------------------------------------------
        ; Get first vertex
        ;------------------------------------------------

        ldy     #0
        lda     (DRAW_FACE_PTR),y
        sta     DRAW_FIRST_INDEX
        sta     DRAW_PREV_INDEX

        ; Advance face pointer
        inc     DRAW_FACE_PTR
        bne     @LOAD_FIRST_VERTEX
        inc     DRAW_FACE_PTR + 1

@LOAD_FIRST_VERTEX:
        lda     DRAW_FIRST_INDEX
        sta     DRAW_INDEX
        jsr     GET_PROJECTED_POINT

        lda     DRAW_POINT_X
        sta     DRAW_FIRST_X
        lda     DRAW_POINT_X + 1
        sta     DRAW_FIRST_X + 1
        lda     DRAW_POINT_Y
        sta     DRAW_FIRST_Y

        ; Previous vertex starts as first vertex
        lda     DRAW_FIRST_X
        sta     DRAW_PREV_X
        lda     DRAW_FIRST_X + 1
        sta     DRAW_PREV_X + 1
        lda     DRAW_FIRST_Y
        sta     DRAW_PREV_Y

        ; Remaining vertices
        lda     DRAW_FACE_VERT_COUNT
        sec
        sbc     #1
        sta     DRAW_REMAINING

        ;------------------------------------------------
        ; Draw consecutive edges
        ;------------------------------------------------

@EDGE_LOOP:
        lda     DRAW_REMAINING
        beq     @CLOSE_FACE

        ; Get next vertex index
        ldy     #0
        lda     (DRAW_FACE_PTR),y
        sta     DRAW_INDEX

        ; Advance face pointer
        inc     DRAW_FACE_PTR
        bne     @LOAD_NEXT_VERTEX
        inc     DRAW_FACE_PTR + 1

@LOAD_NEXT_VERTEX:
        jsr     GET_PROJECTED_POINT

        ;-----------------------------------------------
        ; Check visibility of both endpoints
        ;-----------------------------------------------

        ldy     DRAW_PREV_INDEX
        lda     VERTEX_VISIBILITY,y
        beq     @SKIP_EDGE

        ldy     DRAW_INDEX
        lda     VERTEX_VISIBILITY,y
        beq     @SKIP_EDGE

        ;-----------------------------------------------
        ; X0,Y0 = previous vertex
        ; X1,Y1 = current vertex
        ;-----------------------------------------------

        lda     DRAW_PREV_X
        sta     X0
        lda     DRAW_PREV_X + 1
        sta     X0 + 1
        lda     DRAW_PREV_Y
        sta     Y0

        lda     DRAW_POINT_X
        sta     X1
        lda     DRAW_POINT_X + 1
        sta     X1 + 1
        lda     DRAW_POINT_Y
        sta     Y1

        jsr     _LINE

@SKIP_EDGE:
        ; Current vertex becomes previous vertex
        lda     DRAW_INDEX
        sta     DRAW_PREV_INDEX

        lda     DRAW_POINT_X
        sta     DRAW_PREV_X
        lda     DRAW_POINT_X + 1
        sta     DRAW_PREV_X + 1
        lda     DRAW_POINT_Y
        sta     DRAW_PREV_Y

        dec     DRAW_REMAINING
        jmp     @EDGE_LOOP

        ;------------------------------------------------
        ; Close face: last vertex -> first vertex
        ;------------------------------------------------

@CLOSE_FACE:
        ldy     DRAW_PREV_INDEX
        lda     VERTEX_VISIBILITY,y
        beq     @NEXT_FACE

        ldy     DRAW_FIRST_INDEX
        lda     VERTEX_VISIBILITY,y
        beq     @NEXT_FACE

        lda     DRAW_PREV_X
        sta     X0
        lda     DRAW_PREV_X + 1
        sta     X0 + 1
        lda     DRAW_PREV_Y
        sta     Y0

        lda     DRAW_FIRST_X
        sta     X1
        lda     DRAW_FIRST_X + 1
        sta     X1 + 1
        lda     DRAW_FIRST_Y
        sta     Y1

        jsr     _LINE

        ;------------------------------------------------
        ; Next face
        ;------------------------------------------------

@NEXT_FACE:
        dec     DRAW_FACE_COUNT
        jmp     @FACE_LOOP

@DRAW_DONE:
        rts


;============================================================================
; GET_PROJECTED_POINT
;
; Input:
;   DRAW_INDEX
;
; Output:
;   DRAW_POINT_X    2-byte integer X
;   DRAW_POINT_Y    1-byte integer Y
;
; Projected vertex layout:
;   +0..1  X fraction
;   +2..3  X integer
;   +4..5  Y fraction
;   +6     Y integer low byte
;============================================================================

GET_PROJECTED_POINT:

        lda     #<PROJECTION_VECTORS
        sta     DRAW_PROJ_PTR
        lda     #>PROJECTION_VECTORS
        sta     DRAW_PROJ_PTR + 1

        ldx     DRAW_INDEX
        beq     @READ_POINT

@OFFSET_LOOP:
        clc
        lda     DRAW_PROJ_PTR
        adc     #12
        sta     DRAW_PROJ_PTR
        lda     DRAW_PROJ_PTR + 1
        adc     #0
        sta     DRAW_PROJ_PTR + 1

        dex
        bne     @OFFSET_LOOP

@READ_POINT:
        ldy     #2
        lda     (DRAW_PROJ_PTR),y
        sta     DRAW_POINT_X
        iny
        lda     (DRAW_PROJ_PTR),y
        sta     DRAW_POINT_X + 1

        ldy     #6
        lda     (DRAW_PROJ_PTR),y
        sta     DRAW_POINT_Y

        rts
        
DRAW_SKIP_COUNT        .byte   0
DRAW_FACE_COUNT        .byte   0
DRAW_FACE_VERT_COUNT   .byte   0
DRAW_REMAINING         .byte   0

DRAW_INDEX             .byte   0
DRAW_FIRST_INDEX       .byte   0
DRAW_PREV_INDEX        .byte   0

DRAW_POINT_X           .word   0
DRAW_POINT_Y           .byte   0

DRAW_FIRST_X           .word   0
DRAW_FIRST_Y           .byte   0

DRAW_PREV_X            .word   0
DRAW_PREV_Y            .byte   0