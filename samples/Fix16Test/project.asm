; Maximum number of vertices supported by the projection pipeline.
; Increase this equate if larger models are needed.

MAX_MODEL_VERTICES = 20


; One byte per vertex:
;   0 = clipped
;   1 = visible

VERTEX_VISIBILITY:
        .var  VERT_INDEX = 0
        .while VERT_INDEX < MAX_MODEL_VERTICES -1
            .word   0
            .print push
            .print off
            VERT_INDEX = VERT_INDEX + 2 
            .print pop
        .wend

;============================================================================
; PROJECT_DEPTH_CLIP
;
; Reads the model's vertex Z coordinates and marks each vertex as visible
; or clipped.
;
; Input:
;       MODEL_PTR -> model structure
;
; Output:
;       VERTEX_VISIBILITY[x]
;           0 = clipped
;           1 = visible
;
;       C = 1  clipping completed
;       C = 0  model vertex count exceeds MAX_MODEL_VERTICES
;
; Uses:
;       FIX16_CMP
;       FIX16_A_PTR
;       FIX16_B_PTR
;
; Clobbers:
;       A, X, Y
;============================================================================

PROJECT_DEPTH_CLIP:

        ;------------------------------------
        ; Read and validate vertex count
        ;------------------------------------

        ldy     #0
        lda     (MODEL_PTR),y
        sta     PROJECT_VERTEX_COUNT

        cmp     #MAX_MODEL_VERTICES
        bcc     @CountOK
        beq     @CountOK

        ; Too many vertices for our buffer.
        clc
        rts

@CountOK:

        ;------------------------------------
        ; Point to first vertex.
        ; MODEL_PTR + 1 = first vertex.
        ;------------------------------------

        clc
        lda     MODEL_PTR
        adc     #1
        sta     PROJECT_VERTEX_PTR

        lda     MODEL_PTR + 1
        adc     #0
        sta     PROJECT_VERTEX_PTR + 1

        ldx     #0

@VertexLoop:

        cpx     PROJECT_VERTEX_COUNT
        beq     @Complete

        ; Mark vertex clipped until both tests pass.
        lda     #0
        sta     VERTEX_VISIBILITY,x

        ;------------------------------------
        ; Calculate pointer to vertex Z.
        ; Vertex layout: X(4), Y(4), Z(4).
        ;------------------------------------

        clc
        lda     PROJECT_VERTEX_PTR
        adc     #8
        sta     FIX16_A_PTR

        lda     PROJECT_VERTEX_PTR + 1
        adc     #0
        sta     FIX16_A_PTR + 1

        ;------------------------------------
        ; Test Z >= NEAR
        ;------------------------------------

        lda     #<NEAR
        sta     FIX16_B_PTR
        lda     #>NEAR
        sta     FIX16_B_PTR + 1

        jsr     FIX16_CMP
        bcc     @NextVertex

        ;------------------------------------
        ; Test FAR >= Z
        ;------------------------------------

        ; B points to vertex Z.
        lda     FIX16_A_PTR
        sta     FIX16_B_PTR
        lda     FIX16_A_PTR + 1
        sta     FIX16_B_PTR + 1

        ; A points to FAR.
        lda     #<FAR
        sta     FIX16_A_PTR
        lda     #>FAR
        sta     FIX16_A_PTR + 1

        jsr     FIX16_CMP
        bcc     @NextVertex

        ;------------------------------------
        ; Both tests passed: vertex visible.
        ;------------------------------------

        lda     #1
        sta     VERTEX_VISIBILITY,x

@NextVertex:

        ; Advance to next vertex (12 bytes).
        clc
        lda     PROJECT_VERTEX_PTR
        adc     #12
        sta     PROJECT_VERTEX_PTR

        lda     PROJECT_VERTEX_PTR + 1
        adc     #0
        sta     PROJECT_VERTEX_PTR + 1

        inx
        jmp     @VertexLoop

@Complete:
        sec
        rts

PROJECTED_VERTICES:
        .ds     MAX_MODEL_VERTICES * 8
;----------------------------------------------------------------------------
; Projection working storage
;----------------------------------------------------------------------------

PROJECT_TEMP:
        .ds     4

HALF_WIDTH:
        .ds     4

HALF_HEIGHT:
        .ds     4
