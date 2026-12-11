-- Global offsets mostly obtained by cloning pokeplat, building, and inspecting build/main.nef.

local MemNode = require("LuaDS.MemNode").MemNode

local PokeMem = require("PokeLuaDS.PokeMem").PokeMem

PokeMem.base = MemNode:root(0x02000ba8):follow():offset(0x20):follow()

PokeMem.battlesystem = PokeMem.base:offset(0x417fc)
PokeMem.battlecontext = PokeMem.battlesystem:offset(0x30):follow()
PokeMem.name = PokeMem.base:offset(0x7c)
PokeMem.map = PokeMem.base:offset(0x1294)

PokeMem.party = PokeMem.base:offset(0xb4)
PokeMem.box = PokeMem.base:offset(0xcf44)
PokeMem.battlemon = PokeMem.battlecontext:offset(0x2d40)
PokeMem.battle_parties = PokeMem.battlesystem:offset(0x68)

PokeMem.actormanager = PokeMem.base:offset(0x23730)
PokeMem.player = PokeMem.actormanager:offset(0x124):follow()
PokeMem.player:add_parent(PokeMem.actormanager, {0x14c}) -- Added as an additional check that must pass for us to trust any memory addresses.

PokeMem.fieldsystem = PokeMem.actormanager:offset(0x128):follow()
PokeMem.camera = PokeMem.fieldsystem:offset(0x24):follow()
PokeMem.obstructions = PokeMem.base:offset(0x217a8)

PokeMem.sBillboardLists = MemNode:root(0x021c0774)
PokeMem.sBillboardListCount = MemNode:root(0x021c0778)

PokeMem.scratch_base = MemNode:root(0x023c0000)

PokeMem.NNS_G3dGlb = MemNode:root(0x021c5a8c)

return {
    PokeMem = PokeMem
}