
    .basic_hdr
    ;jsr     Test_FIX16_ADD
    ;jsr     GetKey
    ;jsr     Test_FIX16_SUB
    ;jsr     GetKey
    jsr     Test_FIX16_MUL
    rts

    .inc "test.asm"
    .inc "Fix16.asm"
    .inc "Fix16AddTest.asm"
    .inc "Fix16SubTest.asm"
    .inc "Fix16MulTest.asm"
    