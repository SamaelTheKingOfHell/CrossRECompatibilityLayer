--[[
    CrossRE Compatibility Layer: RE3 Game Resolver
    Resident Evil 3 Remake type/singleton resolution.
    RE3 also has RT vs Non-RT split (TDB67 vs TDB70+).
--]]

local M = {}

function M.resolve_type(name, is_rt)
    if is_rt == nil then
        is_rt = sdk.get_tdb_version() >= 70
    end
    if is_rt and name:find("^app%.ropeway%.") then
        return name:gsub("^app%.ropeway%.", "app.")
    elseif not is_rt and name:find("^app%.") and not name:find("^app%.ropeway") then
        return name:gsub("^app%.", "app.ropeway.")
    end
    return name
end

function M.resolve_singleton(name, is_rt)
    return M.resolve_type(name, is_rt)
end

return M
