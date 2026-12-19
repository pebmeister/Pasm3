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
; INIT_PROJECTION
;
; Calculate the projection window centre.
;
; HALF_WIDTH  = Screen_Width / 2
; HALF_HEIGHT = Screen_Height / 2
;============================================================================

INIT_PROJECTION:

        ; HALF_WIDTH = Screen_Width

        lda     #<Screen_Width
        sta     FIX16_A_PTR
        lda     #>Screen_Width
        sta     FIX16_A_PTR + 1

        lda     #<HALF_WIDTH
        sta     FIXPTR
        lda     #>HALF_WIDTH
        sta     FIXPTR + 1

        ldy     #0
@CopyWidth:
        lda     (FIX16_A_PTR),y
        sta     (FIXPTR),y
        iny
        cpy     #4
        bne     @CopyWidth

        lda     #<HALF_WIDTH
        sta     FIX16_A_PTR
        lda     #>HALF_WIDTH
        sta     FIX16_A_PTR + 1

        jsr     FIX16_DIV2

        ; HALF_HEIGHT = Screen_Height

        lda     #<Screen_Height
        sta     FIX16_A_PTR
        lda     #>Screen_Height
        sta     FIX16_A_PTR + 1

        lda     #<HALF_HEIGHT
        sta     FIXPTR
        lda     #>HALF_HEIGHT
        sta     FIXPTR + 1

        ldy     #0
@CopyHeight:
        lda     (FIX16_A_PTR),y
        sta     (FIXPTR),y
        iny
        cpy     #4
        bne     @CopyHeight

        lda     #<HALF_HEIGHT
        sta     FIX16_A_PTR
        lda     #>HALF_HEIGHT
        sta     FIX16_A_PTR + 1

        jsr     FIX16_DIV2

        rts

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

;============================================================================
; PROJECT_VERTICES
;
; Projects depth-clipped vertices into screen coordinates.
;
; Source vertex layout:
;   +0  X (4 bytes)
;   +4  Y (4 bytes)
;   +8  Z (4 bytes)
;   Total: 12 bytes
;
; Destination vertex layout:
;   +0  Screen X (4 bytes)
;   +4  Screen Y (4 bytes)
;   Total: 8 bytes
;
; Uses:
;   PROJECT_VERTEX_PTR       Source vertex pointer (zero page)
;   PROJECT_VERTEX_DEST_PTR  Destination pointer (zero page)
;   PROJECT_VERTEX_COUNT     Number of vertices
;   PROJECT_VERTEX_INDEX     Current vertex index
;
; Returns:
;   C = 1  Success
;   C = 0  Invalid vertex count
;============================================================================

PROJECT_VERTICES:
        jsr     INIT_PROJECTION

        ; First perform depth clipping.
        jsr     PROJECT_DEPTH_CLIP
        bcs     @StartProjection

        ; Invalid model vertex count.
        rts

@StartProjection:

        ;------------------------------------------------------------
        ; Initialize source pointer = MODEL_PTR + 1
        ;------------------------------------------------------------

        clc
        lda     MODEL_PTR
        adc     #1
        sta     PROJECT_VERTEX_PTR

        lda     MODEL_PTR+1
        adc     #0
        sta     PROJECT_VERTEX_PTR+1

        ;------------------------------------------------------------
        ; Initialize destination pointer
        ;------------------------------------------------------------

        lda     #<PROJECTED_VERTICES
        sta     PROJECT_VERTEX_DEST_PTR

        lda     #>PROJECTED_VERTICES
        sta     PROJECT_VERTEX_DEST_PTR+1

        lda     #0
        sta     PROJECT_VERTEX_INDEX

;============================================================================
; PROCESS EACH VERTEX
;============================================================================

@VertexLoop:

        lda     PROJECT_VERTEX_INDEX
        cmp     PROJECT_VERTEX_COUNT
        bne     @ProjectionNotDone
        jmp     @ProjectionDone

        ;------------------------------------------------------------
        ; Clear projected vertex output.
        ;------------------------------------------------------------
@ProjectionNotDone
        ldy     #0
        lda     #0

@ClearOutput:
        sta     (PROJECT_VERTEX_DEST_PTR),y
        iny
        cpy     #8
        bne     @ClearOutput

        ;------------------------------------------------------------
        ; Skip vertices rejected by depth clipping.
        ;------------------------------------------------------------

        ldx     PROJECT_VERTEX_INDEX
        lda     VERTEX_VISIBILITY,x
        bne     @ContinueVertex
        jmp     @NextVertex

@ContinueVertex:
        ;------------------------------------------------------------
        ; Check Z != 0.
        ;------------------------------------------------------------

        clc
        lda     PROJECT_VERTEX_PTR
        adc     #8
        sta     FIX16_A_PTR

        lda     PROJECT_VERTEX_PTR+1
        adc     #0
        sta     FIX16_A_PTR+1

        ldy     #0
        lda     (FIX16_A_PTR),y
        iny
        ora     (FIX16_A_PTR),y
        iny
        ora     (FIX16_A_PTR),y
        iny
        ora     (FIX16_A_PTR),y
        bne     @Inbounds
        jmp     @OutOfBounds

@Inbounds:
        ;============================================================
        ; PROJECT X
        ;
        ; projectedX = (FOV * vertex.X) / vertex.Z
        ; screenX    = HALF_WIDTH + projectedX
        ;============================================================

        ; FIX16_A_PTR = vertex.X

        lda     PROJECT_VERTEX_PTR
        sta     FIX16_A_PTR

        lda     PROJECT_VERTEX_PTR+1
        sta     FIX16_A_PTR+1

        ; FIX16_B_PTR = Fov

        lda     #<Fov
        sta     FIX16_B_PTR

        lda     #>Fov
        sta     FIX16_B_PTR+1

        ; FIX16_RESULT_PTR = PROJECT_TEMP

        lda     #<PROJECT_TEMP
        sta     FIX16_RESULT_PTR

        lda     #>PROJECT_TEMP
        sta     FIX16_RESULT_PTR+1

        jsr     FIX16_MUL

        ;------------------------------------------------------------
        ; Divide PROJECT_TEMP by vertex.Z.
        ; Result goes into projected X.
        ;------------------------------------------------------------

        lda     #<PROJECT_TEMP
        sta     FIX16_A_PTR

        lda     #>PROJECT_TEMP
        sta     FIX16_A_PTR+1

        ; FIX16_B_PTR = vertex.Z

        clc
        lda     PROJECT_VERTEX_PTR
        adc     #8
        sta     FIX16_B_PTR

        lda     PROJECT_VERTEX_PTR+1
        adc     #0
        sta     FIX16_B_PTR+1

        ; FIX16_RESULT_PTR = destination X

        lda     PROJECT_VERTEX_DEST_PTR
        sta     FIX16_RESULT_PTR

        lda     PROJECT_VERTEX_DEST_PTR+1
        sta     FIX16_RESULT_PTR+1

        jsr     FIX16_DIV

        ;------------------------------------------------------------
        ; screenX = HALF_WIDTH + projectedX
        ;------------------------------------------------------------

        lda     #<HALF_WIDTH
        sta     FIX16_A_PTR

        lda     #>HALF_WIDTH
        sta     FIX16_A_PTR+1

        lda     PROJECT_VERTEX_DEST_PTR
        sta     FIX16_B_PTR

        lda     PROJECT_VERTEX_DEST_PTR+1
        sta     FIX16_B_PTR+1

        lda     PROJECT_VERTEX_DEST_PTR
        sta     FIX16_RESULT_PTR

        lda     PROJECT_VERTEX_DEST_PTR+1
        sta     FIX16_RESULT_PTR+1

        jsr     FIX16_ADD

        ;============================================================
        ; PROJECT Y
        ;
        ; projectedY = (FOV * vertex.Y) / vertex.Z
        ; screenY    = HALF_HEIGHT - projectedY
        ;============================================================

        ; FIX16_A_PTR = vertex.Y

        clc
        lda     PROJECT_VERTEX_PTR
        adc     #4
        sta     FIX16_A_PTR

        lda     PROJECT_VERTEX_PTR+1
        adc     #0
        sta     FIX16_A_PTR+1

        ; FIX16_B_PTR = Fov

        lda     #<Fov
        sta     FIX16_B_PTR

        lda     #>Fov
        sta     FIX16_B_PTR+1

        ; FIX16_RESULT_PTR = PROJECT_TEMP

        lda     #<PROJECT_TEMP
        sta     FIX16_RESULT_PTR

        lda     #>PROJECT_TEMP
        sta     FIX16_RESULT_PTR+1

        jsr     FIX16_MUL

        ;------------------------------------------------------------
        ; Divide PROJECT_TEMP by vertex.Z.
        ; Result goes into projected Y.
        ;------------------------------------------------------------

        lda     #<PROJECT_TEMP
        sta     FIX16_A_PTR

        lda     #>PROJECT_TEMP
        sta     FIX16_A_PTR+1

        ; FIX16_B_PTR = vertex.Z

        clc
        lda     PROJECT_VERTEX_PTR
        adc     #8
        sta     FIX16_B_PTR

        lda     PROJECT_VERTEX_PTR+1
        adc     #0
        sta     FIX16_B_PTR+1

        ; FIX16_RESULT_PTR = destination Y

        clc
        lda     PROJECT_VERTEX_DEST_PTR
        adc     #4
        sta     FIX16_RESULT_PTR

        lda     PROJECT_VERTEX_DEST_PTR+1
        adc     #0
        sta     FIX16_RESULT_PTR+1

        jsr     FIX16_DIV

        ;------------------------------------------------------------
        ; screenY = HALF_HEIGHT - projectedY
        ;------------------------------------------------------------

        lda     #<HALF_HEIGHT
        sta     FIX16_A_PTR

        lda     #>HALF_HEIGHT
        sta     FIX16_A_PTR+1

        ; FIX16_B_PTR = destination Y

        clc
        lda     PROJECT_VERTEX_DEST_PTR
        adc     #4
        sta     FIX16_B_PTR

        lda     PROJECT_VERTEX_DEST_PTR+1
        adc     #0
        sta     FIX16_B_PTR+1

        ; FIX16_RESULT_PTR = destination Y

        clc
        lda     PROJECT_VERTEX_DEST_PTR
        adc     #4
        sta     FIX16_RESULT_PTR

        lda     PROJECT_VERTEX_DEST_PTR+1
        adc     #0
        sta     FIX16_RESULT_PTR+1

        jsr     FIX16_SUB

        ;============================================================
        ; SCREEN BOUNDS CHECKS
        ;
        ; 0 <= X < Screen_Width
        ; 0 <= Y < Screen_Height
        ;============================================================

        ;------------------------------------------------------------
        ; X >= 0
        ;------------------------------------------------------------

        ldy     #3
        lda     (PROJECT_VERTEX_DEST_PTR),y
        bmi     @OutOfBounds

        ;------------------------------------------------------------
        ; X < Screen_Width
        ;------------------------------------------------------------

        lda     PROJECT_VERTEX_DEST_PTR
        sta     FIX16_A_PTR

        lda     PROJECT_VERTEX_DEST_PTR+1
        sta     FIX16_A_PTR+1

        lda     #<Screen_Width
        sta     FIX16_B_PTR

        lda     #>Screen_Width
        sta     FIX16_B_PTR+1

        jsr     FIX16_CMP
        bcs     @OutOfBounds

        ;------------------------------------------------------------
        ; Y >= 0
        ;------------------------------------------------------------

        ldy     #7
        lda     (PROJECT_VERTEX_DEST_PTR),y
        bmi     @OutOfBounds

        ;------------------------------------------------------------
        ; Y < Screen_Height
        ;------------------------------------------------------------

        clc
        lda     PROJECT_VERTEX_DEST_PTR
        adc     #4
        sta     FIX16_A_PTR

        lda     PROJECT_VERTEX_DEST_PTR+1
        adc     #0
        sta     FIX16_A_PTR+1

        lda     #<Screen_Height
        sta     FIX16_B_PTR

        lda     #>Screen_Height
        sta     FIX16_B_PTR+1

        jsr     FIX16_CMP
        bcs     @OutOfBounds

        ;------------------------------------------------------------
        ; Vertex is inside the screen.
        ;------------------------------------------------------------

        ldx     PROJECT_VERTEX_INDEX
        lda     #1
        sta     VERTEX_VISIBILITY,x

        jmp     @NextVertex

;============================================================================
; VERTEX OUTSIDE SCREEN OR INVALID Z
;============================================================================

@OutOfBounds:

        ldx     PROJECT_VERTEX_INDEX
        lda     #0
        sta     VERTEX_VISIBILITY,x

;============================================================================
; ADVANCE TO NEXT VERTEX
;============================================================================

@NextVertex:

        ; Source pointer += 12 bytes.

        clc
        lda     PROJECT_VERTEX_PTR
        adc     #12
        sta     PROJECT_VERTEX_PTR

        lda     PROJECT_VERTEX_PTR+1
        adc     #0
        sta     PROJECT_VERTEX_PTR+1

        ; Destination pointer += 8 bytes.

        clc
        lda     PROJECT_VERTEX_DEST_PTR
        adc     #8
        sta     PROJECT_VERTEX_DEST_PTR

        lda     PROJECT_VERTEX_DEST_PTR+1
        adc     #0
        sta     PROJECT_VERTEX_DEST_PTR+1

        inc     PROJECT_VERTEX_INDEX

        jmp     @VertexLoop

;============================================================================
; PROJECTION COMPLETE
;============================================================================

@ProjectionDone:

        sec
        rts

PROJECT_VERTEX_INDEX:
        .ds     1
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
