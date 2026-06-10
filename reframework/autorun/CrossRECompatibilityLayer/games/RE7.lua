--[[
    CrossRE Compatibility Layer: RE7 Game Resolver
    Resolves type/singleton names for Resident Evil 7
    across RT (DX12) and Non-RT (DX11 / TDB49) builds.
--]]

local M = {}

-- Try to use SuperSimp666Utilities TypeResolver if available
local has_type_resolver = false
local TypeResolver

local ok, Utilities = pcall(function()
    return require("SuperSimp666Utilities/SuperSimp666Utilities")
end)
if ok and Utilities and Utilities.TypeResolver then
    TypeResolver = Utilities.TypeResolver
    has_type_resolver = true
end

function M.resolve_type(name, is_rt)
    if has_type_resolver and TypeResolver.resolve_type then
        return TypeResolver:resolve_type(name)
    end
    -- Minimal fallback: apply RT/Non-RT namespace heuristics
    if is_rt == nil then
        is_rt = sdk.get_tdb_version() >= 60
    end
    if is_rt and name:find("^app%.ropeway%.") then
        return name:gsub("^app%.ropeway%.", "app.")
    elseif not is_rt and name:find("^app%.") and not name:find("^app%.ropeway") then
        return name:gsub("^app%.", "app.ropeway.")
    end
    return name
end

function M.resolve_singleton(name, is_rt)
    if has_type_resolver and TypeResolver.resolve_singleton then
        return TypeResolver:resolve_singleton(name)
    end
    -- Singletons often mirror type names
    return M.resolve_type(name, is_rt)
end

return M
