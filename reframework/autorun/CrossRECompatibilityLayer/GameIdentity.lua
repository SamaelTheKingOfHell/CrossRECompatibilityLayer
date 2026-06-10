--/////////////////////////////////////--
-- CrossRECompatibilityLayer: GameIdentity
-- Author: SuperSimp666
-- Description: Detects which RE Engine game is running at runtime.
--   Uses executable name, TDB version, and unique singletons/heuristics.
--/////////////////////////////////////--

local GameIdentity = {}

-- Known executable names mapped to game IDs
local EXE_MAP = {
    ["re2.exe"]       = "RE2",
    ["re3.exe"]       = "RE3",
    ["re4.exe"]       = "RE4",
    ["re7.exe"]       = "RE7",
    ["re8.exe"]       = "RE8",
    ["re9.exe"]       = "RE9",
    ["re9demo.exe"]   = "RE9",
    ["dmc5.exe"]      = "DMC5",
    ["mhrise.exe"]    = "MHRise",
    ["mhwilds.exe"]   = "MHWilds",
    ["sf6.exe"]       = "SF6",
    ["dd2.exe"]       = "DD2",
    ["pragmata.exe"]  = "Pragmata",
}

-- TDB version ranges (approximate, used as fallback)
local TDB_RANGES = {
    { min = 49,  max = 49,  game = "RE7", label = "RE7 Non-RT (TDB49)" },
    { min = 60,  max = 65,  game = "RE7", label = "RE7 RT (TDB60-65)" },
    { min = 66,  max = 66,  game = "RE2", label = "RE2 Non-RT (TDB66)" },
    { min = 67,  max = 67,  game = "RE3", label = "RE3 Non-RT (TDB67)" },
    { min = 68,  max = 69,  game = "RE2", label = "RE2 RT (TDB68-69)" },
    { min = 70,  max = 73,  game = "RE3", label = "RE3 RT (TDB70-73)" },
    { min = 70,  max = 75,  game = "RE4", label = "RE4 (TDB70-75)" },
    { min = 70,  max = 80,  game = "RE8", label = "RE8 (TDB70-80)" },
    { min = 81,  max = 85,  game = "RE9", label = "RE9 (TDB81-85)" },
    { min = 50,  max = 55,  game = "DMC5", label = "DMC5 (TDB50-55)" },
    { min = 60,  max = 70,  game = "MHRise", label = "MHRise (TDB60-70)" },
    { min = 74,  max = 80,  game = "MHWilds", label = "MHWilds (TDB74-80)" },
    { min = 70,  max = 75,  game = "SF6", label = "SF6 (TDB70-75)" },
    { min = 74,  max = 80,  game = "DD2", label = "DD2 (TDB74-80)" },
}

-- Unique singletons that identify specific games
-- Format: { canonical_name = game_id }
local GAME_SINGLETONS = {
    -- RE7
    ["app.ChapterManager"]        = "RE7",
    ["app.ropeway.ChapterManager"] = "RE7",
    -- RE2
    ["app. SurvivorManager"]      = "RE2", -- (typo intentional? check)
    -- RE3
    ["app.NemesisManager"]        = "RE3",
    -- RE4
    ["app.AshleyManager"]         = "RE4",
    ["app.MerchantManager"]       = "RE4",
    -- RE8
    ["app.DukeManager"]           = "RE8",
    ["app.VillageManager"]        = "RE8",
    -- RE9
    ["app.RequiemManager"]        = "RE9",
    -- DMC5
    ["app.DevilTriggerManager"]   = "DMC5",
    -- MHRise
    ["app.HunterManager"]         = "MHRise",
}

--- Get the executable name of the running game.
-- @return string|nil  e.g. "re7.exe", or nil if unavailable
function GameIdentity.get_exe_name()
    if reframework and reframework.get_game_name then
        local name = reframework:get_game_name()
        if name and name ~= "" then
            return name:lower() .. ".exe"
        end
    end
    -- Fallback: try to infer from module path
    return nil
end

--- Detect game ID from executable name.
-- @return string|nil  e.g. "RE7", "RE4", "RE8"
function GameIdentity.detect_from_exe()
    local exe = GameIdentity.get_exe_name()
    if exe then
        return EXE_MAP[exe:lower()]
    end
    return nil
end

--- Detect game ID from TDB version heuristics.
-- @param tdb_version  number from sdk.get_tdb_version()
-- @return string|nil  best guess game ID
-- @return string|nil  human-readable label
function GameIdentity.detect_from_tdb(tdb_version)
    tdb_version = tdb_version or sdk.get_tdb_version()
    for _, range in ipairs(TDB_RANGES) do
        if tdb_version >= range.min and tdb_version <= range.max then
            return range.game, range.label
        end
    end
    return nil, nil
end

--- Detect game ID from unique singletons.
-- @return string|nil  game ID if a unique singleton is found
function GameIdentity.detect_from_singletons()
    for canonical, game_id in pairs(GAME_SINGLETONS) do
        local obj = sdk.get_managed_singleton(canonical)
        if obj then
            return game_id
        end
    end
    return nil
end

--- Full game detection with confidence scoring.
-- Tries multiple methods and returns the most confident result.
-- @return table  { game = string|nil, tdb = number, is_rt = boolean|nil, confidence = string }
function GameIdentity.detect()
    local tdb = sdk.get_tdb_version()
    local result = {
        game = nil,
        tdb = tdb,
        is_rt = nil,
        confidence = "none",
        label = nil,
    }

    -- Method 1: Executable name (highest confidence)
    local from_exe = GameIdentity.detect_from_exe()
    if from_exe then
        result.game = from_exe
        result.confidence = "high"
    end

    -- Method 2: Unique singletons (high confidence)
    local from_singleton = GameIdentity.detect_from_singletons()
    if from_singleton then
        if result.game and result.game ~= from_singleton then
            -- Conflict: singleton disagrees with exe. Trust singleton more for in-game detection
            result.game = from_singleton
            result.confidence = "high (singleton override)"
        elseif not result.game then
            result.game = from_singleton
            result.confidence = "high"
        end
    end

    -- Method 3: TDB version (medium confidence, fallback)
    local from_tdb, tdb_label = GameIdentity.detect_from_tdb(tdb)
    if from_tdb then
        result.label = tdb_label
        if not result.game then
            result.game = from_tdb
            result.confidence = "medium"
        end
    end

    -- RT detection for split games
    if result.game == "RE7" or result.game == "RE2" or result.game == "RE3" then
        result.is_rt = tdb >= 60
    else
        result.is_rt = nil -- not applicable
    end

    return result
end

--- Check if the current game is in a given list.
-- @param game_list  table of game IDs, e.g. {"RE7", "RE8", "RE9"}
-- @return boolean
function GameIdentity.is_one_of(game_list)
    local detected = GameIdentity.detect()
    if not detected.game then return false end
    for _, g in ipairs(game_list) do
        if detected.game == g then return true end
    end
    return false
end

return GameIdentity
