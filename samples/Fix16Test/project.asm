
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

HALF_WIDTH              .word 0, 0
HALF_HEIGHT             .word 0, 0
PROJECT_VERTEX_Z        .word 0, 0

;============================================================================
; INIT_PROJECTION
;
; HALF_WIDTH  = Screen_Width / 2
; HALF_HEIGHT = Screen_Height / 2
;============================================================================

INIT_PROJECTION:
        ldy     #0
        lda     (MODEL_PTR),y
        sta     PROJECT_VERTEX_COUNT
        
        ;------------------------------------
        ; Copy screen dimensions
        ;------------------------------------

        ldy     #0
@CPY_ScreenWidthHeight:
        lda     Screen_Width,y
        sta     HALF_WIDTH,y

        lda     Screen_Height,y
        sta     HALF_HEIGHT,y

        iny
        cpy     #4
        bne     @CPY_ScreenWidthHeight

        ;------------------------------------
        ; HALF_WIDTH = HALF_WIDTH / 2
        ;------------------------------------

        lda     #<HALF_WIDTH
        sta     FIX16_A_PTR
        lda     #>HALF_WIDTH
        sta     FIX16_A_PTR + 1

        jsr     FIX16_DIV2

        ;------------------------------------s
        ; HALF_HEIGHT = HALF_HEIGHT / 2
        ;------------------------------------

        lda     #<HALF_HEIGHT
        sta     FIX16_A_PTR
        lda     #>HALF_HEIGHT
        sta     FIX16_A_PTR + 1

        jsr     FIX16_DIV2

        ldy     #0
        lda     #1
@InitVisibility:
        sta     VERTEX_VISIBILITY,y
        iny
        cpy     PROJECT_VERTEX_COUNT
        bne     @InitVisibility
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
;============================================================================
PROJECT_VERTICES:
        jsr     INIT_PROJECTION

        ; MODEL_PTR points to the model structure.
        ; First byte is vertex count.
        ; Vertex data starts at MODEL_PTR + 1.

        clc
        lda     MODEL_PTR
        adc     #1
        sta     MODEL_VERTEX_PTR

        lda     MODEL_PTR + 1
        adc     #0
        sta     MODEL_VERTEX_PTR + 1

        ldy     #8
        lda     (MODEL_VERTEX_PTR),y
        sta     PROJECT_VERTEX_Z
        iny
        lda     (MODEL_VERTEX_PTR),y
        sta     PROJECT_VERTEX_Z+1
        iny
        lda     (MODEL_VERTEX_PTR),y
        sta     PROJECT_VERTEX_Z+2
        iny
        lda     (MODEL_VERTEX_PTR),y
        sta     PROJECT_VERTEX_Z+3

        rts

