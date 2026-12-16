            PG_ZERO_START       = 5

            FIX16_A_PTR         = PG_ZERO_START
            FIX16_B_PTR         = FIX16_A_PTR + 2       ; Fix16.asm
            FIX16_RESULT_PTR    = FIX16_B_PTR + 2       ; Fix16.asm
            FIX16_WORK_A        = FIX16_RESULT_PTR + 2  ; Fix16.asm  
            FIX16_WORK_B        = FIX16_WORK_A + 4      ; Fix16.asm
            FIX16_SIGN          = FIX16_WORK_B + 4      ; Fix16.asm
            FIX16_WORK_RESULT   = FIX16_SIGN + 1        ; Fix16.asm

            ;  Div will reuse work registers for the remainder of the division operation
            DIV_REM             = FIX16_WORK_A          ; Fix16.asm
            DIV_QUOT            = DIV_REM + 5           ; Fix16.asm
            ; This must be less than FIX16_WORK_RESULT + 4

            MAT4_A_PTR          = FIX16_WORK_RESULT + 4 ; Mat4.asm
            MAT4_B_PTR          = MAT4_A_PTR + 2        ; Mat4.asm
            MAT4_C_PTR          = MAT4_B_PTR + 2        ; Mat4.asm
            MAT_APTR            = MAT4_C_PTR + 2        ; Mat4.asm
            MAT_BPTR            = MAT_APTR + 2          ; Mat4.asm
            MAT_CPTR            = MAT_BPTR + 2          ; Mat4.asm
            MAT_AROW            = MAT_CPTR + 2          ; Mat4.asm
            MAT_BCOL            = MAT_AROW + 2          ; Mat4.asm  
            MAT_ROW             = MAT_BCOL + 2          ; Mat4.asm   
            MAT_COL             = MAT_ROW + 2           ; Mat4.asm
            MAT_ACCUM           = MAT_COL + 2           ; Mat4.asm
            MAT_K               = MAT_ACCUM + 4         ; Mat4.asm
            MAT_PRODUCT         = MAT_K + 1             ; Mat4.asm
            VEC3_ROW_PTR        = MAT_PRODUCT + 4       ; Mat4.asm
            VEC3_SRC_PTR        = VEC3_ROW_PTR + 2      ; Mat4.asm
            VEC3_DST_PTR        = VEC3_SRC_PTR + 2      ; Mat4.asm
            VEC3_OUT_PTR        = VEC3_DST_PTR + 2      ; Mat4.asm
            VEC3_IN_PTR         = VEC3_OUT_PTR + 2      ; Mat4.asm
            STR_PTR             = VEC3_IN_PTR + 2       ; Print.asm

            MODEL_PTR           = STR_PTR + 2           ; Model.asm  

            TXPTR               = MODEL_PTR + 2         ; General use 
            TEMP16              = TXPTR + 2             ; General use
            TMP                 = TEMP16 + 2            ; General use
            FIXPTR              = TMP + 2               ; General use
            LOC                 = FIXPTR + 2            ; General use


            .ifdef __TEST__
                FIX_EXPECTED_RESULT_PTR  = LOC + 2
                MAT4_EXP_PTR             = FIX_EXPECTED_RESULT_PTR + 2  
                VEC3_EXP_PTR             = MAT4_EXP_PTR + 2        
                MD_EXP_PTR               = VEC3_EXP_PTR + 2        
            .endif

; ============================================
; C64 VIC-II COLOR EQUATES
; ============================================
            COLOR_BLACK         = 0
            COLOR_WHITE         = 1
            COLOR_RED           = 2
            COLOR_CYAN          = 3
            COLOR_PURPLE        = 4
            COLOR_GREEN         = 5
            COLOR_BLUE          = 6
            COLOR_YELLOW        = 7
            COLOR_ORANGE        = 8
            COLOR_BROWN         = 9
            COLOR_LIGHT_RED     = 10
            COLOR_DARK_GREY     = 11       ; Also known as Grey 1
            COLOR_MEDIUM_GREY   = 12       ; Also known as Grey 2
            COLOR_LIGHT_GREEN   = 13
            COLOR_LIGHT_BLUE    = 14
            COLOR_LIGHT_GREY    = 15       ; Also known as Grey 3

            GETIN               = $f13e
            CHRIN               = $f157
            CHROUT              = $ffd2
            PLOT                = $e50a

            BORDER              = $d020
            SCREENC             = $d021
            