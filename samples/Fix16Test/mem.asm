        SV_PC   = *
;============================================================================
; ZERO PAGE
;============================================================================

        * = $0005

;----------------------------------------------------------------------------
; FIX16.asm
;----------------------------------------------------------------------------

FIX16_A_PTR:
        .ds     2

FIX16_B_PTR:
        .ds     2

FIX16_RESULT_PTR:
        .ds     2

;----------------------------------------------------------------------------
; FIX16 working storage
;----------------------------------------------------------------------------

DIV_REM:
FIX16_WORK_A:
        .ds     4

FIX16_WORK_B:
        .ds     1

DIV_QUOT:
        .ds     3

FIX16_SIGN:
        .ds     1

FIX16_WORK_RESULT:
        .ds     4

;----------------------------------------------------------------------------
; Mat4.asm
;----------------------------------------------------------------------------

MAT4_A_PTR:
        .ds     2

MAT4_B_PTR:
        .ds     2

MAT4_C_PTR:
        .ds     2

MAT_APTR:
        .ds     2

MAT_BPTR:
        .ds     2

MAT_CPTR:
        .ds     2

MAT_AROW:
        .ds     2

MAT_BCOL:
        .ds     2

MAT_ROW:
        .ds     2

MAT_COL:
        .ds     2

MAT_ACCUM:
        .ds     4

MAT_K:
        .ds     1

MAT_PRODUCT:
        .ds     4

VEC3_ROW_PTR:
        .ds     2

VEC3_SRC_PTR:
        .ds     2

VEC3_DST_PTR:
        .ds     2

VEC3_OUT_PTR:
        .ds     2

VEC3_IN_PTR:
        .ds     2

;----------------------------------------------------------------------------
; Print.asm
;----------------------------------------------------------------------------

STR_PTR:
        .ds     2

;----------------------------------------------------------------------------
; Model.asm
;----------------------------------------------------------------------------

MODEL_PTR:
        .ds     2

;----------------------------------------------------------------------------
; General use
;----------------------------------------------------------------------------

TXPTR:
        .ds     2

TEMP16:
        .ds     2

TMP:
        .ds     2

FIXPTR:
        .ds     2

LOC:
        .ds     2

;----------------------------------------------------------------------------
; Projection
;----------------------------------------------------------------------------

PROJECT_VERTEX_PTR:
        .ds     2
PROJECT_VERTEX_DEST_PTR
        .ds     2
PROJECT_VERTEX_COUNT:
        .ds     1

;----------------------------------------------------------------------------
; Test variables
;----------------------------------------------------------------------------

        .ifdef __TEST__

FIX_EXPECTED_RESULT_PTR:
        .ds     2

MAT4_EXP_PTR:
        .ds     2

VEC3_EXP_PTR:
        .ds     2

MD_EXP_PTR:
        .ds     2

MODEL_VERTEX_PTR 
        .ds     2
        

        .endif

        * = SV_PC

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
            