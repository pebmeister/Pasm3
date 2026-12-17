Test_FIX16_DIV:
            lda     #<FIX16_DIV_term_a
            sta     FIX16_A_PTR
            lda     #>FIX16_DIV_term_a
            sta     FIX16_A_PTR + 1

            lda     #<FIX16_DIV_term_b
            sta     FIX16_B_PTR
            lda     #>FIX16_DIV_term_b
            sta     FIX16_B_PTR + 1

            lda     #<FIX16_C
            sta     FIX16_RESULT_PTR
            lda     #>FIX16_C
            sta     FIX16_RESULT_PTR + 1

            lda     #<FIX16_DIV_expected
            sta     FIX_EXPECTED_RESULT_PTR
            lda     #>FIX16_DIV_expected
            sta     FIX_EXPECTED_RESULT_PTR + 1

            lda     #<FIX16_DIV
            sta     Test_Fix16_Routine
            lda     #>FIX16_DIV
            sta     Test_Fix16_Routine + 1
            
            lda     #'D'
            sta     Test_Fix16_Name
            lda     #'I'
            sta     Test_Fix16_Name + 1
            lda     #'V'
            sta     Test_Fix16_Name + 2
            
            lda     #NUM_FIX16_DIV_TESTS
            sta     FIX16_NUM_TESTS
            jmp     Test_FIX16

;============================================================================
;
; FIX16_DIV Test Vectors (10 cases, Q16.16 little-endian 32-bit values)
;
; Each entry is 4 bytes (two .word directives: low word, high word).
;
;============================================================================
            NUM_FIX16_DIV_TESTS = 10

FIX16_DIV_term_a:
            .word   $c000, $0003        ; [0] +3.7500  ($0003C000)
            .word   $4000, $fffc        ; [1] -3.7500  ($FFFC4000)
            .word   $8000, $0007        ; [2] +7.5000  ($00078000)
            .word   $8000, $fff8        ; [3] -7.5000  ($FFF88000)
            .word   $8000, $0001        ; [4] +1.5000  ($00018000)
            .word   $8000, $fffb        ; [5] -4.5000  ($FFFB8000)
            .word   $0000, $0000        ; [6]  0.0000  ($00000000)
            .word   $8000, $000c        ; [7] +12.5000 ($000C8000)
            .word   $4000, $fffe        ; [8] -1.7500  ($FFFE4000)
            .word   $6000, $0003        ; [9] +3.3750  ($00036000)

FIX16_DIV_term_b:
            .word   $8000, $0001        ; [0] +1.5000  ($00018000)
            .word   $8000, $fffe        ; [1] -1.5000  ($FFFE8000)
            .word   $8000, $fffd        ; [2] -2.5000  ($FFFD8000)
            .word   $8000, $0002        ; [3] +2.5000  ($00028000)
            .word   $4000, $0000        ; [4] +0.2500  ($00004000)
            .word   $c000, $0000        ; [5] +0.7500  ($0000C000)
            .word   $e000, $fff9        ; [6] -6.1250  ($FFF9E000)
            .word   $0000, $0000        ; [7]  0.0000  ($00000000)
            .word   $0000, $0002        ; [8] +2.0000  ($00020000)
            .word   $c000, $fffd        ; [9] -2.2500  ($FFFDC000)

FIX16_DIV_expected:
            .word   $8000, $0002        ; [0] +2.5000  ($00028000)
            .word   $8000, $0002        ; [1] +2.5000  ($00028000)
            .word   $0000, $fffd        ; [2] -3.0000  ($FFFD0000)
            .word   $0000, $fffd        ; [3] -3.0000  ($FFFD0000)
            .word   $0000, $0006        ; [4] +6.0000  ($00060000)
            .word   $0000, $fffa        ; [5] -6.0000  ($FFFA0000)
            .word   $0000, $0000        ; [6]  0.0000  ($00000000)
            .word   $0000, $0000        ; [7]  0.0000  ($00000000)
            .word   $2000, $ffff        ; [8] -0.8750  ($FFFF2000)
            .word   $8000, $fffe        ; [9] -1.5000  ($FFFE8000)