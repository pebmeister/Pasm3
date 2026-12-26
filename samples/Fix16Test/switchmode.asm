            TXT_BANK = 0
            TXT_SCR_RAM = 1
            HGR_BANK = 2
            HGR_SRC_RAM = 0
            HGR_BITMAP_SLOT = 1

            ; ************************************
            ;
            ; SwitchToText
            ;
            ; ************************************
SwitchToText:
            lda     GrahicsMode
            bne     @Continue
            rts

@Continue
            lda     #0
            sta     GrahicsMode
            
            lda     Border
            sta     BorderSV
            
            lda     #TXT_BANK
            jsr     BankSelect

            lda     #TXT_SCR_RAM        ; Screen Ram
            ldx     #VIC_MODE_TEXT
            jsr     SetVICSlots

            jsr     HGROff              ; Turn off bitmap mode ($D011 bit 5 = 0)
            jmp     CLEARSCREEN         ; Clear the text buffer

            ; ************************************
            ;
            ; SwitchToHGR
            ;
            ; ************************************
SwitchToHGR:
            lda     GrahicsMode
            beq     @Continue
            rts
@Continue
            lda     #1
            sta     GrahicsMode

            lda     BorderSV
            sta     Border

            lda     #HGR_BANK
            jsr     BankSelect

            lda     #HGR_SRC_RAM        ; Screen Ram
            ldy     #HGR_BITMAP_SLOT    ; Bitmap
            ldx     #VIC_MODE_BITMAP
            jsr     SetVICSlots

            jsr     HGRInit
            jmp     HGROn

BorderSV  
            .ds  1
GrahicsMode
            .ds 1
            