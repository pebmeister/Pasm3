            PG_ZERO_START       = 5
            ; Page zero memory layout

            STR_PTR             = PG_ZERO_START     ; Print.asm
            FIXPTR              = STR_PTR + 2       ; Fix16.asm
            TEMP16              = FIXPTR + 2        ; Fix16.asm
            TMP                 = TEMP16 + 2        ; Fix16.asm
            FIX16_A_PTR         = TMP + 2           ; Fix16.asm
            FIX16_B_PTR         = FIX16_A_PTR + 2   ; Fix16.asm
            FIX16_RESULT_PTR    = FIX16_B_PTR + 2   ; Fix16.asm


            FIX_EXPECTED_RESULT_PTR = FIX16_RESULT_PTR + 2      ; Fix16AddTest.asm Fix16SubTest.asm Fix16MulTest.asm Fix16DivTest.asm
            TXPTR               = FIX_EXPECTED_RESULT_PTR + 2   ; General use
            FIX16_WORK_A        = TXPTR + 2         ; Fix16.asm
            FIX16_WORK_B        = FIX16_WORK_A + 4  ; Fix16.asm
            FIX16_WORK_RESULT   = FIX16_WORK_B + 4
            FIX16_SIGN          = FIX16_WORK_RESULT + 4
            LOC                 = FIX16_SIGN + 1

            MAT4_A_PTR          = LOC + 2
            MAT4_B_PTR          = MAT4_A_PTR + 2
            MAT4_C_PTR          = MAT4_B_PTR + 2

            MAT_AROW            = MAT4_C_PTR + 2
            MAT_BCOL            = MAT_AROW + 2

            MAT_APTR            = MAT_BCOL + 2            
            MAT_BPTR            = MAT_APTR + 2
            MAT_CPTR            = MAT_BPTR + 2
            MAT4_EXP_PTR        = MAT_CPTR + 2

            ; these can be moved out of page zero if needed
            MAT_ROW             = MAT_CPTR + MAT4_EXP_PTR
            MAT_COL             = MAT_ROW + 1
            MAT_K               = MAT_COL + 1
            MAT_ACCUM           = MAT_K + 1 
            MAT_PRODUCT         = MAT_ACCUM + 4

            VEC3_ROW_PTR        = MAT_PRODUCT + 4
            VEC3_IN_PTR         = VEC3_ROW_PTR + 2
            VEC3_OUT_PTR        = VEC3_IN_PTR + 2
            VEC3_EXP_PTR        = VEC3_OUT_PTR + 2  
            VEC3_SRC_PTR        = VEC3_EXP_PTR + 2
            VEC3_DST_PTR        = VEC3_SRC_PTR + 2
            

            ; This will overwrite FIX16_WORK_A FIX16_WORK_A, B and RESULT 
            ; essentially just renamed for division
            ; Fix16.asm
            DIV_REM             = FIX16_WORK_A 
            DIV_QUOT            = DIV_REM + 5
            END_PG_ZERO         = VEC3_DST_PTR + 2
            
            GETIN   = $f13e
            CHRIN   = $f157
            CHROUT  = $ffd2
            PLOT    = $e50a

            BORDER  = $d020
            SCREENC = $d021
            
; ============================================
; C64 VIC-II COLOR EQUATES
; ============================================
            COLOR_BLACK = 0
            COLOR_WHITE = 1
            COLOR_RED = 2
            COLOR_CYAN = 3
            COLOR_PURPLE = 4
            COLOR_GREEN = 5
            COLOR_BLUE = 6
            COLOR_YELLOW = 7
            COLOR_ORANGE = 8
            COLOR_BROWN = 9
            COLOR_LIGHT_RED = 10
            COLOR_DARK_GREY = 11        ; Also known as Grey 1
            COLOR_MEDIUM_GREY = 12      ; Also known as Grey 2
            COLOR_LIGHT_GREEN = 13
            COLOR_LIGHT_BLUE = 14
            COLOR_LIGHT_GREY = 15       ; Also known as Grey 3

            .basic_hdr

            lda     #$36
            sta     1
Loop:
            jsr     Test_FIX16_ADD
            jsr     GetKey
            jsr     Test_FIX16_SUB
            jsr     GetKey
            jsr     Test_FIX16_MUL
            jsr     GetKey
            jsr     Test_FIX16_DIV
            jsr     GetKey
            jsr     Test_MAT4_MUL
            jsr     Test_VEC3_MAT4_MUL
            jsr     Test_ROTATION_X
            jsr     Test_ROTATION_Y
            jsr     Test_ROTATION_Z
            jmp     Loop

GetKey:
            jsr     GETIN
            beq     GetKey
            rts

FIX16_A:      .word   0, 0
FIX16_B:      .word   0, 0
FIX16_C:      .word   0, 0