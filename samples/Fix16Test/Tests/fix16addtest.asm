; Written by Paul Baxter

Test_FIX16_ADD:

            lda     #<FIX16_ADD_term_a
            sta     FIX16_A_PTR
            lda     #>FIX16_ADD_term_a
            sta     FIX16_A_PTR + 1

            lda     #<FIX16_ADD_term_b
            sta     FIX16_B_PTR
            lda     #>FIX16_ADD_term_b
            sta     FIX16_B_PTR + 1

            lda     #<FIX16_C
            sta     FIX16_RESULT_PTR
            lda     #>FIX16_C
            sta     FIX16_RESULT_PTR + 1

            lda     #<FIX16_ADD_expected
            sta     FIX_EXPECTED_RESULT_PTR
            lda     #>FIX16_ADD_expected
            sta     FIX_EXPECTED_RESULT_PTR + 1

            lda     #<FIX16_ADD
            sta     Test_Fix16_Routine
            lda     #>FIX16_ADD
            sta     Test_Fix16_Routine + 1
            
            lda     #'A'
            sta     Test_Fix16_Name
            lda     #'D'
            sta     Test_Fix16_Name + 1
            sta     Test_Fix16_Name + 2
            
            lda     #NUM_FIX16_ADD_TESTS
            sta     FIX16_NUM_TESTS
            jmp     Test_FIX16
                       

;============================================================================
;
;FIX16_ADD Test Vectors (10 cases, Q16.16 little-endian 32-bit values)
;
; Each entry is 4 bytes (two .word directives: low word, high word).
;
;============================================================================:
            NUM_FIX16_ADD_TESTS = 10
FIX16_ADD_term_a:
            .word   $8000, $0001        ; [0] +1.5000  ($00018000)
            .word   $8000, $fffe        ; [1] -1.5000  ($FFFE8000)
            .word   $8000, $0003        ; [2] +3.5000  ($00038000)
            .word   $8000, $fffc        ; [3] -3.5000  ($FFFC8000)
            .word   $8000, $0002        ; [4] +2.5000  ($00028000)
            .word   $4000, $fffb        ; [5] -4.7500  ($FFFB4000)
            .word   $0000, $0000        ; [6]  0.0000  ($00000000)
            .word   $8000, $000c        ; [7] +12.5000 ($000C8000)
            .word   $c000, $fff5        ; [8] -10.2500 ($FFF5C000)
            .word   $2000, $0007        ; [9] +7.1250  ($00072000)

FIX16_ADD_term_b:
            .word   $4000, $0002        ; [0] +2.2500  ($00024000)
            .word   $c000, $fffd        ; [1] -2.2500  ($FFFDC000)
            .word   $c000, $fffe        ; [2] -1.2500  ($FFFEC000)
            .word   $4000, $0001        ; [3] +1.2500  ($00014000)
            .word   $8000, $fffd        ; [4] -2.5000  ($FFFD8000)
            .word   $c000, $0004        ; [5] +4.7500  ($0004C000)
            .word   $e000, $fff9        ; [6] -6.1250  ($FFF9E000)
            .word   $0000, $0000        ; [7]  0.0000  ($00000000)
            .word   $4000, $ffff        ; [8] -0.7500  ($FFFF4000)
            .word   $6000, $fffc        ; [9] -3.6250  ($FFFC6000)

FIX16_ADD_expected:
            .word   $c000, $0003        ; [0] +3.7500  ($0003C000)
            .word   $4000, $fffc        ; [1] -3.7500  ($FFFC4000)
            .word   $4000, $0002        ; [2] +2.2500  ($00024000)
            .word   $c000, $fffd        ; [3] -2.2500  ($FFFDC000)
            .word   $0000, $0000        ; [4]  0.0000  ($00000000)
            .word   $0000, $0000        ; [5]  0.0000  ($00000000)
            .word   $e000, $fff9        ; [6] -6.1250  ($FFF9E000)
            .word   $8000, $000c        ; [7] +12.5000 ($000C8000)
            .word   $0000, $fff5        ; [8] -11.0000 ($FFF50000)
            .word   $8000, $0003        ; [9] +3.5000  ($00038000)

