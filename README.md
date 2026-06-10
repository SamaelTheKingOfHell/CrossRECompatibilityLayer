# CrossRE Compatibility Layer

> Cross-game RE Engine mod compatibility framework. Detects the running Resident Evil (or other RE Engine) game and provides game-aware type resolution so your mods can target multiple games with a single codebase.

## Supported Games

| Game | Game ID | RT Split | Status |
|---|---|---|---|
| Resident Evil 7 | `RE7` | Yes (TDB49 vs TDB60+) | Active |
| Resident Evil 2 Remake | `RE2` | Yes (TDB66 vs TDB68+) | Active |
| Resident Evil 3 Remake | `RE3` | Yes (TDB67 vs TDB70+) | Active |
| Resident Evil 4 Remake | `RE4` | No | Stub |
| Resident Evil 8 Village | `RE8` | No | Stub |
| Resident Evil 9 Requiem | `RE9` | No | Stub |

## Installation

1. Install [REFramework](https://github.com/praydog/REFramework-nightly/releases).
2. (Optional but recommended) Install [SuperSimp666Utilities](../SuperSimp666Utilities) for enhanced logging and RE7 type resolution.
3. Copy `reframework/autorun/CrossRECompatibilityLayer.lua` and the `CrossRECompatibilityLayer/` folder into your game's `reframework/autorun/` directory.

## Usage

### Basic Game Detection

```lua
-- After CrossRECompatibilityLayer loads, a global table is available:
if _G.CrossRE then
    print("Game: " .. tostring(_G.CrossRE.game))       -- "RE7", "RE4", etc.
    print("TDB: " .. tostring(_G.CrossRE.tdb))         -- raw TDB version
    print("RT: " .. tostring(_G.CrossRE.is_rt))        -- true/false/nil
end
```

### Cross-Game Type Resolution

```lua
-- Write your mod using canonical names:
local inv_type = _G.CrossRE.find_type("app.Inventory")
-- On RE7 Non-RT: resolves to "app.ropeway.Inventory"
-- On RE7 RT:     resolves to "app.Inventory"
-- On RE4/RE8:    passes through "app.Inventory"
```

### Game Branching

```lua
if _G.CrossRE.is_game("RE7") then
    -- RE7-specific logic
elseif _G.CrossRE.is_game({"RE4", "RE8", "RE9"}) then
    -- Modern RE engine logic
end
```

## API Reference

| Field / Function | Type | Description |
|---|---|---|
| `_G.CrossRE.game` | `string\|nil` | Detected game ID |
| `_G.CrossRE.tdb` | `number` | Raw TDB version |
| `_G.CrossRE.is_rt` | `boolean\|nil` | RT flag (split games only) |
| `_G.CrossRE.resolve_type(name)` | `function` | Resolve type name for current game |
| `_G.CrossRE.resolve_singleton(name)` | `function` | Resolve singleton name |
| `_G.CrossRE.find_type(name)` | `function` | `sdk.find_type_definition` with resolution |
| `_G.CrossRE.get_singleton(name)` | `function` | `sdk.get_managed_singleton` with resolution |
| `_G.CrossRE.is_game(target)` | `function` | Check if running specific game(s) |
| `_G.CrossRE.GameIdentity` | `table` | Full detection API |

## Adding a New Game

1. Create `reframework/autorun/CrossRECompatibilityLayer/games/YourGame.lua`
2. Implement `resolve_type(name, is_rt)` and `resolve_singleton(name, is_rt)`
3. Add unique singletons to `GameIdentity.lua` `GAME_SINGLETONS`
4. Submit a PR

## License

MIT
