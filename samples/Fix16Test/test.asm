
    .inc "main.asm"

    .inc "Config.asm"
    .inc "Fix16.asm"
    .inc "Keys.asm"
    .inc "Mat4.asm"
    .inc "mem.asm"
    .inc "model.asm"
    .inc "page.asm"
    .inc "Print.asm"
    .inc "rot.asm"
    .inc "sin.asm"
    .inc "trig.asm"
    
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
        .inc "TestConfig.asm"
        .inc "TestModel.asm"
    .endif
