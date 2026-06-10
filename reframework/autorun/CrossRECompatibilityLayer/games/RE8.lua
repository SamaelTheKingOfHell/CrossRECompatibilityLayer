--[[
    CrossRE Compatibility Layer: RE8 Game Resolver
    Resident Evil Village type/singleton resolution.
    RE8 launched DX12 native — no RT vs Non-RT split.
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
