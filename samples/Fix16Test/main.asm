            PG_ZERO_START       = 5

            STR_PTR             = PG_ZERO_START
            FIXPTR              = STR_PTR + 2
            TEMP16              = FIXPTR + 2
            TMP                 = TEMP16 + 2
            FIX16_A_PTR         = TMP + 2
            FIX16_B_PTR         = FIX16_A_PTR + 2
            FIX16_RESULT_PTR    = FIX16_B_PTR + 2
            FIX_EXPECTED_RESULT_PTR = FIX16_RESULT_PTR + 2
            TXPTR               = FIX_EXPECTED_RESULT_PTR + 2
            FIX16_WORK_A        = TXPTR + 2
            FIX16_WORK_B        = FIX16_WORK_A + 4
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
            DIV_REM             = FIX16_WORK_A 
            DIV_QUOT            = DIV_REM + 5

            END_PG_ZERO          = VEC3_DST_PTR + 2
            

            GETIN   = $f13e
            CHRIN   = $f157
            CHROUT  = $ffd2
            PLOT    = $e50a

            BORDER  = $d020
            SCREENC = $d021
            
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