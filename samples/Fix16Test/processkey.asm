ProcessKey:
        cmp     #KEY_G
        bne     +     

;   GRAPHICS
        jsr     SwitchToHGR         ; Turn on graphics memory
        rts
+
        cmp     #KEY_T
        bne     +
;   TEXT
        jsr     SwitchToText         ; Turn on TEXT memory
        rts

; =================== ROTATION =================== 

+
        cmp     #KEY_E
        bne     +

; Rot Z clock wise
        clc
        lda     ROT_Z_ANGLE
        adc     #ROT_DELTA
        sta     ROT_Z_ANGLE
        rts
+
        cmp     #KEY_Q
        bne     +

; Rot Z counter clock wise        
        sec
        lda     ROT_Z_ANGLE
        sbc     #ROT_DELTA
        sta     ROT_Z_ANGLE
        rts
+
        cmp     #KEY_D
        bne     +

; Rot Y clock wise
        clc
        lda     ROT_Y_ANGLE
        adc     #02
        sta     ROT_Y_ANGLE
        rts
+
        cmp     #KEY_A
        bne     +

; Rot Y counter clock wise        
        sec
        lda     ROT_Y_ANGLE
        sbc     #02
        sta     ROT_Y_ANGLE
        rts
+
        cmp     #KEY_W
        bne     +

; Rot X clock wise
        clc
        lda     ROT_X_ANGLE
        adc     #ROT_DELTA
        sta     ROT_X_ANGLE
        rts
+
        cmp     #KEY_S
        bne     +

; Rot X counter clock wise        
        sec
        lda     ROT_X_ANGLE
        sbc     #ROT_DELTA
        sta     ROT_X_ANGLE
        rts

; =================== SCALE =================== 
+
        cmp     #KEY_SHIFT_E
        bne     +

; Scale Z inc       
        lda     #<SCALE_Z
        sta     FIX16_A_PTR
        sta     FIX16_RESULT_PTR
        lda     #>SCALE_Z
        sta     FIX16_A_PTR + 1
        sta     FIX16_RESULT_PTR + 1

        lda     #<SCALE_INCREMENT
        sta     FIX16_B_PTR
        lda     #>SCALE_INCREMENT
        sta     FIX16_B_PTR + 1
        jsr     FIX16_ADD
        rts
+
        cmp     #KEY_SHIFT_Q
        bne     +

; Scale Z dec        
        lda     #<SCALE_Z
        sta     FIX16_A_PTR
        sta     FIX16_RESULT_PTR
        lda     #>SCALE_Z
        sta     FIX16_A_PTR + 1
        sta     FIX16_RESULT_PTR + 1

        lda     #<SCALE_INCREMENT
        sta     FIX16_B_PTR
        lda     #>SCALE_INCREMENT
        sta     FIX16_B_PTR + 1
        jsr     FIX16_SUB
        rts
+
        cmp     #KEY_SHIFT_D
        bne     +

; Scale Y inc
        lda     #<SCALE_Y
        sta     FIX16_A_PTR
        sta     FIX16_RESULT_PTR
        lda     #>SCALE_Y
        sta     FIX16_A_PTR + 1
        sta     FIX16_RESULT_PTR + 1

        lda     #<SCALE_INCREMENT
        sta     FIX16_B_PTR
        lda     #>SCALE_INCREMENT
        sta     FIX16_B_PTR + 1
        jsr     FIX16_ADD
        rts
+
        cmp     #KEY_SHIFT_A
        bne     +

; Scale Y dec       
        lda     #<SCALE_Y
        sta     FIX16_A_PTR
        sta     FIX16_RESULT_PTR
        lda     #>SCALE_Y
        sta     FIX16_A_PTR + 1
        sta     FIX16_RESULT_PTR + 1

        lda     #<SCALE_INCREMENT
        sta     FIX16_B_PTR
        lda     #>SCALE_INCREMENT
        sta     FIX16_B_PTR + 1
        jsr     FIX16_SUB
        rts
+
        cmp     #KEY_SHIFT_W
        bne     +

; Scale X inc
        lda     #<SCALE_X
        sta     FIX16_A_PTR
        sta     FIX16_RESULT_PTR
        lda     #>SCALE_X
        sta     FIX16_A_PTR + 1
        sta     FIX16_RESULT_PTR + 1

        lda     #<SCALE_INCREMENT
        sta     FIX16_B_PTR
        lda     #>SCALE_INCREMENT
        sta     FIX16_B_PTR + 1
        jsr     FIX16_ADD
        rts
+
        cmp     #KEY_SHIFT_S
        bne     +

; Scale X decrement        
        lda     #<SCALE_X
        sta     FIX16_A_PTR
        sta     FIX16_RESULT_PTR
        lda     #>SCALE_X
        sta     FIX16_A_PTR + 1
        sta     FIX16_RESULT_PTR + 1

        lda     #<SCALE_INCREMENT
        sta     FIX16_B_PTR
        lda     #>SCALE_INCREMENT
        sta     FIX16_B_PTR + 1
        jsr     FIX16_SUB
        rts
+
        rts