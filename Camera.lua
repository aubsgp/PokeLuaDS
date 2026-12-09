local Mirror = require("deps.LuaDS.Mirror").Mirror
local VecFx32 = require("deps.LuaDS.VecFx32").VecFx32
local T = require("deps.LuaDS.Primitives")
local u8, u16, u32, s8, s16, s32, fx32, BOOL, array, matrix, bits, union = T.u8, T.u16, T.u32, T.s8, T.s16, T.s32, T.fx32, T.BOOL, T.array, T.matrix, T.bits, T.union
local ptr = u32
local int = s32

-- https://github.com/pret/pokeplatinum/blob/main/include/camera.h
-- TODO: implement some of the functions from here: https://github.com/pret/pokeplatinum/blob/main/src/camera.c

local CAMERA_PROJECTION_PERSPECTIVE = 0
local CAMERA_PROJECTION_ORTHOGRAPHIC = 1

local CameraAngle = Mirror:struct({
    u16, "x",
    u16, "y",
    u16, "z",
    u16, "padding_06",
})

local CameraLookAt = Mirror:struct({
    VecFx32, "position",
    VecFx32, "target",
    VecFx32, "up",
})

local CameraPerspectiveProjection = Mirror:struct({
    fx32, "sinFovY",
    fx32, "cosFovY",
    fx32, "aspectRatio",
    fx32, "nearClip",
    fx32, "farClip",
})

local CameraPositionHistory = Mirror:struct({ -- Winds up being unused because Camera.history is a pointer to one of these. But we keep it anyway, just in case we wind up making use of it later.
    int, "historySize",
    int, "currentHistoryIndex",
    int, "nextHistoryIndex",
    int, "delay",
    BOOL, "delayReached",
    BOOL, "delayX",
    BOOL, "delayY",
    BOOL, "delayZ",
    ptr, "positions",
})

local Camera = Mirror:struct({
    CameraPerspectiveProjection, "perspective",
    CameraLookAt, "lookAt",
    fx32, "distance",
    CameraAngle, "angle",
    u8, "projection",
    u16, "fovY",
    VecFx32, "prevTargetPos",
    ptr, "targetPos",
    BOOL, "trackTargetX",
    BOOL, "trackTargetY",
    BOOL, "trackTargetZ",
    ptr, "history"
})

return {
    Camera = Camera,
}