
CREATE_TRANSFORM_MATRIX:
            jsr     BUILD_ROTATION_MATRIX
            jsr     BUILD_SCALE_MATRIX
            jsr     BUILD_TRANSLATION
            rts

;//============================================================================
;// CREATE_TRANSFORM_MATRIX
;//
;// Rotation order:
;//   Rz * Ry * Rx
;//
;// Complete transform:
;//   Translation * Rotation * Scale
;//
;// A vertex therefore experiences:
;//   Scale -> X rotation -> Y rotation -> Z rotation -> Translation
;//============================================================================
;
;static Matrix4 CREATE_TRANSFORM_MATRIX(
;    const TransformConfig& config)
;{
;    const Matrix4 ROT_X = ROTATION_X(config.rx);
;    const Matrix4 ROT_Y = ROTATION_Y(config.ry);
;    const Matrix4 ROT_Z = ROTATION_Z(config.rz);
;
;    const Matrix4 ROT_YX = MAT4_MUL(ROT_Y, ROT_X);
;    const Matrix4 ROTATION = MAT4_MUL(ROT_Z, ROT_YX);
;
;    const Matrix4 SCALE = CREATE_SCALE_MATRIX(
;        config.sx,
;        config.sy,
;        config.sz);
;
;    const Matrix4 TRANSLATION = CREATE_TRANSLATION_MATRIX(
;        config.tx,
;        config.ty,
;        config.tz);
;
;    const Matrix4 ROT_SCALE = MAT4_MUL(ROTATION, SCALE);
;
;    return MAT4_MUL(TRANSLATION, ROT_SCALE);
;}
