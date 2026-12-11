-- Billboards are, somewhat simplifying, the 3d objects which are generated from 2d objects, angled towards the camera. 
-- The game generates one for each map object (which represent trainers, cut trees, etc), and the billboards are what actually gets fed into the graphics pipeline. 
-- They are tracked via linked list format. The size of a single billboard is 0xC4 (=196) bytes.
-- https://github.com/pret/pokeplatinum/blob/main/include/billboard.h
-- https://github.com/ntrtwl/NitroSystem/blob/main/include/nnsys/g3d/kernel.h

local Data = require("LuaDS.Data").Data
local MemNode = require("LuaDS.MemNode").MemNode
local Mirror = require("LuaDS.Mirror").Mirror
local NNSG3dRenderObj = require("LuaDS.NitroSystem").NNSG3dRenderObj
local VecFx32 = require("LuaDS.VecFx32").VecFx32
local T = require("LuaDS.Primitives")
local u8, u16, u32, s8, s16, s32, fx32, BOOL, array, matrix, bits, union = T.u8, T.u16, T.u32, T.s8, T.s16, T.s32, T.fx32, T.BOOL, T.array, T.matrix, T.bits, T.union
local ptr = u32
local int = s32


local BillboardGfxSequence = Mirror:struct({
    ptr, "startFrame",
    ptr, "textureIdx",
    ptr, "plttIdx",
    u32, "seqCount",
})

local BillboardAnimState = Mirror:struct({
    u16, "draw",
    u16, "animNum",
    fx32, "frameNum",
})

local Billboard = Mirror:struct({
    VecFx32, "pos",
    VecFx32, "scale",
    ptr, "rotMatrix",
    ptr, "callbackParam",
    ptr, "callback",
    u8, "draw",
    ptr, "list",
    ptr, "anims",
    NNSG3dRenderObj, "renderObj",
    ptr, "modelSet",
    ptr, "model",
    ptr, "texture",
    ptr, "animTexture",
    u32, "texKey",
    u32, "tex4x4Key",
    u32, "plttKey",
    BillboardGfxSequence, "gfxSequence",
    ptr, "vramTransfer",
    union({
        {0x00, BillboardAnimState}, "animState",

        {0x00, u16}, "draw",
        {0x02, u16}, "animNum",
        {0x04, fx32}, "frameNum",
    }),
    ptr, "next",
    ptr, "prev",
})
Billboard.cache = {}

local BillboardList = Mirror:struct({
    u8, "active",
    u8, "draw",
    u8, "unused",
    u8, "redraw",
    ptr, "billboards",
    int, "capacity",
    Billboard, "sentinelData",
    ptr, "freeBillboards",
    int, "freeBillboardHead",
    ptr, "allocator",
    ptr, "BillboardListVRAMTransfer",
})

local function get_next_or_prev(billboard, which) -- Intentionally not attached to Billboard so it can be "private"
    local memnode = billboard:node_of(which)
    local addr = billboard[which]
    if memnode then
        memnode = memnode:follow()
        addr = memnode:get_address()
        if not addr then
            return false
        end
    end

    local ret = (memnode and Billboard:from_node(memnode)) or Billboard:from_addr(addr)
    if not ret then
        return false
    end
    
    return ret
end

function Billboard:get_prev()
    return get_next_or_prev(self, "prev")
end

function Billboard:get_next()
    return get_next_or_prev(self, "next")
end

return {
    BillboardAnimState = BillboardAnimState,
    Billboard = Billboard,
    BillboardList = BillboardList,
}