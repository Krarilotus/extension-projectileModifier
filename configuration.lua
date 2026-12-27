-- Validate the whole configuration before resolving or patching native code.
local constants = require('constants')
local M = {}

-- Inspect effective profiles after validate() has merged sparse overrides.
-- Initialization consumers share this traversal so conditional capabilities
-- include fortification and decoration profiles consistently.
function M.any_profile(cfg, predicate)
    if predicate(cfg) then return true end
    if cfg.on_fortification and predicate(cfg.on_fortification) then return true end
    for _, rule in ipairs(cfg.near_decorations or {}) do
        if predicate(rule.ground) or predicate(rule.fortified) then return true end
    end
    return false
end

M.numbers = {
    count = {1, 64, 1}, cow_count = {1, 64, 1}, spread = {0, 800, 0}, inaccuracy = {0, 800, 0},
    spread_tiles = {0, 100, 0}, inaccuracy_tiles = {0, 100, 0},
    interval = {1, 60000, 100}, interval_moving = {0, 60000, 100},
    interval_standing = {0, 60000, 100}, range = {1, 100, 20},
    wall_min_distance = {0, 100, 3}, require_manned = {0, 4, 0},
    shoot_height = {0, 500, 0}, stagger_min = {1, 60000, 1},
    stagger_max = {0, 60000, 0}, density_min = {1, 256, 1},
    density_radius = {1, 100, 5}, attached_interval = {0, 60000, 100},
    attached_board_radius = {0, 100, 2}, preload_poll = {1, 60000, 5},
    sync_max_wait = {1, 60000, 40},
}
M.booleans = {
    suppress_default = true, random_targets = true, attached_ignore_crew = true,
    attached_stop_when_boarded = true, ai_cow_vs_units = true, ai_only = true,
    preload = true, sync_to_animation = true, turn_before_shot = true,
    strict_range = true, auto_targeting = true, hold_on_stand_ground = true, stance_targets = true,
    carcass_vs_units = true,
}
M.units = {}
for id, name in ipairs(constants.unit_names) do
    M.units[name] = id
end
local projectile_ids = {}
for _, id in pairs(constants.projectile_names) do projectile_ids[id] = true end

-- Rebalancer owns these native flight tables and their startup mutation API.
-- Its legacy `velocity` field is an angle in native fixed-angle modes.
M.flight_projectiles = {
    arrow='arrow', catapult_rock='catapult_rock', trebuchet_rock='trebuchet_rock',
    mangonel_pebble='mangonel_pebble', crossbow_bolt='crossbow_bolt',
    ballista_bolt='towerbal_bolt', cow='cow', slinger_stone='slinger_stone',
    firethrower_pot='firethrower_grenade',
}

local function fail(path, reason)
    error('[custom-projectiles] ' .. path .. ': ' .. reason, 0)
end
local function object(value, path)
    if type(value) ~= 'table' then fail(path, 'expected a mapping') end
end

-- The same validated native/custom projectile choices serve both ammo slots
-- and per-target rules. Keep resolution with this configuration owner.
local function projectile(value, variants, field)
    local variant = variants and variants[value]
    local id = variant and variant.id or (type(value) == 'string' and constants.projectile_names[value] or value)
    if not variant and not projectile_ids[id] then fail(field, 'unknown or unsafe projectile type') end
    return id
end

local function validate_flat(config, variants, groups)
    object(config, 'config')
    for key in pairs(config) do
        if key ~= 'units' and key ~= 'projectiles' and key ~= 'decorations' and key ~= 'unit_groups'
            and key ~= 'allow_config_changes_on_load' and key ~= 'projectile_physics' then fail(tostring(key), 'unknown section; expected units, projectiles, decorations, unit_groups, projectile_physics or allow_config_changes_on_load') end
    end
    local units = config.units
    if units == nil then units = {} end
    object(units, 'units')
    local result = {units = {}}
    if config.allow_config_changes_on_load ~= nil then
        if type(config.allow_config_changes_on_load) ~= 'boolean' then fail('allow_config_changes_on_load', 'expected true or false') end
        result.allow_config_changes_on_load = config.allow_config_changes_on_load
    end
    for name, cfg in pairs(units) do
        local path = 'units.' .. tostring(name)
        if not M.units[name] then fail(path, 'unknown unit name') end
        object(cfg, path)
        if cfg.target_bias_tiles ~= nil and cfg.threat_priority ~= nil then
            fail(path, 'use only one of target_bias_tiles and threat_priority')
        end
        local out = {}
        for key, value in pairs(cfg) do
            local field = path .. '.' .. tostring(key)
            local bounds = M.numbers[key]
            if value == 'native' and (bounds or M.booleans[key] or key == 'targets'
                or key == 'threat_priority' or key == 'target_bias_tiles' or key == 'ammo_by_target'
                or ((key == 'projectile' or key == 'cow_projectile') and not (variants and variants.native))) then
                -- Explicit inheritance uses the same path as omission. Keep
                -- native state-dependent behavior with its existing owner.
            elseif bounds then
                if key == 'require_manned' and type(value) == 'boolean' then value = value and 1 or 0 end
                if type(value) ~= 'number' or value ~= value or value % 1 ~= 0
                    or value < bounds[1] or value > bounds[2] then
                    fail(field, 'expected an integer from ' .. bounds[1] .. ' to ' .. bounds[2])
                end
                out[key] = value
            elseif M.booleans[key] then
                if type(value) ~= 'boolean' then fail(field, 'expected true or false') end
                out[key] = value
            elseif key == 'projectile' or key == 'cow_projectile' then
                out[key] = projectile(value, variants, field)
            elseif key == 'targets' then
                if type(value) == 'string' then value = {value} end
                object(value, field)
                local count, seen, targets = 0, {}, {}
                for index in pairs(value) do
                    if type(index) ~= 'number' or index % 1 ~= 0 or index < 1 or index > #value then
                        fail(field, 'expected a list of target kinds')
                    end
                    count = count + 1
                end
                if count < 1 or count > 4 or count ~= #value then fail(field, 'use one to four target kinds') end
                for _, kind in ipairs(value) do
                    if not constants.target_kinds[kind] or seen[kind] then fail(field, 'unknown or duplicate target kind') end
                    seen[kind] = true
                    targets[#targets+1] = kind
                end
                out[key] = targets
            elseif key == 'ammo_by_target' then
                object(value, field)
                for section in pairs(value) do
                    if section ~= 'units' and section ~= 'groups' then fail(field, 'expected units or groups') end
                end
                local direct = value.units == nil and {} or value.units
                local grouped = value.groups == nil and {} or value.groups
                local resolved = {}
                object(direct, field .. '.units'); object(grouped, field .. '.groups')
                local function ammunition(choice, where)
                    if choice == 'regular' or choice == 'cow' then return choice end
                    return projectile(choice, variants, where)
                end
                local names = {}
                for group in pairs(grouped) do names[#names+1] = group end
                table.sort(names, function(a,b) return tostring(a) < tostring(b) end)
                for _, group in ipairs(names) do
                    if not groups[group] then fail(field .. '.groups.' .. tostring(group), 'unknown unit group') end
                    local choice = ammunition(grouped[group], field .. '.groups.' .. group)
                    for _, target in ipairs(groups[group]) do
                        if resolved[target] ~= nil and resolved[target] ~= choice and direct[target] == nil then
                            fail(field .. '.' .. target, 'conflicting group ammunition; add an explicit units rule')
                        end
                        resolved[target] = choice
                    end
                end
                for target, choice in pairs(direct) do
                    if not M.units[target] then fail(field .. '.units.' .. tostring(target), 'unknown target unit name') end
                    resolved[target] = ammunition(choice, field .. '.units.' .. target)
                end
                if next(resolved) then out.ammo_by_target = resolved end
            elseif key == 'threat_priority' or key == 'target_bias_tiles' then
                object(value, field)
                local priorities = {}
                local any_bonus = false
                for target, bonus in pairs(value) do
                    if not M.units[target] then fail(field .. '.' .. tostring(target), 'unknown target unit name') end
                    if type(bonus) ~= 'number' or bonus ~= bonus or bonus % 1 ~= 0
                        or bonus < 0 or bonus > 255 then
                        fail(field .. '.' .. target, 'expected an integer from 0 to 255')
                    end
                    priorities[target] = bonus
                    if bonus > 0 then any_bonus = true end
                end
                -- Preserve the normalized key for runtime and saved-config identity.
                if any_bonus then out.threat_priority = priorities end
            else
                fail(field, 'unknown setting')
            end
        end
        for _, key in ipairs({'spread', 'inaccuracy'}) do
            if out[key] ~= nil and out[key .. '_tiles'] ~= nil then fail(path, 'use only one of ' .. key .. ' and ' .. key .. '_tiles') end
        end
        if (out.stagger_max or 0) > 0 and (out.stagger_min or 1) > out.stagger_max then
            fail(path, 'stagger_min must not exceed stagger_max')
        end
        if out.stagger_min and not out.stagger_max then fail(path, 'stagger_min requires stagger_max') end
        -- Each state interval enables automatic fire independently. Without a
        -- fallback, unconfigured states hold fire. Keep the native scheduler's
        -- positive enable value internal; chooseInterval selects the state rate.
        if out.interval == nil and (out.interval_moving ~= nil or out.interval_standing ~= nil
            or out.attached_interval ~= nil) then
            out.interval_moving = out.interval_moving or 0
            out.interval_standing = out.interval_standing or 0
            out.interval = math.max(1, out.interval_standing, out.interval_moving, out.attached_interval or 0)
        end
        if not out.interval and out.stagger_max ~= nil then
            fail(path .. '.stagger_max', 'requires an automatic-fire interval: interval, interval_moving, interval_standing or attached_interval')
        end
        if out.ammo_by_target and not out.interval then
            fail(path .. '.ammo_by_target', 'requires a configured automatic-fire interval')
        end
        if out.interval then
            -- Native reload must not bypass the engine's normal crew gate.
            -- Explicit 0/false still deliberately permits unmanned fire.
            if out.require_manned == nil and out.sync_to_animation ~= false then
                out.require_manned = constants.native_reload_crews[name]
            end
            -- Independent timers may be explicitly combined with native shots.
            if out.suppress_default == nil then out.suppress_default = true end
            if out.projectile == nil then
                out.projectile = constants.native_projectiles[name] or constants.projectile_names.arrow
            end
        end
        if next(out) ~= nil then result.units[name] = out end
    end
    return result
end

-- One merge owner for fortification and decoration profiles. An explicit
-- native clears a configured parent value, while a concrete compatibility
-- alias in the same override wins independent of Lua table iteration order.
local function merge_fields(parent, fields, path)
    if fields.target_bias_tiles ~= nil and fields.threat_priority ~= nil then
        fail(path, 'use only one of target_bias_tiles and threat_priority')
    end
    local merged = {}
    for key, value in pairs(parent) do merged[key] = value end
    for key, value in pairs(fields) do merged[key] = value end
    if fields.target_bias_tiles ~= nil then merged.threat_priority = nil end
    if fields.threat_priority ~= nil then merged.target_bias_tiles = nil end
    for _, key in ipairs({'spread', 'inaccuracy'}) do
        local alias = key .. '_tiles'
        if fields[key] ~= nil and (fields[alias] == nil or fields[alias] == 'native') then
            merged[alias] = nil
        end
        if fields[alias] ~= nil and (fields[key] == nil or fields[key] == 'native') then
            merged[key] = nil
        end
    end
    return merged
end

function M.validate(config)
    object(config, 'config')
    local physics = {}
    local supplied = config.projectile_physics == nil and {} or config.projectile_physics
    object(supplied, 'projectile_physics')
    for name, spec in pairs(supplied) do
        local path = 'projectile_physics.' .. tostring(name)
        if not M.flight_projectiles[name] then fail(path, 'expected a supported native projectile name; variants inherit their base physics') end
        if spec ~= 'native' then
            object(spec, path)
            local modes = {fixed_speed=0, fixed_angle=1, adaptive_angle=2}
            local mode = modes[spec.mode]
            if mode == nil then fail(path .. '.mode', 'expected fixed_speed, fixed_angle or adaptive_angle') end
            local parameter = mode == 0 and 'speed' or 'angle'
            for key in pairs(spec) do
                if key ~= 'mode' and key ~= parameter then fail(path .. '.' .. tostring(key), 'this mode requires only ' .. parameter) end
            end
            local value = spec[parameter]
            local maximum = mode == 0 and 1000 or 89
            if type(value) ~= 'number' or value % 1 ~= 0 or value < 1 or value > maximum then
                fail(path .. '.' .. parameter, 'expected a whole number from 1 to ' .. maximum)
            end
            physics[M.flight_projectiles[name]] = {arch_type=mode, velocity=value}
        end
    end
    local groups = config.unit_groups == nil and {} or config.unit_groups
    object(groups, 'unit_groups')
    local group_count = 0
    for name, members in pairs(groups) do
        if type(name) ~= 'string' or #name > 48 or not name:match('^[a-z][a-z0-9_%-]*$') then
            fail('unit_groups', 'use lowercase group names of at most 48 characters')
        end
        object(members, 'unit_groups.' .. name)
        local seen, count = {}, 0
        for index, member in pairs(members) do
            if type(index) ~= 'number' or index % 1 ~= 0 or index < 1 or index > #members
                or not M.units[member] or seen[member] then
                fail('unit_groups.' .. name, 'expected a list of distinct known unit names')
            end
            seen[member], count = true, count + 1
        end
        if count < 1 or count > 77 or count ~= #members then fail('unit_groups.' .. name, 'use one to 77 unit names') end
        group_count = group_count + 1
    end
    if group_count > 77 then fail('unit_groups', 'at most 77 groups are supported') end
    local variants = require('sprite_resources').definitions(config.projectiles)
    local decorations = require('decorations')
    local definitions = decorations.definitions(config.decorations)
    local units = config.units
    if units == nil then units = {} end
    object(units, 'units')
    local plain, fortified = {}, {}
    for name, settings in pairs(units) do
        object(settings, 'units.' .. tostring(name))
        local base = {}
        for key, value in pairs(settings) do
            if key ~= 'on_fortification' and key ~= 'near_decorations' then base[key] = value end
        end
        plain[name] = base
        if settings.on_fortification ~= nil then
            object(settings.on_fortification, 'units.' .. tostring(name) .. '.on_fortification')
            for _, key in ipairs({'spread', 'inaccuracy'}) do
                if settings.on_fortification[key] ~= nil and settings.on_fortification[key] ~= 'native'
                    and settings.on_fortification[key .. '_tiles'] ~= nil and settings.on_fortification[key .. '_tiles'] ~= 'native' then
                    fail('units.' .. name .. '.on_fortification', 'use only one of ' .. key .. ' and ' .. key .. '_tiles')
                end
            end
            if settings.on_fortification.on_fortification ~= nil then
                fail('units.' .. name, 'nested fortification overrides are not supported')
            end
            local merged = merge_fields(base, settings.on_fortification,
                'units.' .. name .. '.on_fortification')
            if next(settings.on_fortification) ~= nil then fortified[name] = merged end
        end
    end
    local copied = {}
    for key, value in pairs(config) do copied[key] = value end
    copied.units = plain
    local result = validate_flat(copied, variants, groups)
    if next(physics) then result.projectile_physics = physics end
    local alternates = validate_flat({units=fortified}, variants, groups)
    if next(variants) then result.projectiles = variants end
    if next(definitions) then result.decorations = definitions end
    for name in pairs(fortified) do
        result.units[name] = result.units[name] or {}
        result.units[name].on_fortification = alternates.units[name] or {}
    end
    for name, settings in pairs(units) do
        local rules = decorations.rules(settings.near_decorations, definitions, name)
        if #rules > 0 then
            local function effective(parent, fields)
                local merged = merge_fields(parent, fields,
                    'units.' .. name .. '.near_decorations')
                return validate_flat({units={[name]=merged}}, variants, groups).units[name] or {}
            end
            for _, rule in ipairs(rules) do
                -- Validate sparse fields as part of their effective profile,
                -- so inherited interval/stagger dependencies remain meaningful.
                for _, key in ipairs({'spread', 'inaccuracy'}) do
                    if rule.fields[key] ~= nil and rule.fields[key] ~= 'native'
                        and rule.fields[key .. '_tiles'] ~= nil and rule.fields[key .. '_tiles'] ~= 'native' then
                        fail('units.' .. name .. '.near_decorations', 'use only one accuracy/spread unit system')
                    end
                end
                rule.ground = effective(plain[name], rule.fields)
                rule.fortified = effective(fortified[name] or plain[name], rule.fields)
                rule.fields = nil
            end
            result.units[name] = result.units[name] or {}
            result.units[name].near_decorations = rules
        end
    end
    return result
end


-- stance_targets: a human player's engine picks its own targets by its troop's stance - stand
-- ground none (orders only), defensive enemy units, aggressive enemy buildings. On by default
-- for catapults and trebuchets; a profile can set it either way.
local STANCE_TARGETERS = { Catapult = true, Trebuchet = true }
function M.stance_targets(name, profile)
    if profile.stance_targets ~= nil then return profile.stance_targets == true end
    return STANCE_TARGETERS[name] == true
end

-- carcass_vs_units: an engine throws a cow, while its owner has one, at a person or an animal it
-- chose by itself. On by default for catapults and trebuchets; nothing happens for other units.
function M.carcass_vs_units(name, profile)
    if profile.carcass_vs_units ~= nil then return profile.carcass_vs_units == true end
    return STANCE_TARGETERS[name] == true
end
M.HARD_TARGETS = { Catapult = true, Trebuchet = true, Mangonel = true, ['Siege tent'] = true,
    ['Siege tower'] = true, ['Battering ram'] = true, ['Portable shield'] = true,
    ['Tower ballista'] = true, ['Fire ballista'] = true }

return M
