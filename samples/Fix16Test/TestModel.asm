
;============================================================================
; TEST MODEL
;============================================================================

Test_MODEL:

            ;------------------------------------
            ; Get model pointer
            ;------------------------------------
            lda     MODEL_PTR
            sta     MD_EXP_PTR
            lda     MODEL_PTR + 1
            sta     MD_EXP_PTR + 1

            ;------------------------------------
            ; Get number of vertices
            ;------------------------------------
            ldy     #$00
            lda     (MD_EXP_PTR), y
            sta     Test_Model_PG@NUMVERTICES

            jsr     Display_Model

            ;------------------------------------
            ; Initialize vertex counter
            ;------------------------------------
            lda     #$00
            sta     Test_MODEL_C_VERTEX

            ;------------------------------------
            ; First vertex starts after vertex count
            ;------------------------------------
            clc
            lda     MD_EXP_PTR
            adc     #1
            sta     MD_EXP_PTR
            bcc     Test_MODEL_VertexLoop
            inc     MD_EXP_PTR + 1

            ;------------------------------------
            ; Display each vertex
            ;------------------------------------
Test_MODEL_VertexLoop:

            ;------------------------------------
            ; X
            ;------------------------------------
            lda     MD_EXP_PTR
            sta     Display_Vert_PG@VERT_X
            lda     MD_EXP_PTR + 1
            sta     Display_Vert_PG@VERT_X + 1

            ;------------------------------------
            ; Y = X + 4
            ;------------------------------------
            clc
            lda     MD_EXP_PTR
            adc     #4
            sta     MD_EXP_PTR
            bcc     Test_MODEL_SetY
            inc     MD_EXP_PTR + 1

Test_MODEL_SetY:
            lda     MD_EXP_PTR
            sta     Display_Vert_PG@VERT_Y
            lda     MD_EXP_PTR + 1
            sta     Display_Vert_PG@VERT_Y + 1

            ;------------------------------------
            ; Z = Y + 4
            ;------------------------------------
            clc
            lda     MD_EXP_PTR
            adc     #4
            sta     MD_EXP_PTR
            bcc     Test_MODEL_SetZ
            inc     MD_EXP_PTR + 1

Test_MODEL_SetZ:
            lda     MD_EXP_PTR
            sta     Display_Vert_PG@VERT_Z
            lda     MD_EXP_PTR + 1
            sta     Display_Vert_PG@VERT_Z + 1

            ;------------------------------------
            ; Advance to next vertex X
            ;------------------------------------
            clc
            lda     MD_EXP_PTR
            adc     #4
            sta     MD_EXP_PTR
            bcc     Test_MODEL_DisplayVertex
            inc     MD_EXP_PTR + 1

Test_MODEL_DisplayVertex:
            jsr     Display_Vert

            ;------------------------------------
            ; Check whether all vertices displayed
            ;------------------------------------
            inc     Test_MODEL_C_VERTEX
            lda     Test_MODEL_C_VERTEX
            cmp     Test_Model_PG@NUMVERTICES
            bne     Test_MODEL_VertexLoop


            ;====================================
            ; FACE DATA
            ;====================================

Test_MODEL_Done:

            ;------------------------------------
            ; MD_EXP_PTR now points to face count
            ;------------------------------------
            ldy     #$00
            lda     (MD_EXP_PTR), y
            sta     Display_Faces_PG@NUMFACES

            jsr     Display_Faces

            ;------------------------------------
            ; Initialize face counters
            ;------------------------------------
            lda     #$00
            sta     Test_MODEL_C_FACE_VERTEX

            ;------------------------------------
            ; No faces? Skip face loop
            ;------------------------------------
            lda     Display_Faces_PG@NUMFACES
            beq     Test_MODEL_FacesDone


            ;====================================
            ; FACE LOOP
            ;====================================

Test_MODEL_FaceLoop:

            ;------------------------------------
            ; Advance to face vertex count
            ;------------------------------------
            clc
            lda     MD_EXP_PTR
            adc     #1
            sta     MD_EXP_PTR
            bcc     Test_MODEL_DisplayFaceCount
            inc     MD_EXP_PTR + 1

Test_MODEL_DisplayFaceCount:

            ;------------------------------------
            ; Get number of vertices in this face
            ;------------------------------------
            ldy     #$00
            lda     (MD_EXP_PTR), y
            sta     Display_Face_Vertex_Cnt_PG@NUMVERTS

            jsr     Display_Face_Vertex_Cnt

            ;------------------------------------
            ; Reset vertex counter for this face
            ;------------------------------------
            lda     #$00
            sta     Test_MODEL_C_FACE


            ;====================================
            ; FACE VERTEX LOOP
            ;====================================

Test_MODEL_FaceVertexLoop:

            ;------------------------------------
            ; Advance to next face vertex index
            ;------------------------------------
            clc
            lda     MD_EXP_PTR
            adc     #1
            sta     MD_EXP_PTR
            bcc     Test_MODEL_DisplayFaceVertex
            inc     MD_EXP_PTR + 1

Test_MODEL_DisplayFaceVertex:

            ;------------------------------------
            ; Get face vertex index
            ;------------------------------------
            ldy     #$00
            lda     (MD_EXP_PTR), y
            sta     Display_Face_Vertex_PG@VERT

            jsr     Display_Face_Vertex

            ;------------------------------------
            ; Check whether all vertices in face
            ; have been displayed
            ;------------------------------------
            inc     Test_MODEL_C_FACE

            lda     Test_MODEL_C_FACE
            cmp     Display_Face_Vertex_Cnt_PG@NUMVERTS
            bne     Test_MODEL_FaceVertexLoop


            ;====================================
            ; NEXT FACE
            ;====================================

            inc     Test_MODEL_C_FACE_VERTEX

            lda     Test_MODEL_C_FACE_VERTEX
            cmp     Display_Faces_PG@NUMFACES
            bne     Test_MODEL_FaceLoop


Test_MODEL_FacesDone:
            jsr     GetKey
            rts


;============================================================================
; MODEL TEST COUNTERS
;============================================================================

Test_MODEL_C_VERTEX:
            .byte   0

Test_MODEL_C_FACE:
            .byte   0

Test_MODEL_C_FACE_VERTEX:
            .byte   0


;============================================================================
; MODEL DISPLAY PAGE
;============================================================================

Test_Model_PG:
            .byte   BRD_C, COLOR_GREEN
            .byte   SCR_C, COLOR_BLUE
            .byte   CLS
            .byte   STRING, KEY_YELLOW, KEY_REVERSE_ON, "MODEL ", KEY_REVERSE_OFF, 0
            .byte   NEXTROW

            .byte   STRING, KEY_YELLOW, "VERTICES: ", KEY_WHITE, 0
            .byte   INT8_I
@NUMVERTICES
            .byte   0

            .byte   ENDPAGE


;============================================================================
; VERTEX DISPLAY PAGE
;============================================================================

Display_Vert_PG:
            .byte   NEXTROW

            .byte   STRING, KEY_YELLOW, "X: ", KEY_WHITE, 0
            .byte   FIX16
@VERT_X
            .word   0

            .byte   TAB, 12
            .byte   STRING, KEY_YELLOW, "Y: ", KEY_WHITE, 0
            .byte   FIX16
@VERT_Y
            .word   0

            .byte   TAB, 24
            .byte   STRING, KEY_YELLOW, "Z: ", KEY_WHITE, 0
            .byte   FIX16
@VERT_Z
            .word   0

            .byte   ENDPAGE


;============================================================================
; FACES TOP LEVEL DISPLAY PAGE
;============================================================================

Display_Faces_PG:
            .byte   NEXTROW
            .byte   NEXTROW
            .byte   STRING, KEY_YELLOW, "FACES: ", KEY_WHITE, 0
            .byte   INT8_I
@NUMFACES
            .byte   0
            .byte   ENDPAGE


;============================================================================
; FACE VERTEX COUNT DISPLAY PAGE
;============================================================================

Display_Face_Vertex_Cnt_PG:
            .byte   NEXTROW
            .byte   STRING, KEY_GREEN, "(", KEY_YELLOW, "VERTICES ", KEY_WHITE, 0
            .byte   INT8_I
@NUMVERTS
            .byte   0
            .byte   STRING, KEY_GREEN, ") ", 0
            .byte   ENDPAGE


;============================================================================
; FACE VERTEX DISPLAY PAGE
;============================================================================

Display_Face_Vertex_PG:
            .byte   STRING, KEY_WHITE, 0
            .byte   SPC
            .byte   INT8_I
@VERT
            .byte   0
            .byte   SPC
            .byte   ENDPAGE


;============================================================================
; DISPLAY MODEL
;============================================================================

Display_Model:
            lda     #<Test_Model_PG
            sta     TXPTR
            lda     #>Test_Model_PG
            sta     TXPTR + 1

            jsr     DisplayPage
            rts


;============================================================================
; DISPLAY VERTEX
;============================================================================

Display_Vert:
            lda     #<Display_Vert_PG
            sta     TXPTR
            lda     #>Display_Vert_PG
            sta     TXPTR + 1

            jsr     DisplayPage
            rts


;============================================================================
; DISPLAY FACES
;============================================================================

Display_Faces:
            lda     #<Display_Faces_PG
            sta     TXPTR
            lda     #>Display_Faces_PG
            sta     TXPTR + 1

            jsr     DisplayPage
            rts


;============================================================================
; DISPLAY FACE VERTEX COUNT
;============================================================================

Display_Face_Vertex_Cnt:
            lda     #<Display_Face_Vertex_Cnt_PG
            sta     TXPTR
            lda     #>Display_Face_Vertex_Cnt_PG
            sta     TXPTR + 1

            jsr     DisplayPage
            rts


;============================================================================
; DISPLAY FACE VERTEX
;============================================================================

Display_Face_Vertex:
            lda     #<Display_Face_Vertex_PG
            sta     TXPTR
            lda     #>Display_Face_Vertex_PG
            sta     TXPTR + 1

            jsr     DisplayPage
            rts

