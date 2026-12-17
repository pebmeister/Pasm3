Test_FIX16_SUB:            
            lda     #<FIX16_SUB_term_a
            sta     FIX16_A_PTR
            lda     #>FIX16_SUB_term_a
            sta     FIX16_A_PTR + 1

            lda     #<FIX16_SUB_term_b
            sta     FIX16_B_PTR
            lda     #>FIX16_SUB_term_b
            sta     FIX16_B_PTR + 1

            lda     #<FIX16_C
            sta     FIX16_RESULT_PTR
            lda     #>FIX16_C
            sta     FIX16_RESULT_PTR + 1

            lda     #<FIX16_SUB_expected
            sta     FIX_EXPECTED_RESULT_PTR
            lda     #>FIX16_SUB_expected
            sta     FIX_EXPECTED_RESULT_PTR + 1

            lda     #<FIX16_SUB
            sta     Test_Fix16_Routine
            lda     #>FIX16_SUB
            sta     Test_Fix16_Routine + 1
            
            lda     #'S'
            sta     Test_Fix16_Name
            lda     #'U'
            sta     Test_Fix16_Name + 1
            lda     #'B'
            sta     Test_Fix16_Name + 2
            
            lda     #NUM_FIX16_SUB_TESTS
            sta     FIX16_NUM_TESTS
            jmp     Test_FIX16

;============================================================================
;
;FIX16_SUB Test Vectors (10 cases, Q16.16 little-endian 32-bit values)
;
; Each entry is 4 bytes (two .word directives: low word, high word).
;
;============================================================================:
            NUM_FIX16_SUB_TESTS = 10

FIX16_SUB_term_a:
            .word   $8000, $0005        ; [0] +5.5000  ($00058000)
            .word   $4000, $0002        ; [1] +2.2500  ($00024000)
            .word   $8000, $fffe        ; [2] -1.5000  ($FFFE8000)
            .word   $8000, $fffc        ; [3] -3.5000  ($FFFC8000)
            .word   $8000, $0003        ; [4] +3.5000  ($00038000)
            .word   $8000, $fffc        ; [5] -3.5000  ($FFFC8000)
            .word   $8000, $0004        ; [6] +4.5000  ($00048000)
            .word   $e000, $fff9        ; [7] -6.1250  ($FFF9E000)
            .word   $0000, $0000        ; [8]  0.0000  ($00000000)
            .word   $4000, $fff7        ; [9] -8.7500  ($FFF74000)

FIX16_SUB_term_b:
            .word   $4000, $0002        ; [0] +2.2500  ($00024000)
            .word   $8000, $0005        ; [1] +5.5000  ($00058000)
            .word   $c000, $fffd        ; [2] -2.2500  ($FFFDC000)
            .word   $c000, $fffe        ; [3] -1.2500  ($FFFEC000)
            .word   $c000, $fffe        ; [4] -1.2500  ($FFFEC000)
            .word   $4000, $0001        ; [5] +1.2500  ($00014000)
            .word   $8000, $0004        ; [6] +4.5000  ($00048000)
            .word   $e000, $fff9        ; [7] -6.1250  ($FFF9E000)
            .word   $8000, $fffd        ; [8] -2.5000  ($FFFD8000)
            .word   $0000, $0000        ; [9]  0.0000  ($00000000)

FIX16_SUB_expected:
            .word   $4000, $0003        ; [0] +3.2500  ($00034000)
            .word   $c000, $fffc        ; [1] -3.2500  ($FFFCC000)
            .word   $c000, $0000        ; [2] +0.7500  ($0000C000)
            .word   $c000, $fffd        ; [3] -2.2500  ($FFFDC000)
            .word   $c000, $0004        ; [4] +4.7500  ($0004C000)
            .word   $4000, $fffb        ; [5] -4.7500  ($FFFB4000)
            .word   $0000, $0000        ; [6]  0.0000  ($00000000)
            .word   $0000, $0000        ; [7]  0.0000  ($00000000)
            .word   $8000, $0002        ; [8] +2.5000  ($00028000)
            .word   $4000, $fff7        ; [9] -8.7500  ($FFF74000)
