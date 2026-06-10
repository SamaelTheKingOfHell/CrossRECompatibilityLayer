--[[
    CrossRE Compatibility Layer
    =============================
    Cross-game RE Engine mod compatibility framework.

    Detects the running RE game and provides game-aware type resolution,
    so mods can target multiple RE Engine games with a single codebase.

    Author: SuperSimp666
    Version: 1.0.0
    License: MIT

    Place this file and the CrossRECompatibilityLayer/ folder inside:
        <game_dir>/reframework/autorun/

    Depends on: SuperSimp666Utilities (optional but recommended)
--]]

local VERSION = "1.0.0"

-- Ensure our module path is available for require()
local module_path = ";reframework/autorun/CrossRECompatibilityLayer/?.lua"
if not package.path:find(module_path, 1, true) then
    package.path = package.path .. module_path
end

-- Load core modules
local GameIdentity = require("CrossRECompatibilityLayer.GameIdentity")

-- Detect the running game
local identity = GameIdentity.detect()
local GAME = identity.game
local TDB = identity.tdb
local IS_RT = identity.is_rt

-- Try to load SuperSimp666Utilities for logging fallback
local Logger
local has_utils, Utilities = pcall(function()
    return require("SuperSimp666Utilities/SuperSimp666Utilities")
end)
if has_utils and Utilities and Utilities.Logger then
    Logger = Utilities.Logger
else
    -- Minimal inline logger
    Logger = {
        info = function(msg) if log and log.info then log.info("[CrossRE] " .. tostring(msg)) end end,
        warn = function(msg) if log and log.warn then log.warn("[CrossRE] " .. tostring(msg)) end end,
        error = function(msg) if log and log.error then log.error("[CrossRE] " .. tostring(msg)) end end,
        debug = function(msg) end,
    }
end

Logger.info("========================================")
Logger.info("CrossRECompatibilityLayer v" .. VERSION .. " initializing...")
Logger.info("========================================")

if GAME then
    Logger.info("Detected game: " .. tostring(GAME))
    Logger.info("TDB version: " .. tostring(TDB))
    if IS_RT ~= nil then
        Logger.info("RT build: " .. tostring(IS_RT))
    end
    Logger.info("Confidence: " .. tostring(identity.confidence))
else
    Logger.warn("Could not detect game identity. Cross-game resolution will be limited.")
end

-- Load game-specific type resolver if available
local GameResolver
if GAME then
    local resolver_path = "CrossRECompatibilityLayer.games." .. GAME
    local ok, resolver = pcall(function() return require(resolver_path) end)
    if ok and resolver then
        GameResolver = resolver
        Logger.info("Loaded game-specific resolver for " .. GAME)
    else
        Logger.debug("No game-specific resolver found for " .. GAME)
    end
end

-- Expose global API
_G.CrossRE = {
    _VERSION    = VERSION,
    game        = GAME,
    tdb         = TDB,
    is_rt       = IS_RT,
    identity    = identity,
    GameIdentity = GameIdentity,

    -- Type resolution: delegates to game-specific resolver if loaded
    resolve_type = function(canonical_name)
        if GameResolver and GameResolver.resolve_type then
            return GameResolver.resolve_type(canonical_name, IS_RT)
        end
        return canonical_name -- pass-through
    end,

    resolve_singleton = function(canonical_name)
        if GameResolver and GameResolver.resolve_singleton then
            return GameResolver.resolve_singleton(canonical_name, IS_RT)
        end
        return canonical_name -- pass-through
    end,

    -- Convenience: find_type_definition with cross-game resolution
    find_type = function(canonical_name)
        local resolved = _G.CrossRE.resolve_type(canonical_name)
        return sdk.find_type_definition(resolved)
    end,

    -- Convenience: get_managed_singleton with cross-game resolution
    get_singleton = function(canonical_name)
        local resolved = _G.CrossRE.resolve_singleton(canonical_name)
        return sdk.get_managed_singleton(resolved)
    end,

    -- Check if running a specific game or list of games
    is_game = function(target)
        if type(target) == "string" then
            return GAME == target
        elseif type(target) == "table" then
            return GameIdentity.is_one_of(target)
        end
        return false
    end,

    -- Logger access
    logger = Logger,
}

Logger.info("CrossRECompatibilityLayer initialized. Global API: _G.CrossRE")
Logger.info("========================================")

-- Optional UI indicator
if reframework and reframework:is_drawing_ui() then
    re.on_draw_ui(function()
        local label = GAME and (GAME .. " | TDB" .. tostring(TDB)) or "Unknown Game"
        imgui.text("[CrossRE v" .. VERSION .. "] " .. label)
    end)
end
