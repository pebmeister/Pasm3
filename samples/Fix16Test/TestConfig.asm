Test_CONFIG:
            lda     #<Test_Config_PG
            sta     TXPTR
            lda     #>Test_Config_PG
            sta     TXPTR + 1
            jsr     DisplayPage
            jsr     GetKey 
            rts

Test_Config_PG:
            .byte   BRD_C, COLOR_GREEN
            .byte   SCR_C, COLOR_BLUE
            .byte   CLS
            .byte   STRING, KEY_YELLOW, KEY_REVERSE_ON, "CONFIG ", KEY_REVERSE_OFF, 0
            .byte   NEXTROW
            .byte   STRING, KEY_YELLOW, "WIDTH:    ", KEY_WHITE, 0
            .byte   FIX16
            .word   Screen_Width
            .byte   TAB, 20
            .byte   STRING, KEY_YELLOW, "HEIGHT:   ", KEY_WHITE, 0
            .byte   FIX16
            .word   Screen_Height
            .byte   NEXTROW
            .byte   STRING, KEY_YELLOW, "NEAR:     ", KEY_WHITE, 0 
            .byte   FIX16
            .word   Near_Plane
            .byte   TAB, 20
            .byte   STRING, KEY_YELLOW, "FAR:      ", KEY_WHITE, 0
            .byte   FIX16       
            .word   Far_Plane
            .byte   NEXTROW
            .byte   STRING, KEY_YELLOW, "FOV:      ", KEY_WHITE, 0
            .byte   FIX16
            .word   Fov
            .byte   NEXTROW
            .byte   NEXTROW
            .byte   STRING, KEY_YELLOW, "TX: ", KEY_WHITE, 0
            .byte   FIX16
            .word   Tx
            .byte   TAB, 12
            .byte   STRING, KEY_YELLOW, "TY: ", KEY_WHITE, 0
            .byte   FIX16
            .word   Ty  
            .byte   TAB, 24
            .byte   STRING, KEY_YELLOW, "TZ: ", KEY_WHITE, 0    
            .byte   FIX16
            .word   Tz         
            .byte   NEXTROW
            .byte   STRING, KEY_YELLOW, "RX: ", KEY_WHITE, 0
            .byte   FIX16
            .word   Rx
            .byte   TAB, 12
            .byte   STRING, KEY_YELLOW, "RY: ", KEY_WHITE, 0
            .byte   FIX16
            .word   Ry  
            .byte   TAB, 24
            .byte   STRING, KEY_YELLOW, "RZ: ", KEY_WHITE, 0    
            .byte   FIX16
            .word   Rz         
            .byte   NEXTROW
            .byte   STRING, KEY_YELLOW, "SX: ", KEY_WHITE, 0
            .byte   FIX16
            .word   Sx
            .byte   TAB, 12
            .byte   STRING, KEY_YELLOW, "SY: ", KEY_WHITE, 0
            .byte   FIX16
            .word   Sy  
            .byte   TAB, 24
            .byte   STRING, KEY_YELLOW, "SZ: ", KEY_WHITE, 0    
            .byte   FIX16
            .word   Sz         
            .byte   ENDPAGE
