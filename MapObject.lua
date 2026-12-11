-- https://github.com/pret/pokeplatinum/blob/main/src/map_object.c
-- https://github.com/ravepossum/pokeplatinum/blob/map_obj_gfx/include/overlay005/ov5_021EB1A0.h

local Mirror = require("LuaDS.Mirror").Mirror
local T = require("LuaDS.Primitives")
local u8, u16, u32, s8, s16, s32, fx32, BOOL, array, matrix, bits, union = T.u8, T.u16, T.u32, T.s8, T.s16, T.s32, T.fx32, T.BOOL, T.array, T.matrix, T.bits, T.union
local ptr = u32
local int = s32

local BillboardAnimState = require("PokeLuaDS.Billboard").BillboardAnimState
local VecFx32 = require("VecFx32").VecFx32

local MapObjectGfx = Mirror:struct({
    s16, "animSteps",
    s8, "previousDir",
    s8, "previousAnimState",
    ptr, "billboard",
    BillboardAnimState, "animState"
})

local MagikarpMapObjectGfx = Mirror:struct({
    s8, "previousDir",
    s8, "floppedFrame",
    s8, "flopTimer",
    s8, "previousAnimState",
    ptr, "billboard",
    BillboardAnimState, "animState"
})

local PlayerMapObjectGfx = Mirror:struct({
    s8, "previousDir",
    s8, "animSteps",
    s8, "previousAnimState",
    bits(0), "stoppedRunningOrBiking",
    bits(1, 8), "fishingState",
    ptr, "billboard",
    BillboardAnimState, "animState",
})

local FieldEffectMapObjGfx = Mirror:struct({
    ptr, "animManager",
})

local MespritDistWorldMapObjGfx = Mirror:struct({
    s16, "animSteps",
    s8, "previousDir",
    s8, "previousAnimState",
    ptr, "billboard",
    BillboardAnimState, "animState",
    u32, "alpha",
})

local UnkStruct_ov5_021EC938 = Mirror:struct({
    int, "unk_00",
    fx32, "unk_04",
    ptr, "billboard",
    BillboardAnimState, "unk_0C",
})

local MapObjectManager = Mirror:struct({
    u32, "status",
    int, "maxObjects",
    int, "objectCnt",
    int, "taskBasePriority",
    int, "unk_10",
    ptr, "narc",
    array(108, u8), "unk_18",
    ptr, "unk_120",
    ptr, "mapObj",
    ptr, "fieldSystem"
})

local MapObject = Mirror:struct({
    u32, "status",
    u32, "unk_04",
    u32, "localID",
    u32, "mapHeaderID",
    u32, "graphicsID",
    u32, "movementType",
    u32, "trainerType",
    u32, "flag",
    u32, "script",
    int, "initialDir",
    int, "facingDir",
    int, "movingDir",
    int, "prevFacingDir",
    int, "prevMovingDir",
    array(3, int), "data",
    int, "movementRangeX",
    int, "movementRangeZ",
    int, "xInitial",
    int, "yInitial",
    int, "zInitial",
    int, "x",
    int, "y",
    int, "z",
    VecFx32, "pos",
    VecFx32, "spriteJumpOffset",
    VecFx32, "spritePosOffset",
    VecFx32, "spriteTerrainOffset",
    u32, "unk_A0",
    u32, "movementAction",
    int, "movementStep",
    u16, "currTileBehavior",
    u16, "prevTileBehavior",
    ptr, "task",
    ptr, "mapObjMan",
    ptr, "unk_B8",
    ptr, "unk_BC",
    ptr, "unk_C0",
    ptr, "unk_C4",
    ptr, "unk_C8",
    ptr, "unk_CC",
    ptr, "unk_D0",
    ptr, "unk_D4",
    array(16, u8), "unk_D8",
    array(16, u8), "unk_E8",
    array(16, u8), "movementData",
    union({
        {0x00, MapObjectGfx}, "mog",
        {0x00, MagikarpMapObjectGfx}, "magikarpMOG",
        {0x00, PlayerMapObjectGfx}, "playerMOG",
        {0x00, FieldEffectMapObjGfx}, "fieldEffectMOG",
        {0x00, MespritDistWorldMapObjGfx}, "mespiritMOG",
        {0x00, UnkStruct_ov5_021EC938}, "unkMOG",
    })
})

return {
    MapObjectManager = MapObjectManager,
    MapObject = MapObject,
}