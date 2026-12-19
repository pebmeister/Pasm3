;============================================================================
; ROTATION_Z TEST
;============================================================================

NUM_ROT_Z_TESTS = 4

Test_ROTATION_Z:
            jsr     Display_ROTATION_Z_PG

            lda     #0
            sta     ROT_Z_TEST_NUM

            ; Point to the first expected matrix
            lda     #<ROT_Z_TEST_EXPECTED
            sta     MAT4_EXP_PTR
            lda     #>ROT_Z_TEST_EXPECTED
            sta     MAT4_EXP_PTR + 1

@Test_ROT_Z_LOOP

            ; Set the angle for this test
            ldx     ROT_Z_TEST_NUM
            lda     ROT_Z_TEST_ANGLES,x
            sta     ROT_Z_ANGLE

            ; Build the rotation matrix
            jsr     ROTATION_Z

            ;------------------------------------
            ; Compare all 64 bytes
            ;------------------------------------
            ldy     #0

@CheckLoop
            lda     ROT_Z_MATRIX,y
            cmp     (MAT4_EXP_PTR),y
            bne     @Fail

            iny
            cpy     #64
            bne     @CheckLoop

            ;------------------------------------
            ; PASS
            ;------------------------------------
            lda     #KEY_GREEN
            sta     ROT_Z_TEST_RESULT
            lda     #'P'
            sta     ROT_Z_TEST_RESULT + 1
            jmp     @Case_Done

@Fail
            ;------------------------------------
            ; FAIL
            ;------------------------------------
            lda     KEY_RED
            sta     ROT_Z_TEST_RESULT
            lda     #'F'
            sta     ROT_Z_TEST_RESULT + 1

@Case_Done
            jsr     Display_ROTATION_Z_Case

            inc     ROT_Z_TEST_NUM
            lda     ROT_Z_TEST_NUM
            cmp     #NUM_ROT_Z_TESTS
            beq     @Exit

            ; Advance expected matrix pointer by 64 bytes
            clc
            lda     MAT4_EXP_PTR
            adc     #64
            sta     MAT4_EXP_PTR
            bcc     @NextTest
            inc     MAT4_EXP_PTR + 1

@NextTest
            jmp     @Test_ROT_Z_LOOP

@Exit
            jsr     GetKey
            rts

;============================================================================
; ROTATION_Z TEST DATA
;============================================================================

ROT_Z_TEST_NUM:
            .byte   0

ROT_Z_TEST_ANGLES:
            .byte   0, 64, 128, 192

;============================================================================
; EXPECTED MATRICES
;============================================================================

ROT_Z_TEST_EXPECTED:

;------------------------------------
; [0] Angle = 0
;------------------------------------
            .word   $0000, $0001,  $0000, $0000,  $0000, $0000,  $0000, $0000
            .word   $0000, $0000,  $0000, $0001,  $0000, $0000,  $0000, $0000
            .word   $0000, $0000,  $0000, $0000,  $0000, $0001,  $0000, $0000
            .word   $0000, $0000,  $0000, $0000,  $0000, $0000,  $0000, $0001

;------------------------------------
; [1] Angle = 64 (90 degrees)
;------------------------------------
            .word   $0000, $0000,  $0000, $FFFF,  $0000, $0000,  $0000, $0000
            .word   $0000, $0001,  $0000, $0000,  $0000, $0000,  $0000, $0000
            .word   $0000, $0000,  $0000, $0000,  $0000, $0001,  $0000, $0000
            .word   $0000, $0000,  $0000, $0000,  $0000, $0000,  $0000, $0001

;------------------------------------
; [2] Angle = 128 (180 degrees)
;------------------------------------
            .word   $0000, $FFFF,  $0000, $0000,  $0000, $0000,  $0000, $0000
            .word   $0000, $0000,  $0000, $FFFF,  $0000, $0000,  $0000, $0000
            .word   $0000, $0000,  $0000, $0000,  $0000, $0001,  $0000, $0000
            .word   $0000, $0000,  $0000, $0000,  $0000, $0000,  $0000, $0001

;------------------------------------
; [3] Angle = 192 (270 degrees)
;------------------------------------
            .word   $0000, $0000,  $0000, $0001,  $0000, $0000,  $0000, $0000
            .word   $0000, $FFFF,  $0000, $0000,  $0000, $0000,  $0000, $0000
            .word   $0000, $0000,  $0000, $0000,  $0000, $0001,  $0000, $0000
            .word   $0000, $0000,  $0000, $0000,  $0000, $0000,  $0000, $0001

;============================================================================
; ROTATION_Z DISPLAY
;============================================================================

Display_ROTATION_Z_PG:
            lda     #<ROTATION_Z_TEST_PG
            sta     TXPTR
            lda     #>ROTATION_Z_TEST_PG
            sta     TXPTR+1
            jsr     DisplayPage
            rts

Display_ROTATION_Z_Case:
            lda     #<ROTATION_Z_CASE_PG
            sta     TXPTR
            lda     #>ROTATION_Z_CASE_PG
            sta     TXPTR+1
            jsr     DisplayPage
            rts

;============================================================================
; DISPLAY PAGES
;============================================================================

ROTATION_Z_TEST_PG:
            .byte   BRD_C, COLOR_GREEN
            .byte   SCR_C, COLOR_BLUE
            .byte   CLS
            .byte   STRING, KEY_YELLOW, KEY_REVERSE_ON
            .byte   "ROTATION Z TEST"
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

ROTATION_Z_CASE_PG:
            .byte   NEXTROW
            .byte   STRING, KEY_YELLOW, "ROTATION Z RESULT ", 0
            .byte   NEXTROW
            .byte   STRING, KEY_WHITE, "TEST:   ", 0
            .byte   INT8
            .word   ROT_Z_TEST_NUM

            .byte   NEXTROW
            .byte   STRING, KEY_WHITE, "ANGLE:  ", 0
            .byte   INT8
            .word   ROT_Z_ANGLE

            .byte   NEXTROW
            .byte   STRING, KEY_WHITE, "RESULT: ", 0
            .byte   STRING

ROT_Z_TEST_RESULT:
            .byte   KEY_GREEN, ' ', 0

            .byte   ENDPAGE