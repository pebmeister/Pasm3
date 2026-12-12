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
            FIX16PTR   = 19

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
            bne     DisplayPage_Check_Fix16_Ptr

; Print Int16 hex io
            jsr     DisplayPage_GetWord
            lda     DisplayPage_Word
            sta     TEMP16
            lda     DisplayPage_Word + 1
            sta     TEMP16 + 1
            jsr     PRINT_INT16_HEX

            jmp     DisplayPage_CmdLoop

DisplayPage_Check_Fix16_Ptr:
            cmp     #FIX16PTR
            bne     DisplayPage_Check_Fix16
            jsr     DisplayPage_GetPtr
            lda     DisplayPage_Ptr
            sta     FIXPTR
            lda     DisplayPage_Ptr + 1            
            sta     FIXPTR + 1
            lda     (FIXPTR),y
            sta     DisplayPage_Ptr
            iny
            lda     (FIXPTR),y
            sta     DisplayPage_Ptr + 1
            jmp     Fix16_Core


DisplayPage_Check_Fix16:
            cmp     #FIX16
            bne     DisplayPage_Check_Int8_I            

; Print Fix16
            jsr     DisplayPage_GetPtr
Fix16_Core            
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
