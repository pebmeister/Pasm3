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
            lda     #0
            sta     @VEC3_ROW_IDX

@RowLoop:
            ; acc = M[row, 0] * X (input offset = 0)
            lda     #0
            sta     @VEC3_IN_OFFSET
            lda     #<@VEC3_ACC
            sta     @VEC3_TERM_DST_LO
            lda     #>@VEC3_ACC
            sta     @VEC3_TERM_DST_HI
            jsr     @MulRowElemByInElem

            ; term = M[row, 1] * Y (input offset = 4) ; acc += term
            jsr     @AdvanceRowBy4
            lda     #4
            sta     @VEC3_IN_OFFSET
            lda     #<@VEC3_TERM
            sta     @VEC3_TERM_DST_LO
            lda     #>@VEC3_TERM
            sta     @VEC3_TERM_DST_HI
            jsr     @MulRowElemByInElem
            jsr     @AddTermToAcc

            ; term = M[row, 2] * Z (input offset = 8) ; acc += term
            jsr     @AdvanceRowBy4
            lda     #8
            sta     @VEC3_IN_OFFSET
            lda     #<@VEC3_TERM
            sta     @VEC3_TERM_DST_LO
            lda     #>@VEC3_TERM
            sta     @VEC3_TERM_DST_HI
            jsr     @MulRowElemByInElem
            jsr     @AddTermToAcc

            ; W = 1.0 -> acc += M[row, 3]
            jsr     @AdvanceRowBy4
            jsr     @AddRowElemToAcc

            ; Advance row pointer to start of next row (+4 bytes)
            jsr     @AdvanceRowBy4

            ; Store dot product into @VEC3_OUT_BUF (rows 0..2) or @VEC3_W (row 3)
            lda     @VEC3_ROW_IDX
            cmp     #3
            beq     @StoreW

            jsr     @StoreAccToOutElem
            inc     @VEC3_ROW_IDX
            lda     @VEC3_ROW_IDX
            cmp     #4
            bne     @RowLoop
            beq     @CheckPersp

@StoreW:
            lda     #<@VEC3_ACC
            sta     VEC3_SRC_PTR
            lda     #>@VEC3_ACC
            sta     VEC3_SRC_PTR + 1

            lda     #<@VEC3_W
            sta     VEC3_DST_PTR
            lda     #>@VEC3_W
            sta     VEC3_DST_PTR + 1

            lda     #4
            sta     @VEC3_COPY_LEN
            jsr     @CopyBytes

@CheckPersp:
            ;----------------------------------------------------------------
            ; Check W' for perspective divide:
            ; Skip divide if W' == 0 ($00000000) or W' == 1.0 ($00010000)
            ;----------------------------------------------------------------
            lda     @VEC3_W
            ora     @VEC3_W + 1
            ora     @VEC3_W + 2
            ora     @VEC3_W + 3
            beq     @CopyFinalOut

            lda     @VEC3_W
            bne     @DoPerspDiv
            lda     @VEC3_W + 1
            bne     @DoPerspDiv
            lda     @VEC3_W + 2
            cmp     #$01
            bne     @DoPerspDiv
            lda     @VEC3_W + 3
            bne     @DoPerspDiv
            beq     @CopyFinalOut

@DoPerspDiv:
            lda     #<@VEC3_W
            sta     FIX16_B_PTR
            lda     #>@VEC3_W
            sta     FIX16_B_PTR + 1

            lda     #<@VEC3_DIV_QUOT
            sta     FIX16_RESULT_PTR
            lda     #>@VEC3_DIV_QUOT
            sta     FIX16_RESULT_PTR + 1

            ; Divide X', Y', Z' by W'
            lda     #0
            sta     @VEC3_ELEM_IDX
@DivLoop:
            jsr     @LoadOutElemToDivNum

            lda     #<@VEC3_DIV_NUM
            sta     FIX16_A_PTR
            lda     #>@VEC3_DIV_NUM
            sta     FIX16_A_PTR + 1

            jsr     FIX16_DIV
            jsr     @StoreQuotToOutElem

            inc     @VEC3_ELEM_IDX
            lda     @VEC3_ELEM_IDX
            cmp     #3
            bne     @DivLoop

@CopyFinalOut:
            lda     #<@VEC3_OUT_BUF
            sta     VEC3_SRC_PTR
            lda     #>@VEC3_OUT_BUF
            sta     VEC3_SRC_PTR + 1

            lda     VEC3_OUT_PTR
            sta     VEC3_DST_PTR
            lda     VEC3_OUT_PTR + 1
            sta     VEC3_DST_PTR + 1

            lda     #12
            sta     @VEC3_COPY_LEN
            jsr     @CopyBytes
            rts

;----------------------------------------------------------------------------
; Memory-Parameterized Helpers
;----------------------------------------------------------------------------

; Multiplies M[row, col] at (VEC3_ROW_PTR) by input element at
; (VEC3_IN_PTR + @VEC3_IN_OFFSET), storing result at (@VEC3_TERM_DST_LO/HI).
@MulRowElemByInElem:
            lda     VEC3_ROW_PTR
            sta     FIX16_A_PTR
            lda     VEC3_ROW_PTR + 1
            sta     FIX16_A_PTR + 1

            clc
            lda     VEC3_IN_PTR
            adc     @VEC3_IN_OFFSET
            sta     FIX16_B_PTR
            lda     VEC3_IN_PTR + 1
            adc     #0
            sta     FIX16_B_PTR + 1

            lda     @VEC3_TERM_DST_LO
            sta     FIX16_RESULT_PTR
            lda     @VEC3_TERM_DST_HI
            sta     FIX16_RESULT_PTR + 1

            jsr     FIX16_MUL
            rts

; Adds (VEC3_ROW_PTR) directly into @VEC3_ACC
@AddRowElemToAcc:
            lda     #<@VEC3_ACC
            sta     FIX16_A_PTR
            lda     #>@VEC3_ACC
            sta     FIX16_A_PTR + 1

            lda     VEC3_ROW_PTR
            sta     FIX16_B_PTR
            lda     VEC3_ROW_PTR + 1
            sta     FIX16_B_PTR + 1

            lda     #<@VEC3_ACC
            sta     FIX16_RESULT_PTR
            lda     #>@VEC3_ACC
            sta     FIX16_RESULT_PTR + 1

            jsr     FIX16_ADD
            rts

; Adds @VEC3_TERM into @VEC3_ACC
@AddTermToAcc:
            lda     #<@VEC3_ACC
            sta     FIX16_A_PTR
            lda     #>@VEC3_ACC
            sta     FIX16_A_PTR + 1

            lda     #<@VEC3_TERM
            sta     FIX16_B_PTR
            lda     #>@VEC3_TERM
            sta     FIX16_B_PTR + 1

            lda     #<@VEC3_ACC
            sta     FIX16_RESULT_PTR
            lda     #>@VEC3_ACC
            sta     FIX16_RESULT_PTR + 1

            jsr     FIX16_ADD
            rts

; Advances VEC3_ROW_PTR by 4 bytes
@AdvanceRowBy4:
            clc
            lda     VEC3_ROW_PTR
            adc     #4
            sta     VEC3_ROW_PTR
            bcc     @AdvanceRowBy4_Exit
            inc     VEC3_ROW_PTR + 1
@AdvanceRowBy4_Exit:
            rts

; Copies @VEC3_ACC (4 bytes) to @VEC3_OUT_BUF[@VEC3_ROW_IDX * 4]
@StoreAccToOutElem:
            lda     #<@VEC3_ACC
            sta     VEC3_SRC_PTR
            lda     #>@VEC3_ACC
            sta     VEC3_SRC_PTR + 1

            lda     @VEC3_ROW_IDX
            asl
            asl
            clc
            adc     #<@VEC3_OUT_BUF
            sta     VEC3_DST_PTR
            lda     #0
            adc     #>@VEC3_OUT_BUF
            sta     VEC3_DST_PTR + 1

            lda     #4
            sta     @VEC3_COPY_LEN
            jsr     @CopyBytes
            rts

; Copies @VEC3_OUT_BUF[@VEC3_ELEM_IDX * 4] (4 bytes) to @VEC3_DIV_NUM
@LoadOutElemToDivNum:
            lda     @VEC3_ELEM_IDX
            asl
            asl
            clc
            adc     #<@VEC3_OUT_BUF
            sta     VEC3_SRC_PTR
            lda     #0
            adc     #>@VEC3_OUT_BUF
            sta     VEC3_SRC_PTR + 1

            lda     #<@VEC3_DIV_NUM
            sta     VEC3_DST_PTR
            lda     #>@VEC3_DIV_NUM
            sta     VEC3_DST_PTR + 1

            lda     #4
            sta     @VEC3_COPY_LEN
            jsr     @CopyBytes
            rts

; Copies @VEC3_DIV_QUOT (4 bytes) to @VEC3_OUT_BUF[@VEC3_ELEM_IDX * 4]
@StoreQuotToOutElem:
            lda     #<@VEC3_DIV_QUOT
            sta     VEC3_SRC_PTR
            lda     #>@VEC3_DIV_QUOT
            sta     VEC3_SRC_PTR + 1

            lda     @VEC3_ELEM_IDX
            asl
            asl
            clc
            adc     #<@VEC3_OUT_BUF
            sta     VEC3_DST_PTR
            lda     #0
            adc     #>@VEC3_OUT_BUF
            sta     VEC3_DST_PTR + 1

            lda     #4
            sta     @VEC3_COPY_LEN
            jsr     @CopyBytes
            rts

; Copies @VEC3_COPY_LEN bytes from (VEC3_SRC_PTR) to (VEC3_DST_PTR)
@CopyBytes:
            ldy     #0
@CopyBytes_Loop:
            cpy     @VEC3_COPY_LEN
            beq     @CopyBytes_Exit
            lda     (VEC3_SRC_PTR), y
            sta     (VEC3_DST_PTR), y
            iny
            jmp     @CopyBytes_Loop
@CopyBytes_Exit:
            rts

;----------------------------------------------------------------------------
; Working Storage (ensure VEC3_ROW_PTR, VEC3_SRC_PTR, VEC3_DST_PTR are in ZP)
;----------------------------------------------------------------------------
@VEC3_ROW_IDX:
            .byte   0
@VEC3_ELEM_IDX:
            .byte   0
@VEC3_IN_OFFSET:
            .byte   0
@VEC3_COPY_LEN:
            .byte   0
@VEC3_TERM_DST_LO:
            .byte   0
@VEC3_TERM_DST_HI:
            .byte   0
@VEC3_ACC:
            .word   $0000, $0000
@VEC3_TERM:
            .word   $0000, $0000
@VEC3_W:
            .word   $0000, $0000
@VEC3_DIV_NUM:
            .word   $0000, $0000
@VEC3_DIV_QUOT:
            .word   $0000, $0000
@VEC3_OUT_BUF:
            .word   $0000, $0000
            .word   $0000, $0000
            .word   $0000, $0000
            
