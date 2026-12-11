-- https://github.com/pret/pokeplatinum/blob/main/include/struct_defs/pokemon.h

local Class = require("LuaDS.Class").Class
local DataClass = require("LuaDS.Class").DataClass
local Error = require("LuaDS.Error").Error
local Mirror = require("LuaDS.Mirror").Mirror
local T = require("LuaDS.Primitives")
local u8, u16, u32, s8, s16, s32, fx32, BOOL, array, matrix, bits, union = T.u8, T.u16, T.u32, T.s8, T.s16, T.s32, T.fx32, T.BOOL, T.array, T.matrix, T.bits, T.union
local ptr = u32
local int = s32

local EncryptedData = require("PokeLuaDS.PokeData").EncryptedData
local Mail = require("PokeLuaDS.Mail").Mail

local EncryptedDataClass = DataClass:extend()
function EncryptedDataClass:bytes(addr) -- addr can be a raw address or a MemNode.
    if type(addr) == "number" then
        return self:new(EncryptedData:bytes(memory.readbyterange(addr, self.SIZE)))
    end

    if not addr:get_address() then
        return false
    end
    local instance = self:new(EncryptedData:bytes(memory.readbyterange(addr:get_address(), self.SIZE)))
    instance._node = addr
    return instance
end
function EncryptedDataClass:window(addr) -- similar here; see Window.
    local instance = self:new(EncryptedData:window(addr, self.SIZE))
    instance._node = instance._data._node
    return instance
end

local EncryptedMirror = Class.deep_copy(Mirror)
setmetatable(EncryptedMirror, nil)
setmetatable(EncryptedMirror, EncryptedDataClass)

local Metadata = Mirror:struct({
    u32, "personality",
    union({
        u16, "encryptionFlags",
        bits(0), "partyDecrypted",
        bits(1), "boxDecrypted",
        bits(2), "checksumFailed",
    }),
    u16, "checksum",
})

local BoxPokemon = EncryptedMirror:struct({
    Metadata, "metadata",

    -- Block A
    u16, "species",
    u16, "heldItem",
    u32, "otID",
    u32, "exp",
    u8, "friendship",
    u8, "ability",
    u8, "markings",
    u8, "originLanguage",
    union({
        {0x00, array(6, u8)}, "evs",

        {0x00, u8}, "hpEV",
        {0x01, u8}, "atkEV",
        {0x02, u8}, "defEV",
        {0x03, u8}, "speedEV",
        {0x04, u8}, "spAtkEV",
        {0x05, u8}, "spDefEV",
    }),
    union({
        {0x00, array(6, u8)}, "contestStats",

        {0x00, u8}, "cool",
        {0x01, u8}, "beauty",
        {0x02, u8}, "cute",
        {0x03, u8}, "smart",
        {0x04, u8}, "tough",
        {0x05, u8}, "sheen",
    }),
    u32, "ribbonsDS1",

    -- Block B
    array(4, u16), "moves",
    array(4, u8), "moveCurrentPPs",
    array(4, u8), "movePPUps",
    union({
        u32, "ivs",

        bits(0, 5),   "hpIV",
        bits(5, 10),  "atkIV",
        bits(10, 15), "defIV",
        bits(15, 20), "speedIV",
        bits(20, 25), "spAtkIV",
        bits(25, 30), "spDefIV",
        bits(30),     "isEgg",
        bits(31),     "hasNickname",
    }),
    u32, "ribbonsGBA",
    union({
        u8, "genderForm",

        bits(0),    "fatefulEncounter",
        bits(1, 3), "gender",
        bits(3, 8), "form",
    }),
    u8, "unused1", -- First 6 bits track Shiny Leaves from HGSS.
    u16, "unused2",
    u16, "EggLocation_PtHGSS",
    u16, "MetLocation_PtHGSS",

    -- Block C
    array(11, u16), "nickname",
    u8, "unused3",
    u8, "originGame",
    array(2, u32), "ribbonsDS2",

    -- Block D
    array(8, u16), "otName",
    u8, "eggYear",
    u8, "eggMonth",
    u8, "eggDay",
    u8, "metYear",
    u8, "metMonth",
    u8, "metDay",
    u16, "EggLocation_DP",
    u16, "MetLocation_DP",
    u8, "pokerus",
    u8, "pokeball",
    union({
        u8, "metLevelOTGender",
        
        bits(0, 7), "metLevel",
        bits(7, 8), "otGender",
    }),
    u8, "metTerrain",
    u16, "unused4",
})

function BoxPokemon:compute_shuffle()
    local shift_val = bit.rshift(bit.band(self.metadata.personality, 0x3E000), 13) % 24
    
    local blocks = {0, 1, 2, 3}
    local shuffle = {}

    local sv1 = math.floor(shift_val / 6) + 1
    shuffle[1] = blocks[sv1]
    table.remove(blocks, sv1)

    local sv2 = math.floor((shift_val % 6) / 2) + 1
    shuffle[2] = blocks[sv2];
    table.remove(blocks, sv2)

    local sv3 = (shift_val % 2) + 1
    shuffle[3] = blocks[sv3];
    table.remove(blocks, sv3)

    shuffle[4] = blocks[1];

    return shuffle;
end

function BoxPokemon:encrypt(in_place)
    if self.metadata.boxDecrypted == 0 then -- already encrypted
        return (not in_place and self._data:copy()) or self._data
    end
    self:recompute_checksum()
    local shuffled = self._data:shuffle_blocks(self:compute_shuffle(), Metadata.SIZE, 0x20, in_place)
    local ret = shuffled:encrypt(self.metadata.checksum, Metadata.SIZE, BoxPokemon.SIZE, in_place)
    Metadata:read(ret, 0x00).boxDecrypted = 0
    return ret
end

function BoxPokemon:decrypt(in_place)
    if self.metadata.boxDecrypted == 1 then -- already decrypted
        return (not in_place and self._data:copy()) or self._data
    end
    local plain = self._data:decrypt(self.metadata.checksum, Metadata.SIZE, BoxPokemon.SIZE, in_place)
    local ret = plain:unshuffle_blocks(self:compute_shuffle(), Metadata.SIZE, 0x20, in_place)
    Metadata:read(ret, 0x00).boxDecrypted = 1
    return ret
end

function BoxPokemon:recompute_checksum()
    self.metadata.checksum = self:decrypt():checksum(Metadata.SIZE, BoxPokemon.SIZE)
    return self.metadata.checksum
end

function BoxPokemon:write_to_memory(addr)
    self:recompute_checksum()
    return Mirror.write_to_memory(self, addr)
end

local BallSeal = Mirror:struct({
    u8, "type",
    u8, "x",
    u8, "y",
})
local BallCapsule = Mirror:struct({
    array(8, BallSeal), "seals",
})
local PartyPokemon = EncryptedMirror:struct({
    BoxPokemon, "boxPokemon",
    u32, "status",
    u8, "level",
    u8, "ballCapsuleID",
    u16, "hp",
    union({
        {0x00, array(6, u16)}, "stats",
        {0x00, u16}, "maxHP",
        {0x02, u16}, "attack",
        {0x04, u16}, "defense",
        {0x06, u16}, "speed",
        {0x08, u16}, "spAtk",
        {0x0A, u16}, "spDef",
    }),
    Mail, "mail",
    BallCapsule, "ballCapsule"
})

function PartyPokemon:encrypt(in_place)
    if self.boxPokemon.metadata.partyDecrypted == 0 then -- already encrypted
        return (not in_place and self._data:copy()) or self._data
    end
    local ret = self._data:encrypt(self.boxPokemon.metadata.personality, BoxPokemon.SIZE, PartyPokemon.SIZE, in_place)
    Metadata:read(ret, 0x00).partyDecrypted = 0
    return ret
end
function PartyPokemon:decrypt(in_place)
    if self.boxPokemon.metadata.partyDecrypted == 1 then -- already decrypted
        return (not in_place and self._data:copy()) or self._data
    end
    local ret = self._data:decrypt(self.boxPokemon.metadata.personality, BoxPokemon.SIZE, PartyPokemon.SIZE, in_place)
    Metadata:read(ret, 0x00).partyDecrypted = 1
    return ret
end

function PartyPokemon:write_to_memory(addr)
    if not addr then
        if not self._node then
            Error("Attempt to write to memory without an address.")
        end

        addr = self._node:get_address()
        if not addr then
            return false
        end
    end

    if not self.boxPokemon:write_to_memory(addr) then
        return false
    end

    self._data:write_to_memory(addr + BoxPokemon.SIZE, BoxPokemon.SIZE, PartyPokemon.SIZE)

    return true
end

return {
    Metadata = Metadata,
    BoxPokemon = BoxPokemon,
    PartyPokemon = PartyPokemon,
}