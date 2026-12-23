-- The shell world (N260, ADR 0036): what makes a Base world work (the story
-- script on a new game, its scripts blocked), from the live options in
-- Progress. In any other start it does nothing: with the story's own scripts
-- running they switch all of it on as the story goes, and an empty world has
-- no story systems to switch on.

local function try(what, f, ...)
    local done, err = pcall(f, ...)
    if not done then Log.warn(what .. ": " .. tostring(err)) end
    return done
end

-- Game.start() raises until the game has picked its start: asked again until it answers.
local function gameStart()
    while true do
        local ok, start = pcall(Game.start)
        if ok then return start end
        Thread.sleep(250)
    end
end

Thread.spawn(function()
    local start = gameStart()
    if start.script ~= "story" or start.save ~= "new" or not start.block_scripts then
        Log.info(("not a Base world (%s, %s, %s): nothing to do"):format(
            start.script, start.save, start.block_scripts and "blocked" or "not blocked"))
        return
    end

    if CONFIG.unlockAll then try("unlockAll", Progress.unlockAll, true) end
    if CONFIG.activityChecksAsSave then try("activityChecksAsSave", Progress.activityChecksAsSave, true) end
    for _, group in ipairs(CONFIG.keepGroups or {}) do
        try("keepGroup " .. tostring(group), Progress.keepGroup, group, true)
    end

    -- _IS_ENABLED_PERSISTENT_CHARACTER and _ENABLE_PERSISTENT_CHARACTER: checked
    -- every 2 s, as the story would keep them on.
    local characterOn = _UNNAMED.N_0x948B09AA2AC2853C
    local enableCharacter = _UNNAMED.N_0x3329A2F9532FE6AC
    if #(CONFIG.characters or {}) > 0 then
        Thread.spawn(function()
            while true do
                for _, h in ipairs(CONFIG.characters) do
                    local read, on = pcall(characterOn, h)
                    if read and not on then try("enable character", enableCharacter, h) end
                end
                Thread.sleep(2000)
            end
        end)
    end

    -- A bank account for whoever the player is: changing character makes a new
    -- ped, which has none, so it is looked at again every few seconds.
    if CONFIG.openBank then
        Thread.spawn(function()
            local warned = false
            while true do
                local inWorld, ped = pcall(PLAYER.PlayerPedId)
                local has, yes = pcall(LocalPlayer.hasBank)
                if inWorld and ped and ped ~= 0 and has and not yes then
                    -- In steps, a second apart, until it says it is open.
                    for _ = 1, 20 do
                        local opened, done = pcall(LocalPlayer.openBank)
                        if not opened then
                            if not warned then Log.warn("openBank: " .. tostring(done)) end
                            warned = true
                            break
                        end
                        if done then
                            Log.info("bank account opened")
                            break
                        end
                        Thread.sleep(1000)
                    end
                end
                Thread.sleep(5000)
            end
        end)
    end
end)
