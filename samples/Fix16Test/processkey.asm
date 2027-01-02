ProcessKey:
        cmp     #KEY_SHIFT_G
        bne     +     

;   GRAPHICS
        jsr     SwitchToHGR         ; Turn on graphics memory
        rts
+
        cmp     #KEY_SHIFT_T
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
        adc     ROT_DELTA
        sta     ROT_Z_ANGLE
        rts
+
        cmp     #KEY_Q
        bne     +

; Rot Z counter clock wise        
        sec
        lda     ROT_Z_ANGLE
        sbc     ROT_DELTA
        sta     ROT_Z_ANGLE
        rts
+
        cmp     #KEY_D
        bne     +

; Rot Y clock wise
        clc
        lda     ROT_Y_ANGLE
        adc     ROT_DELTA
        sta     ROT_Y_ANGLE
        rts
+
        cmp     #KEY_A
        bne     +

; Rot Y counter clock wise        
        sec
        lda     ROT_Y_ANGLE
        sbc     ROT_DELTA
        sta     ROT_Y_ANGLE
        rts
+
        cmp     #KEY_W
        bne     +

; Rot X clock wise
        clc
        lda     ROT_X_ANGLE
        adc     ROT_DELTA
        sta     ROT_X_ANGLE
        rts
+
        cmp     #KEY_S
        bne     +

; Rot X counter clock wise        
        sec
        lda     ROT_X_ANGLE
        sbc     ROT_DELTA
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

        lda     #<SCALE_DELTA
        sta     FIX16_B_PTR
        lda     #>SCALE_DELTA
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

        lda     #<SCALE_DELTA
        sta     FIX16_B_PTR
        lda     #>SCALE_DELTA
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

        lda     #<SCALE_DELTA
        sta     FIX16_B_PTR
        lda     #>SCALE_DELTA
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

        lda     #<SCALE_DELTA
        sta     FIX16_B_PTR
        lda     #>SCALE_DELTA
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

        lda     #<SCALE_DELTA
        sta     FIX16_B_PTR
        lda     #>SCALE_DELTA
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
        lda     #<SCALE_DELTA
        sta     FIX16_B_PTR
        lda     #>SCALE_DELTA
        sta     FIX16_B_PTR + 1
        jsr     FIX16_SUB
        rts

+
        cmp     #KEY_Z
        bne     +

; Scale ALL inc
        lda     #<SCALE_DELTA
        sta     FIX16_B_PTR
        lda     #>SCALE_DELTA
        sta     FIX16_B_PTR + 1
        lda     #<SCALE_X
        sta     FIX16_A_PTR
        sta     FIX16_RESULT_PTR
        lda     #>SCALE_X
        sta     FIX16_A_PTR + 1
        sta     FIX16_RESULT_PTR + 1
        jsr     FIX16_ADD
        lda     #<SCALE_Y
        sta     FIX16_A_PTR
        sta     FIX16_RESULT_PTR
        lda     #>SCALE_Y
        sta     FIX16_A_PTR + 1
        sta     FIX16_RESULT_PTR + 1
        jsr     FIX16_ADD
        lda     #<SCALE_Z
        sta     FIX16_A_PTR
        sta     FIX16_RESULT_PTR
        lda     #>SCALE_Z
        sta     FIX16_A_PTR + 1
        sta     FIX16_RESULT_PTR + 1
        jsr     FIX16_ADD
        rts

+
        cmp     #KEY_SHIFT_Z
        bne     +

; Scale ALL Dec
        lda     #<SCALE_DELTA
        sta     FIX16_B_PTR
        lda     #>SCALE_DELTA
        sta     FIX16_B_PTR + 1
        lda     #<SCALE_X
        sta     FIX16_A_PTR
        sta     FIX16_RESULT_PTR
        lda     #>SCALE_X
        sta     FIX16_A_PTR + 1
        sta     FIX16_RESULT_PTR + 1
        jsr     FIX16_SUB
        lda     #<SCALE_Y
        sta     FIX16_A_PTR
        sta     FIX16_RESULT_PTR
        lda     #>SCALE_Y
        sta     FIX16_A_PTR + 1
        sta     FIX16_RESULT_PTR + 1
        jsr     FIX16_SUB
        lda     #<SCALE_Z
        sta     FIX16_A_PTR
        sta     FIX16_RESULT_PTR
        lda     #>SCALE_Z
        sta     FIX16_A_PTR + 1
        sta     FIX16_RESULT_PTR + 1
        jsr     FIX16_SUB
        rts

; =================== Translation========== 
+
        cmp     #KEY_CTRL_E
        bne     +

; Trans Z inc       
        lda     #<TRANS_Z
        sta     FIX16_A_PTR
        sta     FIX16_RESULT_PTR
        lda     #>TRANS_Z
        sta     FIX16_A_PTR + 1
        sta     FIX16_RESULT_PTR + 1

        lda     #<TRANS_DELTA
        sta     FIX16_B_PTR
        lda     #>TRANS_DELTA
        sta     FIX16_B_PTR + 1
        jsr     FIX16_ADD
        rts
+
        cmp     #KEY_CTRL_Q
        bne     +

; Trans Z dec        
        lda     #<TRANS_Z
        sta     FIX16_A_PTR
        sta     FIX16_RESULT_PTR
        lda     #>TRANS_Z
        sta     FIX16_A_PTR + 1
        sta     FIX16_RESULT_PTR + 1

        lda     #<TRANS_DELTA
        sta     FIX16_B_PTR
        lda     #>TRANS_DELTA
        sta     FIX16_B_PTR + 1
        jsr     FIX16_SUB
        rts
+
        cmp     #KEY_CLR_ENTRY
        bne     +

; Trans Y inc
        lda     #<TRANS_Y
        sta     FIX16_A_PTR
        sta     FIX16_RESULT_PTR
        lda     #>TRANS_Y
        sta     FIX16_A_PTR + 1
        sta     FIX16_RESULT_PTR + 1

        lda     #<TRANS_DELTA
        sta     FIX16_B_PTR
        lda     #>TRANS_DELTA
        sta     FIX16_B_PTR + 1
        jsr     FIX16_ADD
        rts
+
        cmp     #KEY_CTRL_A
        bne     +

; Trans Y dec       
        lda     #<TRANS_Y
        sta     FIX16_A_PTR
        sta     FIX16_RESULT_PTR
        lda     #>TRANS_Y
        sta     FIX16_A_PTR + 1
        sta     FIX16_RESULT_PTR + 1

        lda     #<TRANS_DELTA
        sta     FIX16_B_PTR
        lda     #>TRANS_DELTA
        sta     FIX16_B_PTR + 1
        jsr     FIX16_SUB
        rts
+
        cmp     #KEY_CTRL_W
        bne     +

; Trans X inc
        lda     #<TRANS_X
        sta     FIX16_A_PTR
        sta     FIX16_RESULT_PTR
        lda     #>TRANS_X
        sta     FIX16_A_PTR + 1
        sta     FIX16_RESULT_PTR + 1

        lda     #<TRANS_DELTA
        sta     FIX16_B_PTR
        lda     #>TRANS_DELTA
        sta     FIX16_B_PTR + 1
        jsr     FIX16_ADD
        rts
+
        cmp     #KEY_HOME
        bne     +

; Scale X decrement        
        lda     #<TRANS_X
        sta     FIX16_A_PTR
        sta     FIX16_RESULT_PTR
        lda     #>TRANS_X
        sta     FIX16_A_PTR + 1
        sta     FIX16_RESULT_PTR + 1

        lda     #<TRANS_DELTA
        sta     FIX16_B_PTR
        lda     #>TRANS_DELTA
        sta     FIX16_B_PTR + 1
        jsr     FIX16_SUB
        rts
+
; NEAR PLANE Inc
        cmp     #KEY_N
        bne     +

        lda     #<NEAR
        sta     FIX16_A_PTR
        sta     FIX16_RESULT_PTR
        lda     #>NEAR
        sta     FIX16_A_PTR + 1
        sta     FIX16_RESULT_PTR + 1

        lda     #<NEAR_DELTA
        sta     FIX16_B_PTR
        lda     #>NEAR_DELTA
        sta     FIX16_B_PTR + 1
        jsr     FIX16_ADD
        rts
+
; NEAR PLANE Dec
        cmp     #KEY_SHIFT_N
        bne     +

        lda     #<NEAR
        sta     FIX16_A_PTR
        sta     FIX16_RESULT_PTR
        lda     #>NEAR
        sta     FIX16_A_PTR + 1
        sta     FIX16_RESULT_PTR + 1

        lda     #<NEAR_DELTA
        sta     FIX16_B_PTR
        lda     #>NEAR_DELTA
        sta     FIX16_B_PTR + 1
        jsr     FIX16_SUB
        rts
+
; FAR PLANE Inc
        cmp     #KEY_F
        bne     +

        lda     #<FAR
        sta     FIX16_A_PTR
        sta     FIX16_RESULT_PTR
        lda     #>FAR
        sta     FIX16_A_PTR + 1
        sta     FIX16_RESULT_PTR + 1

        lda     #<FAR_DELTA
        sta     FIX16_B_PTR
        lda     #>FAR_DELTA
        sta     FIX16_B_PTR + 1
        jsr     FIX16_ADD
        rts
+
; FAR PLANE Dec
        cmp     #KEY_SHIFT_F
        bne     +

        lda     #<FAR
        sta     FIX16_A_PTR
        sta     FIX16_RESULT_PTR
        lda     #>FAR
        sta     FIX16_A_PTR + 1
        sta     FIX16_RESULT_PTR + 1

        lda     #<FAR_DELTA
        sta     FIX16_B_PTR
        lda     #>FAR_DELTA
        sta     FIX16_B_PTR + 1
        jsr     FIX16_SUB
        rts
+
; FOV Inc
        cmp     #KEY_V
        bne     +

        lda     #<FV
        sta     FIX16_A_PTR
        sta     FIX16_RESULT_PTR
        lda     #>FV
        sta     FIX16_A_PTR + 1
        sta     FIX16_RESULT_PTR + 1

        lda     #<FOV_DELTA
        sta     FIX16_B_PTR
        lda     #>FOV_DELTA
        sta     FIX16_B_PTR + 1
        jsr     FIX16_ADD
        rts
+
; FOV Dec
        cmp     #KEY_SHIFT_V
        bne     +

        lda     #<FV
        sta     FIX16_A_PTR
        sta     FIX16_RESULT_PTR
        lda     #>FV
        sta     FIX16_A_PTR + 1
        sta     FIX16_RESULT_PTR + 1

        lda     #<FOV_DELTA
        sta     FIX16_B_PTR
        lda     #>FOV_DELTA
        sta     FIX16_B_PTR + 1
        jsr     FIX16_SUB
        rts
+
; Screen Width Inc
        cmp     #KEY_RIGHTBRACKET
        bne     +

        lda     #<SCWIDTH
        sta     FIX16_A_PTR
        sta     FIX16_RESULT_PTR
        lda     #>SCWIDTH
        sta     FIX16_A_PTR + 1
        sta     FIX16_RESULT_PTR + 1

        lda     #<WIDTH_DELTA
        sta     FIX16_B_PTR
        lda     #>WIDTH_DELTA
        sta     FIX16_B_PTR + 1
        jsr     FIX16_ADD
        rts
+
; Screen Width Dec
        cmp     #KEY_LEFTBRACKET
        bne     +

        lda     #<SCWIDTH
        sta     FIX16_A_PTR
        sta     FIX16_RESULT_PTR
        lda     #>SCWIDTH
        sta     FIX16_A_PTR + 1
        sta     FIX16_RESULT_PTR + 1

        lda     #<WIDTH_DELTA
        sta     FIX16_B_PTR
        lda     #>WIDTH_DELTA
        sta     FIX16_B_PTR + 1
        jsr     FIX16_SUB
        rts
+

; Screen Height Inc
        cmp     #KEY_H
        bne     +

        lda     #<SCHEIGHT
        sta     FIX16_A_PTR
        sta     FIX16_RESULT_PTR
        lda     #>SCHEIGHT
        sta     FIX16_A_PTR + 1
        sta     FIX16_RESULT_PTR + 1

        lda     #<HEIGHT_DELTA
        sta     FIX16_B_PTR
        lda     #>HEIGHT_DELTA
        sta     FIX16_B_PTR + 1
        jsr     FIX16_ADD
        rts
+
; Screen Height Dec
        cmp     #KEY_SHIFT_H
        bne     +

        lda     #<SCHEIGHT
        sta     FIX16_A_PTR
        sta     FIX16_RESULT_PTR
        lda     #>SCHEIGHT
        sta     FIX16_A_PTR + 1
        sta     FIX16_RESULT_PTR + 1

        lda     #<HEIGHT_DELTA
        sta     FIX16_B_PTR
        lda     #>HEIGHT_DELTA
        sta     FIX16_B_PTR + 1
        jsr     FIX16_SUB
        rts
+
        cmp     #KEY_RETURN
        bne     +

        jsr     ResetConfig
+
        cmp     #KEY_C
        bne     +

        jsr     InitializeCubeModel
+
        cmp     #KEY_P
        bne     +

        jsr     InitializePyramidModel
+        
        cmp     #KEY_O
        bne     +

        jsr     InitializeOctahedronModel
+        
        cmp     #KEY_T
        bne     +

        jsr     InitializeTorusModel
+
        rts