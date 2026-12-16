
Cube:
        ;  number of vertices in the cube
        .byte 8

        ;  vertex coordinates (x, y, z)
        .word $0000, $FFFF, $0000, $FFFF, $0000, $FFFF ; -1, -1, -1
        .word $0000, $0001, $0000, $FFFF, $0000, $FFFF ;  1, -1, -1
        .word $0000, $0001, $0000, $0001, $0000, $FFFF ;  1,  1, -1
        .word $0000, $FFFF, $0000, $0001, $0000, $FFFF ; -1,  1, -1

        .word $0000, $FFFF, $0000, $FFFF, $0000, $0001 ; -1, -1,  1
        .word $0000, $0001, $0000, $FFFF, $0000, $0001 ;  1, -1,  1
        .word $0000, $0001, $0000, $0001, $0000, $0001 ;  1,  1,  1
        .word $0000, $FFFF, $0000, $0001, $0000, $0001 ; -1,  1,  1

        .byte 6 ; number of faces in the cube

        .byte 4, 0, 3, 2, 1 ; front face (Z-)
        .byte 4, 4, 5, 6, 7 ; back face (Z+)
        .byte 4, 0, 1, 5, 4 ; bottom face (Y-)
        .byte 4, 2, 3, 7, 6 ; top face (Y+)
        .byte 4, 0, 4, 7, 3 ; left face (X-)
        .byte 4, 1, 2, 6, 5 ; right face (X+)

InitializeCubeModel:
        lda     #<Cube
        sta     MODEL_PTR
        lda     #>Cube
        sta     MODEL_PTR + 1
        rts
