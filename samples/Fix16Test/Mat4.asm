;********************************************
;* MAT4_MUL
;*
;* Calculates C = A * B
;*
;* Matrix layout: 4x4 row-major
;* Each element: signed 16.16, 4 bytes
;* Each matrix: 64 bytes
;*
;* Inputs:
;*   MAT4_A_PTR -> Matrix A
;*   MAT4_B_PTR -> Matrix B
;*   MAT4_C_PTR -> Matrix C
;*
;* Uses FIX16_MUL and ADD_FIX16.
;* Matrix C must not overlap A or B.
;********************************************
MAT4_MUL:
            ; Initialize row pointer
            lda     MAT4_A_PTR
            sta     MAT_AROW
            lda     MAT4_A_PTR+1
            sta     MAT_AROW+1

            ; Initialize B column pointer
            lda     MAT4_B_PTR
            sta     MAT_BCOL
            lda     MAT4_B_PTR+1
            sta     MAT_BCOL+1

            ; Initialize output pointer
            lda     MAT4_C_PTR
            sta     MAT_CPTR
            lda     MAT4_C_PTR+1
            sta     MAT_CPTR+1

            lda     #0
            sta     MAT_ROW

@RowLoop:            
            lda     #0
            sta     MAT_COL
@ColLoop:

            ; A pointer starts at current row
            lda     MAT_AROW
            sta     MAT_APTR
            lda     MAT_AROW+1
            sta     MAT_APTR+1

            ; B pointer starts at current column
            lda     MAT_BCOL
            sta     MAT_BPTR
            lda     MAT_BCOL+1
            sta     MAT_BPTR+1

            ; Clear 32-bit accumulator
            lda     #0
            sta     MAT_ACCUM
            sta     MAT_ACCUM+1
            sta     MAT_ACCUM+2
            sta     MAT_ACCUM+3

            lda     #0
            sta     MAT_K

@InnerLoop:

            ; Set FIX16 operand A pointer
            lda     MAT_APTR
            sta     FIX16_A_PTR
            lda     MAT_APTR+1
            sta     FIX16_A_PTR+1

            ; Set FIX16 operand B pointer
            lda     MAT_BPTR
            sta     FIX16_B_PTR
            lda     MAT_BPTR+1
            sta     FIX16_B_PTR+1

            ; Store product in MAT_PRODUCT
            lda     #<MAT_PRODUCT
            sta     FIX16_RESULT_PTR
            lda     #>MAT_PRODUCT
            sta     FIX16_RESULT_PTR+1

            ; Product = A[row][k] * B[k][col]
            ; we are using hi and lo byte of MAT_PRODUCT
            jsr     FIX16_MUL

            ; Accumulate product
            lda     #<MAT_ACCUM
            sta     FIX16_A_PTR
            sta     FIX16_RESULT_PTR
            lda     #>MAT_ACCUM
            sta     FIX16_A_PTR + 1
            sta     FIX16_RESULT_PTR + 1
            lda     #<MAT_PRODUCT
            sta     FIX16_B_PTR
            lda     #>MAT_PRODUCT
            sta     FIX16_B_PTR + 1
            jsr     FIX16_ADD
            
            ; A advances by 4 bytes
            clc
            lda     MAT_APTR
            adc     #4
            sta     MAT_APTR
            bcc     @APtrReady
            inc     MAT_APTR+1
@APtrReady:
            ; B advances by 16 bytes
            clc
            lda     MAT_BPTR
            adc     #16
            sta     MAT_BPTR
            bcc     @BPtrReady
            inc     MAT_BPTR+1
@BPtrReady:
            inc     MAT_K
            lda     MAT_K
            cmp     #4
            beq     @InnerDone
            jmp     @InnerLoop
@InnerDone:
            ; Store C[row][col]
            ldy     #0
            lda     MAT_ACCUM
            sta     (MAT_CPTR),y
            iny
            lda     MAT_ACCUM+1
            sta     (MAT_CPTR),y
            iny
            lda     MAT_ACCUM+2
            sta     (MAT_CPTR),y
            iny
            lda     MAT_ACCUM+3
            sta     (MAT_CPTR),y

            ; C advances by 4 bytes
            clc
            lda     MAT_CPTR
            adc     #4
            sta     MAT_CPTR
            bcc     @CPtrReady
            inc     MAT_CPTR+1
@CPtrReady:
            ; B column advances by 4 bytes
            clc
            lda     MAT_BCOL
            adc     #4
            sta     MAT_BCOL
            bcc     @BColReady
            inc     MAT_BCOL+1

@BColReady:
            inc     MAT_COL
            lda     MAT_COL
            cmp     #4
            beq     @ColDone
            jmp     @ColLoop
@ColDone:
            ; A advances to next row
            clc
            lda     MAT_AROW
            adc     #16
            sta     MAT_AROW
            bcc     @ARowReady
            inc     MAT_AROW+1

@ARowReady:
            ; Reset B column to beginning of B
            lda     MAT4_B_PTR
            sta     MAT_BCOL
            lda     MAT4_B_PTR+1
            sta     MAT_BCOL+1

            inc     MAT_ROW
            lda     MAT_ROW
            cmp     #4
            beq     @Exit
            jmp     @RowLoop
@Exit:
            rts


;****************************************************************************
; VEC3_MAT4_MUL
; Transform 3D Q16.16 vector by 4x4 Q16.16 matrix (W = 1.0)
; with perspective divide when W' != 0 and W' != 1.0 ($00010000).
;
; Inputs (Zero Page pointers):
;   MAT4_A_PTR   -> 64-byte row-major 4x4 Q16.16 matrix
;   VEC3_IN_PTR  -> 12-byte (X, Y, Z) Q16.16 input vector
;   VEC3_OUT_PTR -> 12-byte (X, Y, Z) Q16.16 output vector
;
; Assumes existing routines:
;   FIX16_MUL : reads FIX16_A_PTR, FIX16_B_PTR -> writes FIX16_RESULT_PTR
;   FIX16_ADD : reads FIX16_A_PTR, FIX16_B_PTR -> writes FIX16_RESULT_PTR
;   FIX16_DIV : reads FIX16_A_PTR, FIX16_B_PTR -> writes FIX16_RESULT_PTR
;****************************************************************************

VEC3_MAT4_MUL:
            ; Copy MAT4_A_PTR into working row pointer VEC3_ROW_PTR
            lda     MAT4_A_PTR
            sta     VEC3_ROW_PTR
            lda     MAT4_A_PTR + 1
            sta     VEC3_ROW_PTR + 1

            ; Compute 4 dot products: row 0 -> X', row 1 -> Y', row 2 -> Z', row 3 -> W'
            ldx     #0
@RowLoop:
            pha
            lda     #COLOR_WHITE
            sta     BORDER
            pla

            stx     VEC3_ROW_IDX

            ; acc = M[row, 0] * X
            lda     VEC3_ROW_PTR
            sta     FIX16_A_PTR
            lda     VEC3_ROW_PTR + 1
            sta     FIX16_A_PTR + 1

            lda     VEC3_IN_PTR
            sta     FIX16_B_PTR
            lda     VEC3_IN_PTR + 1
            sta     FIX16_B_PTR + 1

            lda     #<VEC3_ACC
            sta     FIX16_RESULT_PTR
            lda     #>VEC3_ACC
            sta     FIX16_RESULT_PTR + 1
            jsr     FIX16_MUL

            ; term = M[row, 1] * Y ; acc += term
            jsr     @AdvanceRowBy4
            lda     VEC3_ROW_PTR
            sta     FIX16_A_PTR
            lda     VEC3_ROW_PTR + 1
            sta     FIX16_A_PTR + 1

            clc
            lda     VEC3_IN_PTR
            adc     #4
            sta     FIX16_B_PTR
            lda     VEC3_IN_PTR + 1
            adc     #0
            sta     FIX16_B_PTR + 1

            lda     #<VEC3_TERM
            sta     FIX16_RESULT_PTR
            lda     #>VEC3_TERM
            sta     FIX16_RESULT_PTR + 1
            jsr     FIX16_MUL

            jsr     @AddTermToAcc

            ; term = M[row, 2] * Z ; acc += term
            jsr     @AdvanceRowBy4
            lda     VEC3_ROW_PTR
            sta     FIX16_A_PTR
            lda     VEC3_ROW_PTR + 1
            sta     FIX16_A_PTR + 1

            clc
            lda     VEC3_IN_PTR
            adc     #8
            sta     FIX16_B_PTR
            lda     VEC3_IN_PTR + 1
            adc     #0
            sta     FIX16_B_PTR + 1

            lda     #<VEC3_TERM
            sta     FIX16_RESULT_PTR
            lda     #>VEC3_TERM
            sta     FIX16_RESULT_PTR + 1
            jsr     FIX16_MUL

            jsr     @AddTermToAcc

            ; W = 1.0 -> acc += M[row, 3]
            jsr     @AdvanceRowBy4
            lda     #<VEC3_ACC
            sta     FIX16_A_PTR
            lda     #>VEC3_ACC
            sta     FIX16_A_PTR + 1

            lda     VEC3_ROW_PTR
            sta     FIX16_B_PTR
            lda     VEC3_ROW_PTR + 1
            sta     FIX16_B_PTR + 1

            lda     #<VEC3_ACC
            sta     FIX16_RESULT_PTR
            lda     #>VEC3_ACC
            sta     FIX16_RESULT_PTR + 1
            jsr     FIX16_ADD

            ; Advance row pointer to start of next row (+4 bytes)
            jsr     @AdvanceRowBy4

            ; Store dot product into VEC3_OUT_BUF (rows 0..2) or VEC3_W (row 3)
            ldx     VEC3_ROW_IDX
            cpx     #3
            beq     @StoreW

            jsr     @StoreAccToOutElem
            inx
            jmp     @RowLoop

@StoreW:
            ldy     #0
            pha
            lda     #COLOR_BLUE
            sta     BORDER
            pla

@CopyW:
            lda     VEC3_ACC, y
            sta     VEC3_W, y
            iny
            cpy     #4
            bne     @CopyW

            ;----------------------------------------------------------------
            ; Check W' for perspective divide:
            ; Skip divide if W' == 0 ($00000000) or W' == 1.0 ($00010000)
            ;----------------------------------------------------------------
            lda     VEC3_W
            ora     VEC3_W + 1
            ora     VEC3_W + 2
            ora     VEC3_W + 3
            beq     @CopyFinalOut

            lda     VEC3_W
            bne     @DoPerspDiv
            lda     VEC3_W + 1
            bne     @DoPerspDiv
            lda     VEC3_W + 2
            cmp     #$01
            bne     @DoPerspDiv
            lda     VEC3_W + 3
            bne     @DoPerspDiv
            beq     @CopyFinalOut

@DoPerspDiv:
            lda     #<VEC3_W
            sta     FIX16_B_PTR
            lda     #>VEC3_W
            sta     FIX16_B_PTR + 1

            lda     #<VEC3_DIV_QUOT
            sta     FIX16_RESULT_PTR
            lda     #>VEC3_DIV_QUOT
            sta     FIX16_RESULT_PTR + 1

            ; Divide X', Y', Z' by W'
            ldx     #0
@DivLoop:
            stx     VEC3_ROW_IDX
            jsr     @LoadOutElemToDivNum

            lda     #<VEC3_DIV_NUM
            sta     FIX16_A_PTR
            lda     #>VEC3_DIV_NUM
            sta     FIX16_A_PTR + 1

            jsr     FIX16_DIV

            ldx     VEC3_ROW_IDX
            jsr     @StoreQuotToOutElem

            inx
            cpx     #3
            bne     @DivLoop

@CopyFinalOut:
            ; Copy 12-byte (X, Y, Z) result to (VEC3_OUT_PTR)
            ldy     #0
@CopyOutLoop:
            lda     VEC3_OUT_BUF, y
            sta     (VEC3_OUT_PTR), y
            iny
            cpy     #12
            bne     @CopyOutLoop
            rts

;----------------------------------------------------------------------------
; Helpers
;----------------------------------------------------------------------------
@AdvanceRowBy4:
            clc
            lda     VEC3_ROW_PTR
            adc     #4
            sta     VEC3_ROW_PTR
            bcc     @AdvanceRowBy4_Exit
            inc     VEC3_ROW_PTR + 1
@AdvanceRowBy4_Exit
            rts

@AddTermToAcc:
            lda     #<VEC3_ACC
            sta     FIX16_A_PTR
            lda     #>VEC3_ACC
            sta     FIX16_A_PTR + 1

            lda     #<VEC3_TERM
            sta     FIX16_B_PTR
            lda     #>VEC3_TERM
            sta     FIX16_B_PTR + 1

            lda     #<VEC3_ACC
            sta     FIX16_RESULT_PTR
            lda     #>VEC3_ACC
            sta     FIX16_RESULT_PTR + 1
            jsr     FIX16_ADD
            rts

@StoreAccToOutElem:
            ; Offset in VEC3_OUT_BUF is X * 4 (X in 0..2)
            txa
            asl
            asl
            tay
            ldx     #0
@VEC3_OUT_BUF_LOOP:
            lda     VEC3_ACC, x
            sta     VEC3_OUT_BUF, y
            iny
            inx
            cpx     #4
            bne     @VEC3_OUT_BUF_LOOP
            rts

@LoadOutElemToDivNum:
            txa
            asl
            asl
            tay
            ldx     #0
@VEC3_DIV_NUM_LOOP:
            lda     VEC3_OUT_BUF, y
            sta     VEC3_DIV_NUM, x
            iny
            inx
            cpx     #4
            bne     @VEC3_DIV_NUM_LOOP
            rts

@StoreQuotToOutElem:
            txa
            asl
            asl
            tay
            ldx     #0
@VEC3_OUT_BUF_LOOP2:
            lda     VEC3_DIV_QUOT, x
            sta     VEC3_OUT_BUF, y
            iny
            inx
            cpx     #4
            bne     @VEC3_OUT_BUF_LOOP2
            rts

;----------------------------------------------------------------------------
; Working Storage (ensure VEC3_ROW_PTR is in Zero Page if used with (zp),y)
;----------------------------------------------------------------------------
VEC3_ROW_IDX:
            .byte   0
VEC3_ACC:
            .word   $0000, $0000
VEC3_TERM:
            .word   $0000, $0000
VEC3_W:
            .word   $0000, $0000
VEC3_DIV_NUM:
            .word   $0000, $0000
VEC3_DIV_QUOT:
            .word   $0000, $0000
VEC3_OUT_BUF:
            .word   $0000, $0000
            .word   $0000, $0000
            .word   $0000, $0000
            