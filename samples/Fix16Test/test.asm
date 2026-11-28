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


; ============================================
; COMMODORE 64 KERNAL PETSCII KEYCODE EQUATES
; Returned by KERNAL GETIN ($FFE4) or standard input
; ============================================

; --- Function Keys ---
            KEY_F1  = $85               ; F1 (Unshifted)
            KEY_F3  = $86               ; F3 (Unshifted)
            KEY_F5  = $87               ; F5 (Unshifted)
            KEY_F7  = $88               ; F7 (Unshifted)
            KEY_F2  = $89               ; F2 (Shifted)
            KEY_F4  = $8a               ; F4 (Shifted)
            KEY_F6  = $8b               ; F6 (Shifted)
            KEY_F8  = $8c               ; F8 (Sifted)

; --- First Row ---
            KEY_LEFT_ARROW = $5f        ; <-

            KEY_ONE = $31               ; '1'
            KEY_EXCLAMATION = $21       ; '!'
            KEY_BLACK = $90             ;
            KEY_ORANGE = $81            ;

            KEY_TWO = $32               ; '2'
            KEY_QUOTE = $22             ; '"'
            KEY_WHITE = $05             ;
            KEY_BROWN = $95             ;

            KEY_THREE = $33             ; '3'
            KEY_HASH = $23              ; '#'
            KEY_RED = $1c               ;
            KEY_LT_RED = $96            ;

            KEY_FOUR = $34              ; '4'
            KEY_DOLLAR = $24            ; '$'
            KEY_CYAN = $9f              ;
            KEY_DRK_GRAY = $97          ;

            KEY_FIVE = $35              ; '5'
            KEY_PERCENT = $25           ; '%'
            KEY_PURPLE = $9c            ;
            KEY_MED_GRAY = $98          ;

            KEY_SIX = $36               ; '6'
            KEY_AMPERSAND = $26         ; '&'
            KEY_GREEN = $1e             ;
            KEY_LT_GREEN = $99          ;

            KEY_SEVEN = $37             ; '7'
            KEY_APOSTROPHE = $27        ; '''
            KEY_BLUE = $1f              ;
            KEY_LT_BLUE = $9a           ;

            KEY_EIGHT = $38             ; '8'
            KEY_LEFTPAREN = $28         ; '('
            KEY_YELLOW = $9e            ;
            KEY_LT_GRAY = $9b           ;

            KEY_NINE = $39              ; '9'
            KEY_RIGHTPAREN = $29        ; ')'
            KEY_REVERSE_ON = $12        ;
;KEY_RIGHTPAREN  = $29       ; ')'

            KEY_ZERO = $30              ; '0'
; KEY_ZERO        = $30     ; '0'
            KEY_REVERSE_OFF = $92       ;
; KEY_ZERO        = $30     ; '0'

            KEY_PLUS = $2b              ; '+'
            KEY_SHIFT_PLUS = $db        ;
; KEY_CTRL_PLUS NOTHING     '
            KEY_CBM_PLUS = $a6          ;

            KEY_MINUS = $2d             ; '-'
            KEY_SHIFT_MINUS = $dd       ;
; KEY_CTRL_MINUS NOTHING    ;
            KEY_CBM_MINUS = $dc         ;

            KEY_POUND = $5c             ;
            KEY_SHIFT_POUND = $a9       ;
            KEY_CTRL_POUND = $1c        ;
            KEY_CBM_POUND = $a8         ;
            KEY_HOME = $13              ; Home
            KEY_CLR = $93               ; Clear Screen (Shift + Home)
; KEY_CTRL_HOME  NOTHING    ;
; KEY_CLR         = $93     ; Clear Screen (Shift + Home)

            KEY_DEL = $14               ; Delete / Backspace
            KEY_INST = $94              ; Insert
; KEY_SHIFT_DEL NOTHING     ; 
; KEY_INST        = $94     ; Insert 

; --- Second Row ---
; KEY_CONTROL   NONE
            KEY_Q   = $51               ; 'Q'
            KEY_SHIFT_Q = $d1           ;
            KEY_CTRL_Q = $11            ; Cursor Down
            KEY_CBM_Q = $ab             ;

            KEY_W   = $57               ; 'W'
            KEY_SHIFT_W = $d7           ;
            KEY_CTRL_W = $17            ;
            KEY_CBM_W = $b3             ;

            KEY_E   = $45               ; 'E'
            KEY_SHIFT_E = $c5           ;
            KEY_CTRL_E = $05            ;
            KEY_CBM_E = $b1             ;

            KEY_R   = $52               ; 'R'
            KEY_SHIFT_R = $d2           ;
            KEY_CTRL_R = $12            ;
            KEY_CBM_R = $b2             ;

            KEY_T   = $54               ; 'T'
            KEY_SHIFT_T = $d4           ;
            KEY_CTRL_T = $14            ;
            KEY_CBM_T = $a3             ;

            KEY_Y   = $59               ; 'Y'
            KEY_SHIFT_Y = $d9           ;
            KEY_CTRL_Y = $19            ;
            KEY_CBM_Y = $b7             ;

            KEY_U   = $55               ; 'U'
            KEY_SHIFT_U = $d5           ;
            KEY_CTRL_U = $15            ;
            KEY_CBM_U = $b8             ;

            KEY_I   = $49               ; 'I'
            KEY_SHIFT_I = $c9           ;
            KEY_CTRL_I = $09            ; TAB
            KEY_CBM_I = $a2             ;

            KEY_O   = $4f               ; 'O'
            KEY_SHIFT_O = $cf           ;
            KEY_CTRL_TOP = $0f          ;
            KEY_CBM_O = $b9             ;

            KEY_P   = $50               ; 'P'
            KEY_SHIFT_P = $d0           ;
            KEY_CTRL = $10              ;
            KEY_CBM_P = $af             ;

            KEY_AT  = $40               ; '@'
            KEY_SHIFT_AT = $ba          ;
            KEY_CTRL_AT = $00           ; HOW is this possible?
            KEY_CBM_AT = $a4            ;

            KEY_STAR = $2a              ; '*'
            KEY_SHIFT_STAR = $c0        ;
; KEY_CTRL_STAR NOTHING     ;
            KEY_CBM_STAR = $df          ;

            KEY_UP_ARROW = $5e          ; '^'
            KEY_SHIFT_UP_ARROW = $de    ;
; KEY_GREEN       = $1E     ;
            KEY_CBM_UP_ARROW = $de      ;

; KEY_RESTORE   NONE

; --- Third Row ---
            KEY_STOP = $03              ; Run / Stop
            KEY_RUN = $83               ; Run
; KEY_CTRL_RUN  NOTHING     ;
; KEY_RUN         = $83     ; Run

; KEY_SHIFT     NONE

            KEY_A   = $41               ; 'A'
            KEY_SHIFT_A = $c1           ;
            KEY_CTRL_A = $01            ;
            KEY_CBM_A = $b0             ;

            KEY_S   = $53               ; 'S'
            KEY_SHIFT_S = $d3           ;
; KEY_HOME        = $13     ; Home
            KEY_CBM_S = $ae             ;

            KEY_D   = $44               ; 'D'
            KEY_SHIFT_D = $c4           ;
            KEY_CLR_ENTRY = $04         ;
            KEY_CBM_D = $ac             ;

            KEY_F   = $46               ; 'F'
            KEY_SHIFT_F = $c6           ;
            KEY_CTRL_F = $06            ;
            KEY_CBM_F = $bb             ;

            KEY_G   = $47               ; 'G'
            KEY_SHIFT_G = $c7           ;
            KEY_CTRL_G = $07            ;
            KEY_CBM_G = $a5             ;

            KEY_H   = $48               ; 'H'
            KEY_SHIFT_H = $c8           ;
            KEY_CTRL_H = $08            ;
            KEY_CBM_H = $b4             ;

            KEY_J   = $4a               ; 'J'
            KEY_SHIFT_J = $ca           ;
            KEY_CTRL_J = $0a            ;
            KEY_CBM_J = $b5             ;

            KEY_K   = $4b               ; 'K'
            KEY_SHIFT_K = $cb           ;
            KEY_CTRL_K = $0b            ;
            KEY_CBM_K = $a1             ;

            KEY_L   = $4c               ; 'L'
            KEY_SHIFT_L = $cc           ;
            KEY_CTRL_L = $0c            ;
            KEY_CBM_L = $b6             ;

            KEY_COLON = $3a             ; ':'
            KEY_LEFTBRACKET = $5b       ; '['

            KEY_SEMICOLAN = $3b         ; ';'
            KEY_RIGHTBRACKET = $5d      ; ']'
; KEY_RIGHT       = $1D     ; Cursor Right

            KEY_EQUAL = $3d             ; '='
; KEY_BLUE        = $1F     ;

            KEY_RETURN = $0d            ; Return / Enter
            KEY_SHIFT_RETURN = $8d      ;

; --- Fourth Row ---
; KEY_CBM       NONE
; KEY_SHIFT     NONE

            KEY_Z   = $5a               ; 'Z'
            KEY_SHIFT_Z = $da           ;
            KEY_CTRL_Z = $1a            ;
            KEY_CBM_Z = $ad             ;

            KEY_X   = $58               ; 'X'
            KEY_SHIFT_X = $d8           ;
            KEY_CTRL_X = $18            ;
            KEY_CBM_X = $bd             ;

            KEY_C   = $43               ; 'C'
            KEY_SHIFT_C = $c3           ;
            KEY_CTRL_C = $03            ; Run / Stop
            KEY_CBM_C = $bc             ;

            KEY_V   = $56               ; 'V'
            KEY_SHIFT_V = $d6           ;
            KEY_CTRL_V = $16            ;
            KEY_CBM_V = $be             ;

            KEY_B   = $42               ; 'B'
            KEY_SHIFT_B = $c2           ;
            KEY_CTRL_B = $02            ;
            KEY_CBM_B = $bf             ;

            KEY_N   = $4e               ; 'N'
            KEY_SHIFT_N = $ce           ;
            KEY_CTRL_N = $0e            ;
            KEY_CBM_N = $aa             ;

            KEY_M   = $4d               ; 'M'
            KEY_SHIFT_M = $cd           ;
            KEY_CTRL_M = $0d            ; Return / Enter
            KEY_CBM_M = $a7             ;

            KEY_COMMA = $2c             ; ','
            KEY_LESS_THAN = $3c         ;
; KEY_CTRL_COMMA NOTHING    ;
; KEY_CBM_COMMA = $3C       ;

            KEY_PERIOD = $2e            ; '.'
            KEY_GREATER_THAN = $3e      ;
; KEY_CTRL_PERIOD NOTHING   ;
; KEY_CBM_PERIOD = $3E      ;

            KEY_SLASH = $2f             ; '/'
            KEY_QUESTION = $3f          ;
; KEY_CTRL_SLASH NOTHING    ;
; KEY_CBM_SLASH = $3F       ;

; KEY_SHIFT     NONE
            KEY_DOWN = $11              ; Cursor Down
; KEY_UP        = $91        ; Cursor Down

            KEY_RIGHT = $1d             ; Cursor Right
; KEY_LEFT        = $9D     ; Cursor Left

; --- Fifth Row ---
            KEY_SPACE = $20             ; Spacebar
            KEY_SHIFT_SPACE = $a0       ; shift Spacebar

; --- 128 Top Row ---
            KEY_ESC = $1b               ; Escape (where applicable)
            KEY_TAB = $09               ; TAB
; KEY_ALT       NONE
; KEY_CAPS      NONE
            KEY_HELP = $84              ; HELP
            ; KEY_HELP = $84              ; HELP
            KEY_LINEFEED = $0a          ; LF
; KEY_40_80     NONE
; KEY_SCR       NONE
            KEY_UP  = $91               ; Cursor Up
;KEY_DOWN        = $11       ; Cursor Down
            KEY_LEFT = $9d              ; Cursor Left
;KEY_RIGHT       = $1D       ; Cursor Right
;KEY_F1          = $85       ; F1 (Unshifted)
;KEY_F3          = $86       ; F3 (Unshifted)
;KEY_F5          = $87       ; F5 (Unshifted)
;KEY_F7          = $88       ; F7 (Unshifted)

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
; FORMAT_FIX16 Routine (Space-padded for alignment)
;
; IN: FIXPTR  Pointer to fix16 value
; ====================================================
FORMAT_FIX16:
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

            ; Set uniform offsets for both positive and negative (Index 0 reserved for sign/space)
            lda     #1
            sta     FMT_INTOFF
            lda     #6
            sta     FMT_FRACOFF
            lda     #10
            sta     FMT_DIG5IDX
            lda     #11
            sta     FMT_NULLIDX

            lda     FMT_VAL+3
            bmi     FORMAT_FIX16_NegativeNumber

            lda     #0
            sta     FMT_SIGNFLG
            jmp     FORMAT_FIX16_FormatCore

FORMAT_FIX16_NegativeNumber:
            lda     #1
            sta     FMT_SIGNFLG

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
            ; Put space (' ') for positive, minus ('-') for negative at index 0
            lda     FMT_SIGNFLG
            bne     FORMAT_FIX16_StoreMinus
            lda     #' '
            jmp     FORMAT_FIX16_WriteSign
FORMAT_FIX16_StoreMinus:
            lda     #'-'
FORMAT_FIX16_WriteSign:
            sta     STRING_BUF

            lda     FMT_VAL+2
            sta     TEMP16
            lda     FMT_VAL+3
            sta     TEMP16+1

            ldx     FMT_INTOFF
            jsr     U16_TO_4_ASCII

            ldx     FMT_INTOFF
            inx
            inx
            inx
            inx
            lda     #$2e
            sta     STRING_BUF,x

            lda     FMT_VAL
            sta     SCRATCH_FRAC
            lda     FMT_VAL+1
            sta     SCRATCH_FRAC+1

            ; MULT16I_PUSH16_1: SCRATCH_FRAC

            lda     #0
            sta     TEMP_PROD32         ; Result byte 0
            sta     TEMP_PROD32 + 1     ; Result byte 1
            sta     TEMP_PROD32 + 2     ; Result byte 2
            ; A must also start at zero!
            ; Do this after clearing the destination.
            lda     #0

            ldx     #16
            MULT16I_l1_1:
            lsr     SCRATCH_FRAC + 1
            ror     SCRATCH_FRAC
            bcc     MULT16I_l2_1

            tay
            clc
            lda     #<10000
            adc     TEMP_PROD32 + 2
            sta     TEMP_PROD32 + 2

            tya
            adc     #>10000
            MULT16I_l2_1:
            ror
            ror     TEMP_PROD32 + 2
            ror     TEMP_PROD32 + 1
            ror     TEMP_PROD32

            dex
            bne     MULT16I_l1_1

            sta     TEMP_PROD32 + 3
            ; MULT16I_POP16_1: SCRATCH_FRAC

            lda     TEMP_PROD32+2
            sta     TEMP16
            lda     TEMP_PROD32+3
            sta     TEMP16+1

            ldx     FMT_FRACOFF
            jsr     U16_TO_4_ASCII

            lda     TEMP_PROD32
            sta     SCRATCH_FRAC
            lda     TEMP_PROD32+1
            sta     SCRATCH_FRAC+1

            ; MULT16I_PUSH16_2: SCRATCH_FRAC

            lda     #0
            sta     TEMP_PROD32         ; Result byte 0
            sta     TEMP_PROD32 + 1     ; Result byte 1
            sta     TEMP_PROD32 + 2     ; Result byte 2
            ; A must also start at zero!
            ; Do this after clearing the destination.
            lda     #0

            ldx     #16
            MULT16I_l1_2:
            lsr     SCRATCH_FRAC + 1
            ror     SCRATCH_FRAC
            bcc     MULT16I_l2_2

            tay
            clc
            lda     #<10
            adc     TEMP_PROD32 + 2
            sta     TEMP_PROD32 + 2

            tya
            adc     #>10
            MULT16I_l2_2:
            ror
            ror     TEMP_PROD32 + 2
            ror     TEMP_PROD32 + 1
            ror     TEMP_PROD32

            dex
            bne     MULT16I_l1_2

            sta     TEMP_PROD32 + 3
            ; MULT16I_POP16_2: SCRATCH_FRAC

            lda     TEMP_PROD32+2
            clc
            adc     #$30
            ldx     FMT_DIG5IDX
            sta     STRING_BUF,x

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
; U16_TO_4_ASCII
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

            SETPOS  = 1
            NEXTROW = 2
            STRING  = 3
            INT8    = 4
            INT8_HEX = 5
            INT16   = 6
            FIX16   = 7
            INT8_I  = 8
            INT16_HEX = 9
            VRT_ARRAY = 10
            VRT_PTR_ARRAY = 11
            BRD_C   = 12
            SCR_C   = 13
            TAB     = 14
            SPC     = 15
            CLS     = 16
            STRING_VAR = 17
            INT16_HEX_I = 18

            ENDPAGE = $ff

DisplayPage:
DisplayPage_CmdLoop:
            jsr     DisplayPage_GetNextByte
            lda     DisplayPage_Char

            ; check for done first
            cmp     #ENDPAGE
            bne     DisplayPage_Cmd_Continue

            jmp     DisplayPage_Done

DisplayPage_Cmd_Continue:
            cmp     #SETPOS
            bne     DisplayPage_Check_NextRow

; SetPos
            jsr     DisplayPage_GetNextByte
            lda     DisplayPage_Char
            sta     DisplayPage_Row

            jsr     DisplayPage_GetNextByte
            ldy     DisplayPage_Char
            ldx     DisplayPage_Row
            clc
            jsr     PLOT

            jmp     DisplayPage_CmdLoop

DisplayPage_Check_NextRow:
            cmp     #NEXTROW
            bne     DisplayPage_Check_String

; NextRow
            inc     DisplayPage_Row
            ldx     DisplayPage_Row
            ldy     #$00
            clc
            jsr     PLOT

            jmp     DisplayPage_CmdLoop

DisplayPage_Check_String:
            cmp     #STRING
            bne     DisplayPage_Check_StringVar

; Print String
            lda     TXPTR
            ldy     TXPTR + 1
            jsr     SAFE_STROUT

            ; advance TXPTR past terminating null
DisplayPage_Char_Loop:
            jsr     DisplayPage_GetNextByte
            lda     DisplayPage_Char
            bne     DisplayPage_Char_Loop

            jmp     DisplayPage_CmdLoop

DisplayPage_Check_StringVar:
            cmp     #STRING_VAR
            bne     DisplayPage_Check_Int8

; Print String
            jsr     DisplayPage_GetPtr
            lda     DisplayPage_Ptr
            ldy     DisplayPage_Ptr + 1
            jsr     SAFE_STROUT

            jmp     DisplayPage_CmdLoop

DisplayPage_Check_Int8:
            cmp     #INT8
            bne     DisplayPage_Check_Int8Hex

; Print Int8
            jsr     DisplayPage_GetByteFromPtr
            lda     DisplayPage_Byte
            sta     TEMP16
            lda     #0
            sta     TEMP16 + 1
            jsr     PRINT_INT16

            jmp     DisplayPage_CmdLoop

DisplayPage_Check_Int8Hex:
            cmp     #INT8_HEX
            bne     DisplayPage_Check_Int16

; Print Int8_Hex
            jsr     DisplayPage_GetByteFromPtr
            lda     DisplayPage_Byte
            sta     TMP
            jsr     PRINT8_HEX

            jmp     DisplayPage_CmdLoop

DisplayPage_Check_Int16:
            cmp     #INT16
            bne     DisplayPage_Check_Int16_Hex_I

; Print Int16
            jsr     DisplayPage_GetWordFromPtr
            lda     DisplayPage_Word
            sta     TEMP16
            lda     DisplayPage_Word + 1
            sta     TEMP16 + 1
            jsr     PRINT_INT16

            jmp     DisplayPage_CmdLoop

DisplayPage_Check_Int16_Hex_I:
            cmp     #INT16_HEX_I
            bne     DisplayPage_Check_Fix16

; Print Int16 hex io
            jsr     DisplayPage_GetWord
            lda     DisplayPage_Word
            sta     TEMP16
            lda     DisplayPage_Word + 1
            sta     TEMP16 + 1
            jsr     PRINT_INT16_HEX

            jmp     DisplayPage_CmdLoop

DisplayPage_Check_Fix16:
            cmp     #FIX16
            bne     DisplayPage_Check_Int8_I

; Print Fix16
            jsr     DisplayPage_GetPtr
            lda     DisplayPage_Ptr
            sta     FIXPTR
            lda     DisplayPage_Ptr + 1
            sta     FIXPTR + 1
            jsr     PRINT_FIX16

            jmp     DisplayPage_CmdLoop

DisplayPage_Check_Int8_I:
            cmp     #INT8_I
            bne     DisplayPage_Check_Int16_Hex

; Print Int8 immediate (not a var)
            jsr     DisplayPage_GetNextByte
            lda     DisplayPage_Char
            sta     TEMP16
            lda     #0
            sta     TEMP16 + 1
            jsr     PRINT_INT16

            jmp     DisplayPage_CmdLoop

DisplayPage_Check_Int16_Hex:
            cmp     #INT16_HEX
            bne     DisplayPage_Check_VRT_Array

; Print Int16_Hex
            jsr     DisplayPage_GetWordFromPtr
            lda     DisplayPage_Word
            sta     TEMP16
            lda     DisplayPage_Word + 1
            sta     TEMP16 + 1
            jsr     PRINT_INT16_HEX

            jmp     DisplayPage_CmdLoop

DisplayPage_Check_VRT_Array:
            cmp     #VRT_ARRAY
            beq     DisplayPage_Print_Vert_Array
            jmp     DisplayPage_Check_Ptr_VRT_Array

DisplayPage_Print_Vert_Array:
            jsr     DisplayPage_Get_Vert_Params

            ; get the Vert ptr
            jsr     DisplayPage_GetPtr
            lda     DisplayPage_Ptr
            sta     DisplayPage_VERT_PTR
            lda     DisplayPage_Ptr + 1
            sta     DisplayPage_VERT_PTR + 1

DisplayPage_PrintVertex:
            ; Initialize counters
            lda     #0
            sta     DisplayPage_INDEX

DisplayPage_VertLoop:
            ; Have we printed all vertices?
            lda     DisplayPage_INDEX
            cmp     DisplayPage_VertCount
            bcc     DisplayPage_Vert_Continue
            jmp     DisplayPage_Vert_Done

DisplayPage_Vert_Continue:
            ;------------------------------------
            ; X coordinate - column VertCol_0
            ;------------------------------------
            ldx     DisplayPage_Row
            ldy     DisplayPage_VertCol_0
            clc
            jsr     PLOT

            lda     DisplayPage_VERT_PTR
            sta     FIXPTR
            lda     DisplayPage_VERT_PTR + 1
            sta     FIXPTR + 1
            jsr     PRINT_FIX16

            clc
            lda     DisplayPage_VERT_PTR
            adc     #<4
            sta     DisplayPage_VERT_PTR
            lda     DisplayPage_VERT_PTR + 1
            adc     #>4
            sta     DisplayPage_VERT_PTR + 1

            ;------------------------------------
            ; Y coordinate - VertCol_1
            ;------------------------------------
            ldx     DisplayPage_Row
            ldy     DisplayPage_VertCol_1
            clc
            jsr     PLOT

            lda     DisplayPage_VERT_PTR
            sta     FIXPTR
            lda     DisplayPage_VERT_PTR + 1
            sta     FIXPTR + 1
            jsr     PRINT_FIX16

            clc
            lda     DisplayPage_VERT_PTR
            adc     #<4
            sta     DisplayPage_VERT_PTR
            lda     DisplayPage_VERT_PTR + 1
            adc     #>4
            sta     DisplayPage_VERT_PTR + 1

            ;------------------------------------
            ; Z coordinate - VertCol_2
            ;------------------------------------
            ldx     DisplayPage_Row
            ldy     DisplayPage_VertCol_2
            clc
            jsr     PLOT

            lda     DisplayPage_VERT_PTR
            sta     FIXPTR
            lda     DisplayPage_VERT_PTR + 1
            sta     FIXPTR + 1
            jsr     PRINT_FIX16

            clc
            lda     DisplayPage_VERT_PTR
            adc     #<4
            sta     DisplayPage_VERT_PTR
            lda     DisplayPage_VERT_PTR + 1
            adc     #>4
            sta     DisplayPage_VERT_PTR + 1

            ;------------------------------------
            ; W coordinate - VertCol_3
            ;------------------------------------
            ldx     DisplayPage_Row
            ldy     DisplayPage_VertCol_3
            clc
            jsr     PLOT

            lda     DisplayPage_VERT_PTR
            sta     FIXPTR
            lda     DisplayPage_VERT_PTR + 1
            sta     FIXPTR + 1
            jsr     PRINT_FIX16

            clc
            lda     DisplayPage_VERT_PTR
            adc     #<4
            sta     DisplayPage_VERT_PTR
            lda     DisplayPage_VERT_PTR + 1
            adc     #>4
            sta     DisplayPage_VERT_PTR + 1

            ; Advance counters
            inc     DisplayPage_INDEX
            inc     DisplayPage_Row

            jmp     DisplayPage_VertLoop

DisplayPage_Vert_Done:
            jmp     DisplayPage_CmdLoop

DisplayPage_Check_Ptr_VRT_Array:
            cmp     #VRT_PTR_ARRAY
            beq     DisplayPage_Print_Vert_Ptr_Array
            jmp     DisplayPage_Check_BrdC

DisplayPage_Print_Vert_Ptr_Array:
            jsr     DisplayPage_Get_Vert_Params

            ; get the Vert ptr
            jsr     DisplayPage_GetPtr
            lda     DisplayPage_Ptr
            sta     LOC
            lda     DisplayPage_Ptr + 1
            sta     LOC + 1

            ldy     #0
            lda     (LOC),y
            sta     DisplayPage_VERT_PTR
            inc     LOC
            bne     INC16_exit_1
            inc     LOC + 1
            INC16_exit_1:
            lda     (LOC),y
            sta     DisplayPage_VERT_PTR + 1

            jmp     DisplayPage_PrintVertex

DisplayPage_Check_BrdC:
            cmp     #BRD_C
            beq     DisplayPage_Print_BrdC
            jmp     DisplayPage_Check_SrcC

DisplayPage_Print_BrdC:
            jsr     DisplayPage_GetNextByte
            lda     DisplayPage_Char
            sta     Border

            jmp     DisplayPage_CmdLoop

DisplayPage_Check_SrcC:
            cmp     #SCR_C
            beq     DisplayPage_Print_SrcC
            jmp     DisplayPage_Check_Tab

DisplayPage_Print_SrcC:
            jsr     DisplayPage_GetNextByte
            lda     DisplayPage_Char
            sta     SCREENC

            jmp     DisplayPage_CmdLoop
DisplayPage_Check_Tab:
            cmp     #TAB
            bne     DisplayPage_Check_Spc
            jmp     DisplayPage_Print_Tab

DisplayPage_Print_Tab:
            jsr     DisplayPage_GetNextByte
            ldy     DisplayPage_Char
            ldx     DisplayPage_Row
            clc
            jsr     PLOT

            jmp     DisplayPage_CmdLoop

DisplayPage_Check_Spc:
            cmp     #SPC
            bne     DisplayPage_Check_Cls
            jmp     DisplayPage_Print_Spc

DisplayPage_Print_Spc:
            jsr     PRINT_SP

            jmp     DisplayPage_CmdLoop

DisplayPage_Check_Cls:
            cmp     #CLS
            bne     DisplayPage_Bad_Cmd
            jmp     DisplayPage_Print_Cls

DisplayPage_Print_Cls:
            jsr     CLEARSCREEN
            ldy     #0
            ldx     #0
            stx     DisplayPage_Row
            clc
            jsr     PLOT

            jmp     DisplayPage_CmdLoop

DisplayPage_Bad_Cmd:
DisplayPage_Done:
            rts

DisplayPage_GetNextByte:
            ldy     #0
            lda     (TXPTR),y
            sta     DisplayPage_Char
            inc     TXPTR
            bne     INC16_exit_2
            inc     TXPTR + 1
            INC16_exit_2:
            rts

DisplayPage_GetPtr:
            jsr     DisplayPage_GetNextByte
            lda     DisplayPage_Char
            sta     DisplayPage_Ptr
            jsr     DisplayPage_GetNextByte
            lda     DisplayPage_Char
            sta     DisplayPage_Ptr + 1
            rts

DisplayPage_GetWord:
            jsr     DisplayPage_GetNextByte
            lda     DisplayPage_Char
            sta     DisplayPage_Word
            jsr     DisplayPage_GetNextByte
            lda     DisplayPage_Char
            sta     DisplayPage_Word + 1
            rts

DisplayPage_GetByteFromPtr:
            jsr     DisplayPage_GetPtr
            lda     DisplayPage_Ptr
            sta     LOC
            lda     DisplayPage_Ptr + 1
            sta     LOC + 1

            ldy     #0
            lda     (LOC),y
            sta     DisplayPage_Byte
            rts

DisplayPage_GetWordFromPtr:
            jsr     DisplayPage_GetPtr
            lda     DisplayPage_Ptr
            sta     LOC
            lda     DisplayPage_Ptr + 1
            sta     LOC + 1

            ldy     #0
            lda     (LOC),y
            sta     DisplayPage_Word
            inc     LOC
            bne     INC16_exit_3
            inc     LOC + 1
            INC16_exit_3:
            lda     (LOC),y
            sta     DisplayPage_Word + 1
            rts

DisplayPage_Get_Vert_Params:
            ; get the count
            jsr     DisplayPage_GetByteFromPtr
            lda     DisplayPage_Byte
            sta     DisplayPage_VertCount

            ; column for x
            jsr     DisplayPage_GetNextByte
            lda     DisplayPage_Char
            sta     DisplayPage_VertCol_0

            ; column for y
            jsr     DisplayPage_GetNextByte
            lda     DisplayPage_Char
            sta     DisplayPage_VertCol_1

            ; column for z
            jsr     DisplayPage_GetNextByte
            lda     DisplayPage_Char
            sta     DisplayPage_VertCol_2

            ; column for w
            jsr     DisplayPage_GetNextByte
            lda     DisplayPage_Char
            sta     DisplayPage_VertCol_3
            rts

DisplayPage_Char:
            .byte   $00
DisplayPage_Word:
            .word   $0000
DisplayPage_Ptr:
            .word   $0000
DisplayPage_Byte:
            .byte   $00
DisplayPage_Row:
            .byte   $00
DisplayPage_VertCount:
            .byte   $00
DisplayPage_VertCol_0:
            .byte   $00
DisplayPage_VertCol_1:
            .byte   $00
DisplayPage_VertCol_2:
            .byte   $00
DisplayPage_VertCol_3:
            .byte   $00
DisplayPage_VERT_PTR:
            .word   $0000
DisplayPage_INDEX:
            .byte   $00

GetKey:
            jsr     GETIN
            beq     GetKey
            rts

CopyFix16Terms:
            ldy     #0
CopyFix16Terms_Loop:
            lda     (FIX16_A_PTR), y
            sta     FIX16_A, y
            lda     (FIX16_B_PTR), y
            sta     FIX16_B, y
            lda     (FIX16_RESULT_PTR), y
            sta     FIX16_C, y
            iny
            cpy     #4
            bne     CopyFix16Terms_Loop
            rts
FIX16_A:      .word   0, 0
FIX16_B:      .word   0, 0
FIX16_C:      .word   0, 0
