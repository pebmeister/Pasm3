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

FIXPTR:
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

        XCOORD  .ds 2
        LOC     .ds 2
        DX      .ds 2
        DY      .ds 2
        XS      .ds 2
        YS      .ds 2
        K1      .ds 2
        K2      .ds 2
        _D      .ds 2
        _Y      .ds 1
        TMP     .ds 2
        YCOL    .ds 2
        COLORPTR .ds 2
        X0      .ds 2
        X1      .ds 2
        Y0      .ds 1
        Y1      .ds 1
        XDIST   .ds 2
        YDIST   .ds 2
        StartX  .ds 2
        COLOR   .ds 1
        _X      = XCOORD
        COUNTER = LOC
        CURLOC  = DX
        XD      = YCOL


DRAW_FACE_PTR          .ds  2
DRAW_PROJ_PTR          .ds  2


        * = SV_PC

            GETIN               = $f13e
            CHRIN               = $f157
            CHROUT              = $ffd2
            PLOT                = $e50a

            BORDER              = $d020
            SCREENC             = $d021
            