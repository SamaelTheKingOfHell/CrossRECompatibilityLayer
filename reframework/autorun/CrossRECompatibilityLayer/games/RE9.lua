--[[
    CrossRE Compatibility Layer: RE9 Game Resolver
    Resident Evil Requiem type/singleton resolution.
    RE9 is the latest RE Engine iteration (TDB >= 82).
    This is a minimal pass-through stub for extensibility.
--]]

local M = {}

function M.resolve_type(name, is_rt)
    return name
end

function M.resolve_singleton(name, is_rt)
    return name
end

return M
