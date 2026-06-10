--[[
    CrossRE Compatibility Layer: RE4 Game Resolver
    Resident Evil 4 Remake type/singleton resolution.
    RE4 launched DX12 native — no RT vs Non-RT split.
    This is a minimal pass-through stub for extensibility.
--]]

local M = {}

function M.resolve_type(name, is_rt)
    -- RE4 uses flattened app.* namespace natively
    return name
end

function M.resolve_singleton(name, is_rt)
    return name
end

return M
