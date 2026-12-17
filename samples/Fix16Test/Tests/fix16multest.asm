Test_FIX16_MUL:
            lda     #<FIX16_MUL_term_a
            sta     FIX16_A_PTR
            lda     #>FIX16_MUL_term_a
            sta     FIX16_A_PTR + 1

            lda     #<FIX16_MUL_term_b
            sta     FIX16_B_PTR
            lda     #>FIX16_MUL_term_b
            sta     FIX16_B_PTR + 1

            lda     #<FIX16_C
            sta     FIX16_RESULT_PTR
            lda     #>FIX16_C
            sta     FIX16_RESULT_PTR + 1

            lda     #<FIX16_MUL_expected
            sta     FIX_EXPECTED_RESULT_PTR
            lda     #>FIX16_MUL_expected
            sta     FIX_EXPECTED_RESULT_PTR + 1

            lda     #<FIX16_MUL
            sta     Test_Fix16_Routine
            lda     #>FIX16_MUL
            sta     Test_Fix16_Routine + 1
            
            lda     #'M'
            sta     Test_Fix16_Name
            lda     #'U'
            sta     Test_Fix16_Name + 1
            lda     #'L'
            sta     Test_Fix16_Name + 2
            
            lda     #NUM_FIX16_MUL_TESTS
            sta     FIX16_NUM_TESTS
            jmp     Test_FIX16

;============================================================================
;
; FIX16_MUL Test Vectors (10 cases, Q16.16 little-endian 32-bit values)
;
; Each entry is 4 bytes (two .word directives: low word, high word).
;
;============================================================================
            NUM_FIX16_MUL_TESTS = 10

FIX16_MUL_term_a:
            .word   $8000, $0001        ; [0] +1.5000  ($00018000)
            .word   $8000, $fffe        ; [1] -1.5000  ($FFFE8000)
            .word   $8000, $0003        ; [2] +3.5000  ($00038000)
            .word   $8000, $fffc        ; [3] -3.5000  ($FFFC8000)
            .word   $8000, $0002        ; [4] +2.5000  ($00028000)
            .word   $4000, $fffb        ; [5] -4.7500  ($FFFB4000)
            .word   $0000, $0000        ; [6]  0.0000  ($00000000)
            .word   $8000, $000c        ; [7] +12.5000 ($000C8000)
            .word   $c000, $ffff        ; [8] -0.2500  ($FFFFC000)
            .word   $4000, $0000        ; [9] +0.2500  ($00004000)

FIX16_MUL_term_b:
            .word   $4000, $0002        ; [0] +2.2500  ($00024000) -> +3.3750  ($00036000)
            .word   $c000, $fffd        ; [1] -2.2500  ($FFFDC000) -> +3.3750  ($00036000)
            .word   $c000, $fffe        ; [2] -1.2500  ($FFFEC000) -> -4.3750  ($FFFB4000)
            .word   $4000, $0001        ; [3] +1.2500  ($00014000) -> -4.3750  ($FFFB4000)
            .word   $8000, $fffd        ; [4] -2.5000  ($FFFD8000) -> -6.2500  ($FFF98000)
            .word   $c000, $0000        ; [5] +0.7500  ($0000C000) -> -3.5625  ($FFFC7000)
            .word   $e000, $fff9        ; [6] -6.1250  ($FFF9E000) ->  0.0000  ($00000000)
            .word   $0000, $0000        ; [7]  0.0000  ($00000000) ->  0.0000  ($00000000)
            .word   $0000, $0004        ; [8] +4.0000  ($00040000) -> -1.0000  ($FFFF0000)
            .word   $0000, $fffe        ; [9] -2.0000  ($FFFE0000) -> -0.5000  ($FFFF8000)

FIX16_MUL_expected:
            .word   $6000, $0003        ; [0] +3.3750  ($00036000)
            .word   $6000, $0003        ; [1] +3.3750  ($00036000)
            .word   $a000, $fffb        ; [2] -4.3750  ($FFFBA000)
            .word   $a000, $fffb        ; [3] -4.3750  ($FFFBA000)
            .word   $c000, $fff9        ; [4] -6.2500  ($FFF9C000)
            .word   $7000, $fffc        ; [5] -3.5625  ($FFFC7000)
            .word   $0000, $0000        ; [6]  0.0000  ($00000000)
            .word   $0000, $0000        ; [7]  0.0000  ($00000000)
            .word   $0000, $ffff        ; [8] -1.0000  ($FFFF0000)
            .word   $8000, $ffff        ; [9] -0.5000  ($FFFF8000)
           