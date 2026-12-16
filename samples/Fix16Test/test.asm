    .inc "main.asm"

    .inc "Keys.asm"
    .inc "Fix16.asm"
    .inc "Mat4.asm"
    .inc "rot.asm"
    .inc "trig.asm"
    .inc "sin.asm"
    .inc "page.asm"
    .inc "Print.asm"
    .inc "mem.asm"

    .ifdef __TEST__
        .inc "Fix16Test.asm"
        .inc "Fix16AddTest.asm"
        .inc "Fix16SubTest.asm"
        .inc "Fix16MulTest.asm"
        .inc "Fix16DivTest.asm"
        .inc "Mat4MulTest.asm"
        .inc "Vec3Mat4Test.asm"
        .inc "RotXTest.asm"
        .inc "RotYTest.asm"
        .inc "RotZTest.asm"
    .endif
