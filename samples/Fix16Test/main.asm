
            .basic_hdr

            jsr     Init        

Loop:
            .ifdef __TEST__
                jsr     Test_PROJECT_VERTICES

                jsr     Test_FIX16_ADD
                jsr     Test_FIX16_SUB
                jsr     Test_FIX16_MUL
                jsr     Test_FIX16_DIV
                jsr     Test_MAT4_MUL
                jsr     Test_VEC3_MAT4_MUL
                jsr     Test_ROTATION_X
                jsr     Test_ROTATION_Y
                jsr     Test_ROTATION_Z
                jsr     Test_CONFIG
                jsr     Test_MODEL
                jsr     Test_FIX16_DIV2
                jsr     Test_FIX16_CMP
            .endif

            inc     Border

            jmp     Loop

GetKey:
            jsr     GETIN
            beq     GetKey
            rts

FIX16_A:      .word   0, 0
FIX16_B:      .word   0, 0
FIX16_C:      .word   0, 0

Init:
            lda     #$36
            sta     1

            jsr     InitConfig
            jsr     InitializeCubeModel

            jsr     CREATE_MODEL_MATRIX
            jsr     TRANSFORM_AND_PROJECT
            rts