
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

Pyramid:
        ; number of vertices in the pyramid
        .byte 5

        ; vertex coordinates (x, y, z)

        ; Base vertices
        .word $0000, $FFFF, $0000, $FFFF, $0000, $FFFF ; 0: -1, -1, -1
        .word $0000, $0001, $0000, $FFFF, $0000, $FFFF ; 1:  1, -1, -1
        .word $0000, $0001, $0000, $FFFF, $0000, $0001 ; 2:  1, -1,  1
        .word $0000, $FFFF, $0000, $FFFF, $0000, $0001 ; 3: -1, -1,  1

        ; Apex
        .word $0000, $0000, $0000, $0001, $0000, $0000 ; 4:  0,  1,  0

        .byte 5 ; number of faces in the pyramid

        .byte 4, 0, 3, 2, 1 ; base face (Y-)
        .byte 3, 0, 1, 4    ; front face (Z-)
        .byte 3, 1, 2, 4    ; right face (X+)
        .byte 3, 2, 3, 4    ; back face (Z+)
        .byte 3, 3, 0, 4    ; left face (X-)

Octahedron:
        ; Number of vertices
        .byte 6

        ; Vertex 0: top ( 0,  1,  0)
        .word $0000, $0000, $0000, $0001, $0000, $0000

        ; Vertex 1: bottom ( 0, -1,  0)
        .word $0000, $0000, $0000, $FFFF, $0000, $0000

        ; Vertex 2: left (-1,  0,  0)
        .word $0000, $FFFF, $0000, $0000, $0000, $0000

        ; Vertex 3: right ( 1,  0,  0)
        .word $0000, $0001, $0000, $0000, $0000, $0000

        ; Vertex 4: front ( 0,  0, -1)
        .word $0000, $0000, $0000, $0000, $0000, $FFFF

        ; Vertex 5: back ( 0,  0,  1)
        .word $0000, $0000, $0000, $0000, $0000, $0001

        ; Number of faces
        .byte 8

        ; Top four faces
        .byte 3, 0, 4, 3
        .byte 3, 0, 3, 5
        .byte 3, 0, 5, 2
        .byte 3, 0, 2, 4

        ; Bottom four faces
        .byte 3, 1, 3, 4
        .byte 3, 1, 5, 3
        .byte 3, 1, 2, 5
        .byte 3, 1, 4, 2

InitializeCubeModel:
        lda     #<Cube
        sta     MODEL_PTR
        lda     #>Cube
        sta     MODEL_PTR + 1
        rts

InitializePyramidModel:
        lda     #<Pyramid
        sta     MODEL_PTR
        lda     #>Pyramid
        sta     MODEL_PTR + 1
        rts

InitializeOctahedronModel:
        lda #<Octahedron
        sta MODEL_PTR
        lda #>Octahedron
        sta MODEL_PTR+1
        rts
        
