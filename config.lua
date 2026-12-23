-- What owners may want to change. Each line is one live option (docs/SCRIPTING.md,
-- "How the game starts"); remove it to leave the game's own behaviour.
CONFIG = {
    -- Every unlock check answers yes: on a new game the shops' stock is locked
    -- behind the story's progress.
    unlockAll = true,
    -- The engine's checks on the shops' counters answer as on a save: without
    -- it a new game's cashiers have no menu.
    activityChecksAsSave = true,
    -- World content groups the story may not suppress: the shops, and five
    -- more its first step turns off (found in the shell tests, 2026-12-22).
    keepGroups = { "shops", 0x1458B7E2, 0xC0755247, 0x573A3700, 0x57454DB2, 0x83878E8D },
    -- Persistent characters kept switched on: the shops' cashiers. The story
    -- scripts that switch them on don't run on a new game.
    characters = { 0x0DAAC052 },
    -- Every player gets a bank account: the game's shops charge $1,000 and more
    -- to it, and a new game's character (or a ped the server made) has none.
    -- A server economy sets the balances itself (LocalPlayer.setBank).
    openBank = true,
}
