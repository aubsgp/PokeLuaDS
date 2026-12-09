-- https://github.com/pret/pokeplatinum/blob/main/include/savedata.h

local Mirror = require("deps.LuaDS.Mirror").Mirror
local T = require("deps.LuaDS.Primitives")
local u8, u16, u32, s8, s16, s32, fx32, BOOL, array, matrix, bits, union = T.u8, T.u16, T.u32, T.s8, T.s16, T.s32, T.fx32, T.BOOL, T.array, T.matrix, T.bits, T.union
local ptr = u32
local int = s32

local BoxPokemon = require("deps.PokeLuaDS.Pokemon").BoxPokemon

local SaveBlockFooter = Mirror:struct({
    u32, "saveCounter",
    u32, "blockCounter",
    u32, "size",
    u32, "signature",
    u8, "saveBlockID",
    u16, "checksum",
})

local SaveBlockInfo = Mirror:struct({
    u8, "saveBlockID",
    u8, "sectorStartPos",
    u8, "sectorsInUse",
    u32, "offset",
    u32, "size",
})

local SavePageInfo = Mirror:struct({
    int, "pageID",
    u32, "size",
    u32, "location",
    u16, "checksum",
    u16, "blockID",
})

local SaveDataBody = Mirror:struct({
    array(0x1000 * 32, u8), "data",
})

local SaveDataState = Mirror:struct({
    BOOL, "fullSaveMode",
    int, "startBlock",
    int, "currentBlock",
    int, "endBlock",
    u32, "lockID",
    int, "mainSequence",
    u32, "globalCounterBakcup",
    array(2, u32), "blockCounterBackup",
    BOOL, "locked",
})

local SaveData = Mirror:struct({
    BOOL, "backupExists",
    BOOL, "dataExists",
    BOOL, "isNewGameData",
    BOOL, "fullSaveRequired",
    u32, "loadCheckStatus",
    SaveDataBody, "body",
    u32, "globalCounter",
    array(2, u32), "blockCounters",
    array(2, u8), "blockOffsets",
    array(38, SavePageInfo), "pageInfo",
    array(2, SaveBlockInfo), "blockInfo",
    SaveDataState, "state",
    int, "sectorSwitch",
    u32, "sectorCounter",
})

-- https://github.com/pret/pokeplatinum/blob/main/include/pc_boxes.h
local PCBoxes = Mirror:struct({
    u32, "currentBoxID",
    array(18, array(30, BoxPokemon)), "boxMons",
    array(18, array(20, u16)),        "names",
    array(18, u8),                    "wallpapers",
    u8, "unlockedWallpapers",
})

return {
    PCBoxes = PCBoxes,
    SaveData = SaveData,
}