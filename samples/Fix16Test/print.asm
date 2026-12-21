; ====================================================
; SAFE_STROUT (KERNAL-Backed Drop-in Replacement)
; ROM $AB1E so all existing jsr STROUT calls 
; safely print null-terminated strings via KERNAL $FFEE.
; ====================================================
SAFE_STROUT:
            sta     STR_PTR
            sty     STR_PTR+1
            ldy     #0
SAFE_STROUT_PrintLoop:
            lda     (STR_PTR),y
            beq     SAFE_STROUT_Done
            jsr     CHROUT              ; KERNAL CHROUT prints character/control code
            iny
            bne     SAFE_STROUT_PrintLoop
SAFE_STROUT_Done:
            rts

; ====================================================
; FORMAT_FIX16
;
; IN: FIXPTR -> signed 16.16 value
;
; Output layout:
;   0       Sign / leading space
;   1-5     Integer (5 digits)
;   6       Decimal point
;   7-11    Fraction (5 digits)
;   12      Null terminator
; ====================================================

FORMAT_FIX16:

            ; Copy input value.
            ldy     #0
            lda     (FIXPTR),y
            sta     FMT_VAL
            iny
            lda     (FIXPTR),y
            sta     FMT_VAL+1
            iny
            lda     (FIXPTR),y
            sta     FMT_VAL+2
            iny
            lda     (FIXPTR),y
            sta     FMT_VAL+3

            ; Configure string positions.
            lda     #1
            sta     FMT_INTOFF

            lda     #7
            sta     FMT_FRACOFF

            lda     #11
            sta     FMT_DIG5IDX

            lda     #12
            sta     FMT_NULLIDX

            ; Determine sign.
            lda     FMT_VAL+3
            bmi     FORMAT_FIX16_NegativeNumber

            lda     #0
            sta     FMT_SIGNFLG
            jmp     FORMAT_FIX16_FormatCore

FORMAT_FIX16_NegativeNumber:

            lda     #1
            sta     FMT_SIGNFLG

            ; Convert to absolute value.
            lda     FMT_VAL
            eor     #$ff
            sta     FMT_VAL

            lda     FMT_VAL+1
            eor     #$ff
            sta     FMT_VAL+1

            lda     FMT_VAL+2
            eor     #$ff
            sta     FMT_VAL+2

            lda     FMT_VAL+3
            eor     #$ff
            sta     FMT_VAL+3

            inc     FMT_VAL
            bne     FORMAT_FIX16_FormatCore

            inc     FMT_VAL+1
            bne     FORMAT_FIX16_FormatCore

            inc     FMT_VAL+2
            bne     FORMAT_FIX16_FormatCore

            inc     FMT_VAL+3

FORMAT_FIX16_FormatCore:

            ; Write sign or leading space.
            lda     FMT_SIGNFLG
            bne     FORMAT_FIX16_StoreMinus

            lda     #' '
            jmp     FORMAT_FIX16_WriteSign

FORMAT_FIX16_StoreMinus:

            lda     #'-'

FORMAT_FIX16_WriteSign:

            sta     STRING_BUF

            ;------------------------------------------------
            ; Convert integer portion (five digits).
            ;------------------------------------------------

            lda     FMT_VAL+2
            sta     TEMP16

            lda     FMT_VAL+3
            sta     TEMP16+1

            ldx     FMT_INTOFF
            jsr     U16_TO_5_ASCII

            ;------------------------------------------------
            ; Decimal point.
            ;------------------------------------------------

            ldx     FMT_INTOFF
            inx
            inx
            inx
            inx
            inx

            lda     #'.'
            sta     STRING_BUF,x

            ;------------------------------------------------
            ; First four fractional digits.
            ;------------------------------------------------

            lda     FMT_VAL
            sta     SCRATCH_FRAC

            lda     FMT_VAL+1
            sta     SCRATCH_FRAC+1

            lda     #0
            sta     TEMP_PROD32
            sta     TEMP_PROD32+1
            sta     TEMP_PROD32+2

            lda     #0
            ldx     #16

MULT16I_l1_1:

            lsr     SCRATCH_FRAC+1
            ror     SCRATCH_FRAC
            bcc     MULT16I_l2_1

            tay
            clc
            lda     #<10000
            adc     TEMP_PROD32+2
            sta     TEMP_PROD32+2

            tya
            adc     #>10000

MULT16I_l2_1:

            ror
            ror     TEMP_PROD32+2
            ror     TEMP_PROD32+1
            ror     TEMP_PROD32

            dex
            bne     MULT16I_l1_1

            sta     TEMP_PROD32+3

            lda     TEMP_PROD32+2
            sta     TEMP16

            lda     TEMP_PROD32+3
            sta     TEMP16+1

            ldx     FMT_FRACOFF
            jsr     U16_TO_4_ASCII

            ;------------------------------------------------
            ; Fifth fractional digit.
            ;------------------------------------------------

            lda     TEMP_PROD32
            sta     SCRATCH_FRAC

            lda     TEMP_PROD32+1
            sta     SCRATCH_FRAC+1

            lda     #0
            sta     TEMP_PROD32
            sta     TEMP_PROD32+1
            sta     TEMP_PROD32+2

            lda     #0
            ldx     #16

MULT16I_l1_2:

            lsr     SCRATCH_FRAC+1
            ror     SCRATCH_FRAC
            bcc     MULT16I_l2_2

            tay
            clc
            lda     #<10
            adc     TEMP_PROD32+2
            sta     TEMP_PROD32+2

            tya
            adc     #>10

MULT16I_l2_2:

            ror
            ror     TEMP_PROD32+2
            ror     TEMP_PROD32+1
            ror     TEMP_PROD32

            dex
            bne     MULT16I_l1_2

            sta     TEMP_PROD32+3

            lda     TEMP_PROD32+2
            clc
            adc     #$30

            ldx     FMT_DIG5IDX
            sta     STRING_BUF,x

            ; Null terminator.
            lda     #0
            ldx     FMT_NULLIDX
            sta     STRING_BUF,x

            rts
            
; Formatter Workspace Variables
FMT_VAL:
            .word   $0000
            .word   $0000
FMT_INTOFF:
            .byte   $00
FMT_FRACOFF:
            .byte   $00
FMT_DIG5IDX:
            .byte   $00
FMT_NULLIDX:
            .byte   $00
FMT_SIGNFLG:
            .byte   $00
SCRATCH_FRAC:
            .word   $0000
TEMP_PROD32:
            .word   $0000
            .word   $0000
STRING_BUF:
            .word   $0000
            .word   $0000
            .word   $0000
            .word   $0000
            .word   $0000
            .word   $0000
            .word   $0000
            .word   $0000
            .word   $0000
            .word   $0000
            .word   $0000
            .word   $0000
            .word   $0000
            .word   $0000
            .word   $0000
            .word   $0000
            .word   $0000
            .word   $0000
            .word   $0000
            .word   $0000
            .word   $0000
            .word   $0000
            .word   $0000
            .word   $0000
            .word   $0000

; ====================================================
; U16_TO_5_ASCII
;
; Input:
;   TEMP16 = unsigned 16-bit value (0-65535)
;   X      = destination offset in STRING_BUF
;
; Output:
;   Five ASCII digits in STRING_BUF
;
; TEMP16 is restored to the four-digit remainder.
; ====================================================

U16_TO_5_ASCII:
            ldy     #$30

U16_TO_5_ASCII_TenThousands:
            sec
            lda     TEMP16
            sbc     #<10000
            sta     TEMP16
            lda     TEMP16+1
            sbc     #>10000
            sta     TEMP16+1
            bcc     U16_TO_5_ASCII_TenThousandsDone
            iny
            jmp     U16_TO_5_ASCII_TenThousands

U16_TO_5_ASCII_TenThousandsDone:
            ; Restore the last unsuccessful subtraction.
            clc
            lda     TEMP16
            adc     #<10000
            sta     TEMP16
            lda     TEMP16+1
            adc     #>10000
            sta     TEMP16+1

            ; Store ten-thousands digit.
            tya
            sta     STRING_BUF,x
            inx

; ====================================================
; U16_TO_4_ASCII
;
; Input:
;   TEMP16 = unsigned 16-bit value (0-9999)
;   X      = destination offset in STRING_BUF
;
; Output:
;   Four ASCII digits in STRING_BUF
; ====================================================

U16_TO_4_ASCII:
            ldy     #$30

U16_TO_4_ASCII_Thousands:
            sec
            lda     TEMP16
            sbc     #<1000
            sta     TEMP16
            lda     TEMP16+1
            sbc     #>1000
            sta     TEMP16+1
            bcc     U16_TO_4_ASCII_ThousandsDone
            iny
            jmp     U16_TO_4_ASCII_Thousands

U16_TO_4_ASCII_ThousandsDone:
            clc
            lda     TEMP16
            adc     #<1000
            sta     TEMP16
            lda     TEMP16+1
            adc     #>1000
            sta     TEMP16+1
            tya
            sta     STRING_BUF,x
            inx

            ldy     #$30

U16_TO_4_ASCII_Hundreds:
            sec
            lda     TEMP16
            sbc     #<100
            sta     TEMP16
            lda     TEMP16+1
            sbc     #>100
            sta     TEMP16+1
            bcc     U16_TO_4_ASCII_HundredsDone
            iny
            jmp     U16_TO_4_ASCII_Hundreds

U16_TO_4_ASCII_HundredsDone:
            clc
            lda     TEMP16
            adc     #<100
            sta     TEMP16
            lda     TEMP16+1
            adc     #>100
            sta     TEMP16+1
            tya
            sta     STRING_BUF,x
            inx

            ldy     #$30

U16_TO_4_ASCII_Tens:
            sec
            lda     TEMP16
            sbc     #10
            sta     TEMP16
            lda     TEMP16+1
            sbc     #0
            sta     TEMP16+1
            bcc     U16_TO_4_ASCII_TensDone
            iny
            jmp     U16_TO_4_ASCII_Tens

U16_TO_4_ASCII_TensDone:
            clc
            lda     TEMP16
            adc     #10
            sta     TEMP16
            lda     TEMP16+1
            adc     #0
            sta     TEMP16+1
            tya
            sta     STRING_BUF,x
            inx

            lda     TEMP16
            clc
            adc     #$30
            sta     STRING_BUF,x

            rts
            
; ====================================================
; CLEARSCREEN
; ====================================================
CLEARSCREEN:
            lda     #<CLEARSCREEN_CLS
            ldy     #>CLEARSCREEN_CLS
            jsr     SAFE_STROUT
            rts
CLEARSCREEN_CLS:
            .byte   147, 0

PRINT_SP:
            lda     #<PRINT_SP_SPC
            ldy     #>PRINT_SP_SPC
            jsr     SAFE_STROUT
            rts
PRINT_SP_SPC:
            .byte   " ", 0

; ============================================
; PRINT_INT16
; Input: TEMP16 = unsigned 16-bit integer
; Output: Decimal ASCII via SAFE_STROUT
; Preserves TEMP16
; ============================================

PRINT_INT16:
            lda     #0
            sta     PRINT_INT16_INT_LEADING_FLAG

            ldx     #0
            ldy     #0

PRINT_INT16_DigitLoop:
            lda     #$30
            sta     PRINT_INT16_INT_DIGIT_CHAR

PRINT_INT16_Subtract:
            sec
            lda     TEMP16
            sbc     PRINT_INT16_POWER10_L,x
            sta     PRINT_INT16_INT_TEMP
            lda     TEMP16+1
            sbc     PRINT_INT16_POWER10_H,x
            bcc     PRINT_INT16_DigitDone

            sta     TEMP16+1
            lda     PRINT_INT16_INT_TEMP
            sta     TEMP16
            inc     PRINT_INT16_INT_DIGIT_CHAR
            jmp     PRINT_INT16_Subtract

PRINT_INT16_DigitDone:
            lda     PRINT_INT16_INT_DIGIT_CHAR
            cmp     #$30
            bne     PRINT_INT16_OutputDigit

            lda     PRINT_INT16_INT_LEADING_FLAG
            bne     PRINT_INT16_OutputDigit

            cpx     #4
            beq     PRINT_INT16_OutputDigit
            jmp     PRINT_INT16_NextDigit

PRINT_INT16_OutputDigit:
            lda     #1
            sta     PRINT_INT16_INT_LEADING_FLAG

            lda     PRINT_INT16_INT_DIGIT_CHAR
            sta     STRING_BUF,y
            iny

PRINT_INT16_NextDigit:
            inx
            cpx     #5
            bne     PRINT_INT16_DigitLoop

            lda     #0
            sta     STRING_BUF,y

            lda     #<STRING_BUF
            ldy     #>STRING_BUF
            jsr     SAFE_STROUT
            rts

; ============================================
; Variables
; ============================================
PRINT_INT16_INT_LEADING_FLAG:
            .byte   $00
PRINT_INT16_INT_DIGIT_CHAR:
            .byte   $00
PRINT_INT16_INT_TEMP:
            .byte   $00

PRINT_INT16_POWER10_L:
            .byte   <10000, <1000, <100, <10, <1

PRINT_INT16_POWER10_H:
            .byte   >10000, >1000, >100, >10, >1

; ============================================
; PRINT_INT16_HEX
; Input: TEMP16 = unsigned 16-bit integer
; Output: $0000-$FFFF via SAFE_STROUT
; Preserves TEMP16
; ============================================

PRINT_INT16_HEX:
            ldy     #0

            ; Print '$' prefix
            lda     #'$'
            sta     STRING_BUF,y
            iny

            ; High byte first
            lda     TEMP16+1
            lsr
            lsr
            lsr
            lsr
            jsr     PRINT_INT16_HEX_PrintNibble

            lda     TEMP16+1
            and     #$0f
            jsr     PRINT_INT16_HEX_PrintNibble

            ; Low byte
            lda     TEMP16
            lsr
            lsr
            lsr
            lsr
            jsr     PRINT_INT16_HEX_PrintNibble

            lda     TEMP16
            and     #$0f
            jsr     PRINT_INT16_HEX_PrintNibble

            lda     #0
            sta     STRING_BUF,y

            lda     #<STRING_BUF
            ldy     #>STRING_BUF
            jsr     SAFE_STROUT
            rts

PRINT_INT16_HEX_PrintNibble:
            cmp     #10
            bcc     PRINT_INT16_HEX_HexDigit

            clc
            adc     #('A' - 10)
            bne     PRINT_INT16_HEX_StoreDigit

PRINT_INT16_HEX_HexDigit:
            clc
            adc     #'0'

PRINT_INT16_HEX_StoreDigit:
            sta     STRING_BUF,y
            iny
            rts

;********************************************
;* PRINT8_HEX
;*
;* Input: TMP = 8-bit value
;* Output: Prints $XX
;********************************************

PRINT8_HEX:
            ldy     #0

            ; Print '$' prefix
            lda     #'$'
            sta     STRING_BUF,y
            iny

            ; High nibble
            lda     TMP
            lsr
            lsr
            lsr
            lsr
            jsr     PRINT8_HEX_PrintNibble

            ; Low nibble
            lda     TMP
            and     #$0f
            jsr     PRINT8_HEX_PrintNibble

            lda     #0
            sta     STRING_BUF,y

            lda     #<STRING_BUF
            ldy     #>STRING_BUF
            jsr     SAFE_STROUT
            rts

PRINT8_HEX_PrintNibble:
            cmp     #10
            bcc     PRINT8_HEX_HexDigit

            clc
            adc     #('A' - 10)
            bne     PRINT8_HEX_StoreDigit

PRINT8_HEX_HexDigit:
            clc
            adc     #'0'

PRINT8_HEX_StoreDigit:
            sta     STRING_BUF,y
            iny
            rts

; ============================================
; PRINT_FIX16
; IN: FIXPTR - Pointer to 16.16 fixed-point value
; ============================================      
PRINT_FIX16:

            jsr     FORMAT_FIX16
            jsr     TRIM_FIX_STRING
            lda     #<STRING_BUF
            ldy     #>STRING_BUF
            jsr     SAFE_STROUT
            rts

;********************************************
;* TRIM_FIX_STRING                          *
;*                                          *
;* Remove leading space, leading integer    *
;* zeroes and trailing fractional zeroes.   *
;* Preserve negative sign and decimal point.*
;********************************************
TRIM_FIX_STRING:

            ;------------------------------------
            ; Find beginning of integer
            ;------------------------------------
            ldx     #0
            lda     STRING_BUF
            cmp     #' '
            bne     TRIM_FIX_STRING_CheckSign
            inx

TRIM_FIX_STRING_CheckSign:
            ; Skip minus sign when locating digits
            lda     STRING_BUF,x
            cmp     #'-'
            bne     TRIM_FIX_STRING_FindInteger
            inx

TRIM_FIX_STRING_FindInteger:
            ;-----------------------------------
            ; Skip leading integer zeroes
            ; Keep at least one integer digit
            ;------------------------------------
            lda     STRING_BUF,x
            cmp     #'0'
            bne     TRIM_FIX_STRING_IntegerFound

            lda     STRING_BUF+1,x
            cmp     #'.'
            beq     TRIM_FIX_STRING_IntegerFound

            inx
            jmp     TRIM_FIX_STRING_FindInteger

TRIM_FIX_STRING_IntegerFound:
            stx     TMP

            ;------------------------------------
            ; Shift remaining string
            ; Preserve minus sign if negative
            ;------------------------------------
            ldy     #0

            lda     FMT_SIGNFLG
            beq     TRIM_FIX_STRING_PositiveShift

            ; Negative: preserve minus sign
            lda     #'-'
            sta     STRING_BUF
            iny
            ldx     TMP
            jmp     TRIM_FIX_STRING_Shift

TRIM_FIX_STRING_PositiveShift:
            ldx     TMP

TRIM_FIX_STRING_Shift:
            lda     STRING_BUF,x
            sta     STRING_BUF,y
            inx
            iny
            cmp     #0
            bne     TRIM_FIX_STRING_Shift

            ;------------------------------------
            ; Find end of string
            ;------------------------------------
            dey
            tya
            tax

            ;------------------------------------
            ; Trim trailing fractional zeroes
            ;------------------------------------
TRIM_FIX_STRING_TrimFraction:
            dex
            lda     STRING_BUF,x
            cmp     #'0'
            beq     TRIM_FIX_STRING_TrimFraction

            ;------------------------------------
            ; If decimal point is last, append 0
            ;------------------------------------
            cmp     #'.'
            bne     TRIM_FIX_STRING_Terminate

            inx
            lda     #'0'
            sta     STRING_BUF,x
            inx
            lda     #0
            sta     STRING_BUF,x
            rts

TRIM_FIX_STRING_Terminate:
            inx
            lda     #0
            sta     STRING_BUF,x
            rts

