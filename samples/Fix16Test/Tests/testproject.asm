;============================================================================
; PROJECT_VERTICES DISPLAY TEST
;
; Uses the currently selected model through MODEL_PTR.
; Displays:
;   Vertex | Visible | Screen X | Screen Y | Z
;
; No expected values or pass/fail comparisons.
;============================================================================
Test_PROJECT_VERTICES:

            ;------------------------------------
            ; Get number of vertices
            ;------------------------------------
            lda     PROJECT_VERTEX_COUNT
            sta     PROJECT_VERTICES_PG@NUMVERTICES
            jsr     Display_Projected_Vertices

            ;------------------------------------
            ; Point to projected vertex data
            ;------------------------------------
            lda     #<PROJECTION_VECTORS
            sta     MODEL_VERTEX_PTR
            lda     #>PROJECTION_VECTORS
            sta     MODEL_VERTEX_PTR + 1

            lda     #$00
            sta     @PROJECT_VERTEX_INDEX

            lda     #<VERTEX_VISIBILITY
            sta     VISIBLE_PTR
            lda     #>VERTEX_VISIBILITY
            sta     VISIBLE_PTR + 1

@PG_DISPLAY_LOOP

            ;------------------------------------
            ; Display vertex index
            ;------------------------------------
            lda     @PROJECT_VERTEX_INDEX
            sta     PROJECT_ONE_VERT_PG@VERT_INDEX

            ;------------------------------------
            ; Get visibility flag
            ;------------------------------------
            lda     VISIBLE_PTR
            sta     FIXPTR
            lda     VISIBLE_PTR + 1
            sta     FIXPTR + 1
            ldy     #0
            lda     (FIXPTR),y
            sta     PROJECT_ONE_VERT_PG@VISIBLE

            ;------------------------------------
            ; Screen X
            ;------------------------------------
            lda     MODEL_VERTEX_PTR
            sta     PROJECT_ONE_VERT_PG@VERT_X
            lda     MODEL_VERTEX_PTR + 1
            sta     PROJECT_ONE_VERT_PG@VERT_X + 1

            ;------------------------------------
            ; Screen Y (X + 4)
            ;------------------------------------
            clc
            lda     MODEL_VERTEX_PTR
            adc     #4
            sta     MODEL_VERTEX_PTR
            lda     MODEL_VERTEX_PTR + 1
            adc     #0
            sta     MODEL_VERTEX_PTR + 1

            lda     MODEL_VERTEX_PTR
            sta     PROJECT_ONE_VERT_PG@VERT_Y
            lda     MODEL_VERTEX_PTR + 1
            sta     PROJECT_ONE_VERT_PG@VERT_Y + 1

            ;------------------------------------
            ; Z (Y + 4)
            ;------------------------------------
            clc
            lda     MODEL_VERTEX_PTR
            adc     #4
            sta     MODEL_VERTEX_PTR
            lda     MODEL_VERTEX_PTR + 1
            adc     #0
            sta     MODEL_VERTEX_PTR + 1

            lda     MODEL_VERTEX_PTR
            sta     PROJECT_ONE_VERT_PG@VERT_Z
            lda     MODEL_VERTEX_PTR + 1
            sta     PROJECT_ONE_VERT_PG@VERT_Z + 1

            jsr     Display_1_Vertex

            ;------------------------------------
            ; Advance to next vertex (Z + 4)
            ;------------------------------------
            clc
            lda     MODEL_VERTEX_PTR
            adc     #4
            sta     MODEL_VERTEX_PTR
            lda     MODEL_VERTEX_PTR + 1
            adc     #0
            sta     MODEL_VERTEX_PTR + 1

            ;------------------------------------
            ; Advance to next Visible
            ;------------------------------------
            clc
            lda     VISIBLE_PTR
            adc     #$01
            sta     VISIBLE_PTR
            lda     VISIBLE_PTR + 1
            adc     #$00
            sta     VISIBLE_PTR + 1

            ;------------------------------------
            ; Next vertex?
            ;------------------------------------
            inc     @PROJECT_VERTEX_INDEX
            lda     @PROJECT_VERTEX_INDEX
            cmp     PROJECT_VERTEX_COUNT
            bne     @PG_DISPLAY_LOOP

@Done
            jsr     GetKey
            rts

@PROJECT_VERTEX_INDEX
            .byte   0


;============================================================================
; DISPLAY PAGES
;============================================================================

PROJECT_VERTICES_PG:

            .byte   BRD_C, COLOR_GREEN
            .byte   SCR_C, COLOR_BLUE
            .byte   CLS
            .byte   STRING, KEY_YELLOW, KEY_REVERSE_ON, "PROJECTION ", KEY_REVERSE_OFF, 0
            .byte   NEXTROW

            .byte   STRING, KEY_YELLOW, "VERTICES: ", KEY_WHITE, 0
            .byte   INT8_I
@NUMVERTICES            
            .byte  0
            .byte   NEXTROW
            .byte   STRING, KEY_YELLOW, "HALF WIDTH: ", KEY_WHITE, 0
            .byte   FIX16
            .word   HALF_WIDTH
            .byte   SPC, SPC
            .byte   STRING, KEY_YELLOW, "HALF HEIGHT: ", KEY_WHITE, 0
            .byte   FIX16
            .word   HALF_HEIGHT

            .byte   NEXTROW
            .byte   ENDPAGE
; ===================================================================

PROJECT_ONE_VERT_PG:
            .byte   NEXTROW
            .byte   INT8_I
@VERT_INDEX
            .byte 0
            .byte   STRING, KEY_YELLOW, ") ", KEY_WHITE, 0            
            .byte   INT8_I
@VISIBLE
            .byte   0

            .byte   TAB, 7
            .byte   FIX16
@VERT_X
            .word   0
            
            .byte   TAB, 20
            .byte   FIX16
@VERT_Y
            .word   0
            .byte   TAB, 32
            .byte   FIX16
@VERT_Z
            .word   0
            .byte   ENDPAGE

;============================================================================
; DISPLAY PROJECTED VERTICES
;============================================================================

Display_Projected_Vertices
            lda     #<PROJECT_VERTICES_PG
            sta     TXPTR
            lda     #>PROJECT_VERTICES_PG
            sta     TXPTR + 1

            jsr     DisplayPage
            rts

Display_1_Vertex
            lda     #<PROJECT_ONE_VERT_PG
            sta     TXPTR
            lda     #>PROJECT_ONE_VERT_PG
            sta     TXPTR + 1

            jsr     DisplayPage
            rts

Test_PROJECT_C_VERTEX
            .byte   0
