local Mirror = require("deps.LuaDS.Mirror").Mirror
local T = require("deps.LuaDS.Primitives")
local u8, u16, u32, s8, s16, s32, fx32, BOOL, array, matrix, bits, union = T.u8, T.u16, T.u32, T.s8, T.s16, T.s32, T.fx32, T.BOOL, T.array, T.matrix, T.bits, T.union
local ptr = u32
local int = s32

local EasyChatSentence = Mirror:struct({
    u16, "type",
    u16, "id",
    array(2, u16), "words",
})

local MailIconData = Mirror:struct({
    union({
        u16, "asValue",
        bits(0, 12), "spriteIndex",
        bits(12, 16), "palIndex"
    })
})

local Mail = Mirror:struct({
    u32, "trainerId",
    u8, "trainerGender",
    u8, "language",
    u8, "gameVersion",
    u8, "mailType",
    array(8, u16), "trainerName",
    array(3, MailIconData), "iconData",
    u16, "platExclusiveFormIcons",
    array(3, EasyChatSentence), "sentences",
})

return {
    Mail = Mail,
}