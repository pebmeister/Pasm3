
;============================================================================
; ROTATION_Y TEST
;============================================================================

NUM_ROT_Y_TESTS = 4

Test_ROTATION_Y:
            jsr     Display_ROTATION_Y_PG

            lda     #0
            sta     ROT_Y_TEST_NUM

            ; Point to the first expected matrix
            lda     #<ROT_Y_TEST_EXPECTED
            sta     MAT4_EXP_PTR
            lda     #>ROT_Y_TEST_EXPECTED
            sta     MAT4_EXP_PTR + 1

@Test_ROT_Y_LOOP

            ; Set the angle for this test
            ldx     ROT_Y_TEST_NUM
            lda     ROT_Y_TEST_ANGLES,x
            sta     ROT_Y_ANGLE

            ; Build the rotation matrix
            jsr     ROTATION_Y

            ;------------------------------------
            ; Compare all 64 bytes
            ;------------------------------------
            ldy     #0

@CheckLoop
            lda     ROT_Y_MATRIX,y
            cmp     (MAT4_EXP_PTR),y
            bne     @Fail

            iny
            cpy     #64
            bne     @CheckLoop

            ;------------------------------------
            ; PASS
            ;------------------------------------
            lda     #KEY_GREEN
            sta     ROT_Y_TEST_RESULT
            lda     #'P'
            sta     ROT_Y_TEST_RESULT + 1
            jmp     @Case_Done

@Fail
            ;------------------------------------
            ; FAIL
            ;------------------------------------
            lda     KEY_RED
            sta     ROT_Y_TEST_RESULT
            lda     #'F'
            sta     ROT_Y_TEST_RESULT + 1

@Case_Done
            jsr     Display_ROTATION_Y_Case

            inc     ROT_Y_TEST_NUM
            lda     ROT_Y_TEST_NUM
            cmp     #NUM_ROT_Y_TESTS
            beq     @Exit

            ; Advance expected matrix pointer by 64 bytes
            clc
            lda     MAT4_EXP_PTR
            adc     #64
            sta     MAT4_EXP_PTR
            bcc     @NextTest
            inc     MAT4_EXP_PTR + 1

@NextTest
            jmp     @Test_ROT_Y_LOOP

@Exit
            jsr     GetKey
            rts


;============================================================================
; DISPLAY
;============================================================================

Display_ROTATION_Y_PG:
            lda     #<ROTATION_Y_TEST_PG
            sta     TXPTR
            lda     #>ROTATION_Y_TEST_PG
            sta     TXPTR + 1
            jsr     DisplayPage
            rts

Display_ROTATION_Y_Case:
            lda     #<ROTATION_Y_CASE_PG
            sta     TXPTR
            lda     #>ROTATION_Y_CASE_PG
            sta     TXPTR + 1
            jsr     DisplayPage

            rts

;============================================================================
; TEST DATA
;============================================================================

ROT_Y_TEST_NUM:
            .byte   0

ROT_Y_TEST_ANGLES:
            .byte   0, 64, 128, 192


;============================================================================
; EXPECTED MATRICES
;
; Signed 16.16, row-major, little-endian.
; Each matrix is 64 bytes.
;============================================================================

ROT_Y_TEST_EXPECTED:

;------------------------------------
; [0] 0 degrees
;
;  1  0  0  0
;  0  1  0  0
;  0  0  1  0
;  0  0  0  1
;------------------------------------

            .word   $0000,$0001
            .word   $0000,$0000
            .word   $0000,$0000
            .word   $0000,$0000

            .word   $0000,$0000
            .word   $0000,$0001
            .word   $0000,$0000
            .word   $0000,$0000

            .word   $0000,$0000
            .word   $0000,$0000
            .word   $0000,$0001
            .word   $0000,$0000

            .word   $0000,$0000
            .word   $0000,$0000
            .word   $0000,$0000
            .word   $0000,$0001

;------------------------------------
; [1] 90 degrees
;
;  0  0  1  0
;  0  1  0  0
; -1  0  0  0
;  0  0  0  1
;------------------------------------

            .word   $0000,$0000
            .word   $0000,$0000
            .word   $0000,$0001
            .word   $0000,$0000

            .word   $0000,$0000
            .word   $0000,$0001
            .word   $0000,$0000
            .word   $0000,$0000

            .word   $0000,$ffff
            .word   $0000,$0000
            .word   $0000,$0000
            .word   $0000,$0000

            .word   $0000,$0000
            .word   $0000,$0000
            .word   $0000,$0000
            .word   $0000,$0001


;------------------------------------
; [2] 180 degrees
;
; -1  0  0  0
;  0  1  0  0
;  0  0 -1  0
;  0  0  0  1
;------------------------------------

            .word   $0000,$ffff
            .word   $0000,$0000
            .word   $0000,$0000
            .word   $0000,$0000

            .word   $0000,$0000
            .word   $0000,$0001
            .word   $0000,$0000
            .word   $0000,$0000

            .word   $0000,$0000
            .word   $0000,$0000
            .word   $0000,$ffff
            .word   $0000,$0000

            .word   $0000,$0000
            .word   $0000,$0000
            .word   $0000,$0000
            .word   $0000,$0001

;------------------------------------
; [3] 270 degrees
;
;  0  0 -1  0
;  0  1  0  0
;  1  0  0  0
;  0  0  0  1
;------------------------------------

            .word   $0000,$0000
            .word   $0000,$0000
            .word   $0000,$ffff
            .word   $0000,$0000

            .word   $0000,$0000
            .word   $0000,$0001
            .word   $0000,$0000
            .word   $0000,$0000

            .word   $0000,$0001
            .word   $0000,$0000
            .word   $0000,$0000
            .word   $0000,$0000

            .word   $0000,$0000
            .word   $0000,$0000
            .word   $0000,$0000
            .word   $0000,$0001

;============================================================================
; DISPLAY PAGES
;============================================================================

ROTATION_Y_TEST_PG:
            .byte   BRD_C, COLOR_GREEN
            .byte   SCR_C, COLOR_BLUE
            .byte   CLS
            .byte   STRING, KEY_YELLOW, KEY_REVERSE_ON
            .byte   "ROTATION Y TEST"
            .byte   KEY_REVERSE_OFF, 0
            .byte   NEXTROW
            .byte   STRING, KEY_WHITE, "0   =   0 DEGREES", 0
            .byte   NEXTROW
            .byte   STRING, KEY_WHITE, "64  =  90 DEGREES", 0
            .byte   NEXTROW
            .byte   STRING, KEY_WHITE, "128 = 180 DEGREES", 0
            .byte   NEXTROW
            .byte   STRING, KEY_WHITE, "192 = 270 DEGREES", 0
            .byte   NEXTROW
            .byte   ENDPAGE

ROTATION_Y_CASE_PG:
            .byte   NEXTROW
            .byte   STRING, KEY_YELLOW, "ROTATION Y RESULT ", 0
            .byte   NEXTROW
            .byte   STRING, KEY_WHITE, "TEST:   ", 0
            .byte   INT8
            .word   ROT_Y_TEST_NUM

            .byte   NEXTROW
            .byte   STRING, KEY_WHITE, "ANGLE:  ", 0
            .byte   INT8
            .word   ROT_Y_ANGLE

            .byte   NEXTROW
            .byte   STRING, KEY_WHITE, "RESULT: ", 0
            .byte   STRING
ROT_Y_TEST_RESULT:
            .byte   KEY_GREEN, ' ', 0

            .byte   ENDPAGE
