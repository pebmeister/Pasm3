
MAX_MODEL_VERTICES = 20


; One byte per vertex:
;   0 = clipped
;   1 = visible

VERTEX_VISIBILITY       .ds     MAX_MODEL_VERTICES
PROJECTION_VECTORS      .ds     12 * MAX_MODEL_VERTICES
HALF_WIDTH              .word   0, 0
HALF_HEIGHT             .word   0, 0
VISIBLE_PTR             .word   0
PROJECT_RESULT_PTR      .word   0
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
        lda     SCWIDTH,y
        sta     HALF_WIDTH,y

        lda     SCHEIGHT,y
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
        lda     #0
@InitVisibility:
        sta     VERTEX_VISIBILITY,y
        iny
        cpy     PROJECT_VERTEX_COUNT
        bne     @InitVisibility
        rts

;============================================================================
; TRANSFORM_AND_PROJECT
;============================================================================
TRANSFORM_AND_PROJECT
        jsr     INIT_PROJECTION

        lda     #<VERTEX_VISIBILITY
        sta     VISIBLE_PTR
        lda     #>VERTEX_VISIBILITY
        sta     VISIBLE_PTR + 1

        ; Get the MODEL_MTRIX
        lda     #<MODEL_MATRIX
        sta     MAT4_A_PTR
        lda     #>MODEL_MATRIX
        sta     MAT4_A_PTR + 1

        ; Init VERT_INDEX
        lda     #$00
        sta     @VERT_INDEX

        ; @CUR_VERTEX_PTR = MODEL_PTR
        lda     MODEL_PTR
        sta     @CUR_VERTEX_PTR
        lda     MODEL_PTR + 1
        sta     @CUR_VERTEX_PTR + 1

        ; advance past num vertices 
        clc
        lda     @CUR_VERTEX_PTR
        adc     #1
        sta     @CUR_VERTEX_PTR
        lda     @CUR_VERTEX_PTR + 1
        adc     #0
        sta     @CUR_VERTEX_PTR + 1

        ; Set the projection result
        lda     #<PROJECTION_VECTORS
        sta     PROJECT_RESULT_PTR
        lda     #>PROJECTION_VECTORS
        sta     PROJECT_RESULT_PTR + 1

@TransformLoop
        lda     @CUR_VERTEX_PTR
        sta     VEC3_IN_PTR
        lda     @CUR_VERTEX_PTR + 1
        sta     VEC3_IN_PTR + 1

        lda     #<TRANSFORMED_VEC
        sta     VEC3_OUT_PTR
        lda     #>TRANSFORMED_VEC
        sta     VEC3_OUT_PTR + 1

        jsr     VEC3_MAT4_MUL


        jsr     PROJECT_VERTICES

        clc
        lda     PROJECT_RESULT_PTR
        adc     #12
        sta     PROJECT_RESULT_PTR
        lda     PROJECT_RESULT_PTR + 1
        adc     #$00
        sta     PROJECT_RESULT_PTR + 1

        clc
        lda     @CUR_VERTEX_PTR
        adc     #12
        sta     @CUR_VERTEX_PTR
        lda     @CUR_VERTEX_PTR + 1
        adc     #$00
        sta     @CUR_VERTEX_PTR + 1


        clc
        lda     VISIBLE_PTR
        adc     #$01
        sta     VISIBLE_PTR
        lda     VISIBLE_PTR + 1
        adc     #0
        sta     VISIBLE_PTR + 1

        inc     @VERT_INDEX  
        lda     @VERT_INDEX
        cmp     PROJECT_VERTEX_COUNT
        bne     @TransformLoop

        rts

@VERT_INDEX
        .byte   $00
@CUR_VERTEX_PTR
        .word   $00
TRANSFORMED_VEC
        .ds     12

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
;   +0  Screen X       (4 bytes)
;   +4  Screen Y       (4 bytes)
;   +8  Transformed Z  (4 bytes)
;   Total: 12 bytes
;
;============================================================================
PROJECT_VERTICES:
                ; clear out the result x and y
                lda     PROJECT_RESULT_PTR
                sta     TXPTR
                lda     PROJECT_RESULT_PTR + 1
                sta     TXPTR + 1
                lda     #0
                ldy     #0
@CLR_LOOP        
                sta     (TXPTR),y
                iny
                cpy     #8
                bne     @CLR_LOOP

                ; copy the z
                lda     #<TRANSFORMED_VEC
                sta     FIX16_A_PTR     
                sta     @TRANS   
                lda     #>TRANSFORMED_VEC
                sta     FIX16_A_PTR + 1
                sta     @TRANS + 1

                clc
                lda     FIX16_A_PTR
                adc     #8
                sta     FIX16_A_PTR
                sta     @VERT_Z
                lda     FIX16_A_PTR + 1
                adc     #0
                sta     FIX16_A_PTR + 1
                sta     @VERT_Z + 1

                clc
                lda     TXPTR
                adc     #8
                sta     FIX16_B_PTR
                lda     TXPTR + 1
                adc     #0
                sta     FIX16_B_PTR + 1

                ldy     #0
@COPYZ
                lda     (FIX16_A_PTR),y
                sta     (FIX16_B_PTR),y
                iny
                cpy     #4
                bne     @COPYZ

                ; check z < near plane
                lda     #<NEAR
                sta     FIX16_B_PTR
                lda     #>NEAR
                sta     FIX16_B_PTR + 1
                
                jsr     FIX16_CMP
                bcc     @CLIP

                ; check far plane < z
                lda     FIX16_A_PTR
                sta     FIX16_B_PTR
                lda     FIX16_A_PTR + 1
                sta     FIX16_B_PTR + 1

                lda     #<FAR
                sta     FIX16_A_PTR
                lda     #>FAR
                sta     FIX16_A_PTR + 1

                jsr     FIX16_CMP
                bcc     @CLIP

                ; check for zero z
                ldy     #0
@ZERO_CHECK
                lda     (FIX16_B_PTR),y
                bne     @OKAY
                iny
                cpy     #4
                bne     @ZERO_CHECK
@CLIP
                rts
@OKAY
                ; PROJ_X = (FOV * vertex.x) / vertex.z;

                ; part 1 ->  PROJ_X = FOV * vertex.x
                lda     #<FV
                sta     FIX16_A_PTR
                lda     #>FV
                sta     FIX16_A_PTR + 1

                lda     @TRANS
                sta     FIX16_B_PTR        
                lda     @TRANS + 1
                sta     FIX16_B_PTR + 1

                lda     #<@PROJ_X
                sta     FIX16_RESULT_PTR        
                lda     #>@PROJ_X
                sta     FIX16_RESULT_PTR  + 1

                jsr     FIX16_MUL

                ;  part2 -> PROJ_X = PROJ_X / vertex.z
                lda     FIX16_RESULT_PTR
                sta     FIX16_A_PTR
                lda     FIX16_RESULT_PTR + 1
                sta     FIX16_A_PTR + 1

                lda     @VERT_Z
                sta     FIX16_B_PTR
                lda     @VERT_Z + 1
                sta     FIX16_B_PTR + 1

                jsr     FIX16_DIV

                ; result.x = halfWidth + PROJ_X
                lda     FIX16_RESULT_PTR
                sta     FIX16_B_PTR
                lda     FIX16_RESULT_PTR + 1
                sta     FIX16_B_PTR + 1

                lda     #<HALF_WIDTH
                sta     FIX16_A_PTR
                lda     #>HALF_WIDTH
                sta     FIX16_A_PTR + 1

                lda     PROJECT_RESULT_PTR
                sta     FIX16_RESULT_PTR                
                lda     PROJECT_RESULT_PTR + 1
                sta     FIX16_RESULT_PTR + 1
                jsr     FIX16_ADD

                ;PROJ_Y =  (FOV * vertex.y) / vertex.z;

                ; part 1 ->  PROJ_Y = FOV * vertex.y
                lda     #<FV
                sta     FIX16_A_PTR
                lda     #>FV
                sta     FIX16_A_PTR + 1

                ; advance to y
                clc
                lda     @TRANS   
                adc     #4
                sta     @TRANS
                lda     @TRANS + 1
                adc     #0
                sta     @TRANS + 1

                lda     @TRANS
                sta     FIX16_B_PTR        
                lda     @TRANS + 1
                sta     FIX16_B_PTR + 1

                lda     #<@PROJ_Y
                sta     FIX16_RESULT_PTR        
                lda     #>@PROJ_Y
                sta     FIX16_RESULT_PTR  + 1

                jsr     FIX16_MUL

                ;  part2 -> PROJ_Y = PROJ_Y / vertex.z
                lda     FIX16_RESULT_PTR
                sta     FIX16_A_PTR
                lda     FIX16_RESULT_PTR + 1
                sta     FIX16_A_PTR + 1

                lda     @VERT_Z
                sta     FIX16_B_PTR
                lda     @VERT_Z + 1
                sta     FIX16_B_PTR + 1

                jsr     FIX16_DIV

                ; result.y = halfHeight - projectedY;
                lda     FIX16_RESULT_PTR
                sta     FIX16_B_PTR
                lda     FIX16_RESULT_PTR + 1
                sta     FIX16_B_PTR + 1

                lda     #<HALF_HEIGHT
                sta     FIX16_A_PTR
                lda     #>HALF_HEIGHT
                sta     FIX16_A_PTR + 1

                lda     PROJECT_RESULT_PTR
                sta     FIX16_RESULT_PTR                
                lda     PROJECT_RESULT_PTR + 1
                sta     FIX16_RESULT_PTR + 1

                clc
                lda     FIX16_RESULT_PTR
                adc     #4
                sta     FIX16_RESULT_PTR
                lda     FIX16_RESULT_PTR + 1
                adc     #0
                sta     FIX16_RESULT_PTR + 1

                jsr     FIX16_SUB


                ;====================================
                ; SCREEN VISIBILITY
                ;====================================

                ;------------------------------------
                ; Check X >= 0
                ;------------------------------------
                lda     PROJECT_RESULT_PTR
                sta     FIX16_A_PTR
                lda     PROJECT_RESULT_PTR + 1
                sta     FIX16_A_PTR + 1

                ldy     #3
                lda     (FIX16_A_PTR),y
                bmi     @PROJECT_DONE

                ;------------------------------------
                ; Check X < SCWIDTH
                ;------------------------------------
                lda     #<SCWIDTH
                sta     FIX16_B_PTR
                lda     #>SCWIDTH
                sta     FIX16_B_PTR + 1

                jsr     FIX16_CMP
                bcs     @PROJECT_DONE

                ;------------------------------------
                ; Check Y >= 0
                ;------------------------------------
                clc
                lda     FIX16_A_PTR
                adc     #4
                sta     FIX16_A_PTR
                lda     FIX16_A_PTR + 1
                adc     #0
                sta     FIX16_A_PTR + 1

                ldy     #3
                lda     (FIX16_A_PTR),y
                bmi     @PROJECT_DONE

                ;------------------------------------
                ; Check Y < SCHEIGHT
                ;------------------------------------
                lda     #<SCHEIGHT
                sta     FIX16_B_PTR
                lda     #>SCHEIGHT
                sta     FIX16_B_PTR + 1

                jsr     FIX16_CMP
                bcs     @PROJECT_DONE

                ;------------------------------------
                ; Vertex is visible
                ;------------------------------------
                lda     VISIBLE_PTR
                sta     FIXPTR
                lda     VISIBLE_PTR + 1
                sta     FIXPTR + 1
                lda     #1
                ldy     #0
                sta     (FIXPTR), y

@PROJECT_DONE:                
                rts
@PROJECT_VISIBLE        .byte   0
@PROJ_X                 .ds     4
@PROJ_Y                 .ds     4
@VERT_Z                 .ds     2
@TRANS                  .ds     2
