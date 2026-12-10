-- Core idea: If one day this library supports multiple games, i.e. HG/SS/D/P/Plat, then you want the various classes to be modular and be able to just hotswap out the addresses.
-- To avoid global variables, the solution is thus: this script returns a blank table. There are separate scripts which can populate it with relevant memory addresses for each game individually.
-- The appropriate one of those scripts should be the first to run on the main script. Then, the various classes can all just ask for, say, PokeMem.sBillboardLists and it'll already be the right address for their game.

return {
    PokeMem = {}
}