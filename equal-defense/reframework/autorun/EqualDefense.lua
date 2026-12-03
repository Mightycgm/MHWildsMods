-- EqualDefense.lua
-- Gives both Melee and Ranged weapons both Physical (Melee) and Elemental (Ranged) damage reduction.

local re = re
local sdk = sdk
local imgui = imgui
local json = json
local log = log

local CONFIG_PATH = "EqualDefense.json"

local config = {
    enabled = true,
    ranged_gets_phys_def = true,
    melee_gets_elem_def = true,
    player_only = true,
    fallback_phys_multiplier = 0.70,
    fallback_elem_multiplier = 0.70,
}

local function load_config()
    if not json or not json.load_file then return end
    local ok, loaded = pcall(json.load_file, CONFIG_PATH)
    if ok and type(loaded) == "table" then
        for k, v in pairs(loaded) do
            if config[k] ~= nil then
                config[k] = v
            end
        end
    end
end

local function save_config()
    if not json or not json.dump_file then return end
    pcall(json.dump_file, CONFIG_PATH, config)
end

load_config()

local td_stock_damage = sdk.find_type_definition("app.cHunterStockDamage")
local td_weapon_util = sdk.find_type_definition("app.WeaponUtil")

if not td_stock_damage or not td_weapon_util then
    log.error("[EqualDefense] Required types not found!")
    return
end

local fn_calc_damage = td_stock_damage:get_method("calcDamageValue(System.Single)")
local fn_calc_attr_damage = td_stock_damage:get_method("calcAttrDamageValue(System.Single, app.HitDef.ATTR, app.cHunterDamageInfo)")
local fn_is_gunner = td_weapon_util:get_method("isGunnerWeapon(app.WeaponDef.TYPE)")
local fn_is_blade = td_weapon_util:get_method("isBladeWeapon(app.WeaponDef.TYPE)")

if not fn_calc_damage or not fn_calc_attr_damage or not fn_is_gunner or not fn_is_blade then
    log.error("[EqualDefense] Required methods not found!")
    return
end

-- State for scoped weapon-type override during damage calculation
local active_calc_mode = nil -- nil | "physical" | "elemental"
local weapon_check_triggered = false
local calc_stack = {}

-- Live telemetry for UI verification
local stats = {
    phys_hits = 0,
    elem_hits = 0,
    last_phys_mode = "N/A",
    last_elem_mode = "N/A",
}

local function is_target_hunter(stock_damage)
    if not stock_damage then return false, nil end
    local ok_h, hunter = pcall(function() return stock_damage:get_Hunter() end)
    if not ok_h or not hunter then return false, nil end

    if config.player_only then
        local ok_p, is_player = pcall(function()
            return hunter:get_IsMaster() and hunter:get_IsUserControl()
        end)
        if not ok_p or not is_player then return false, nil end
    end

    local ok_w, wp = pcall(function() return hunter:get_Weapon() end)
    if not ok_w or not wp then return false, nil end

    local wp_type = wp._WpType
    if wp_type == nil then return false, nil end

    return true, wp_type
end

-- Hook WeaponUtil.isGunnerWeapon & isBladeWeapon ONLY while inside calcDamageValue / calcAttrDamageValue
sdk.hook(fn_is_gunner, nil, function(retval)
    if active_calc_mode == "physical" then
        weapon_check_triggered = true
        return sdk.to_ptr(false)
    elseif active_calc_mode == "elemental" then
        weapon_check_triggered = true
        return sdk.to_ptr(true)
    end
    return retval
end)

sdk.hook(fn_is_blade, nil, function(retval)
    if active_calc_mode == "physical" then
        weapon_check_triggered = true
        return sdk.to_ptr(true)
    elseif active_calc_mode == "elemental" then
        weapon_check_triggered = true
        return sdk.to_ptr(false)
    end
    return retval
end)

-- Hook physical damage calculation: give Ranged weapons Melee's physical reduction
sdk.hook(fn_calc_damage, function(args)
    local entry = { active = false }
    if config.enabled and config.ranged_gets_phys_def then
        local stock_damage = sdk.to_managed_object(args[2])
        local ok, wp_type = is_target_hunter(stock_damage)
        if ok then
            local prev_mode = active_calc_mode
            active_calc_mode = nil
            local is_gunner = fn_is_gunner:call(nil, wp_type)
            active_calc_mode = prev_mode

            if is_gunner then
                entry.active = true
                entry.prev_mode = active_calc_mode
                entry.prev_triggered = weapon_check_triggered
                active_calc_mode = "physical"
                weapon_check_triggered = false
            end
        end
    end
    table.insert(calc_stack, entry)
end, function(retval)
    local entry = table.remove(calc_stack)
    if entry and entry.active then
        local triggered = weapon_check_triggered
        active_calc_mode = entry.prev_mode
        weapon_check_triggered = entry.prev_triggered

        stats.phys_hits = stats.phys_hits + 1
        if triggered then
            stats.last_phys_mode = "Native (Melee formula)"
        else
            stats.last_phys_mode = string.format("Fallback (x%.2f)", config.fallback_phys_multiplier)
            local dmg = sdk.to_float(retval)
            return sdk.float_to_ptr(dmg * config.fallback_phys_multiplier)
        end
    end
    return retval
end)

-- Hook elemental damage calculation: give Melee weapons Ranged's elemental reduction
sdk.hook(fn_calc_attr_damage, function(args)
    local entry = { active = false }
    if config.enabled and config.melee_gets_elem_def then
        local stock_damage = sdk.to_managed_object(args[2])
        local ok, wp_type = is_target_hunter(stock_damage)
        if ok then
            local prev_mode = active_calc_mode
            active_calc_mode = nil
            local is_blade = fn_is_blade:call(nil, wp_type)
            active_calc_mode = prev_mode

            if is_blade then
                entry.active = true
                entry.prev_mode = active_calc_mode
                entry.prev_triggered = weapon_check_triggered
                active_calc_mode = "elemental"
                weapon_check_triggered = false
            end
        end
    end
    table.insert(calc_stack, entry)
end, function(retval)
    local entry = table.remove(calc_stack)
    if entry and entry.active then
        local triggered = weapon_check_triggered
        active_calc_mode = entry.prev_mode
        weapon_check_triggered = entry.prev_triggered

        stats.elem_hits = stats.elem_hits + 1
        if triggered then
            stats.last_elem_mode = "Native (Ranged formula)"
        else
            stats.last_elem_mode = string.format("Fallback (x%.2f)", config.fallback_elem_multiplier)
            local dmg = sdk.to_float(retval)
            return sdk.float_to_ptr(dmg * config.fallback_elem_multiplier)
        end
    end
    return retval
end)

-- REFramework UI
re.on_draw_ui(function()
    if imgui.tree_node("Equal Defense (Less Phys + Less Elem for All)") then
        local changed, any_changed = false, false

        changed, config.enabled = imgui.checkbox("Enabled", config.enabled)
        any_changed = any_changed or changed

        changed, config.ranged_gets_phys_def = imgui.checkbox("Ranged gets Less Phys. Damage Taken (Melee mitigation)", config.ranged_gets_phys_def)
        any_changed = any_changed or changed

        changed, config.melee_gets_elem_def = imgui.checkbox("Melee gets Less Elem. Damage Taken (Ranged mitigation)", config.melee_gets_elem_def)
        any_changed = any_changed or changed

        changed, config.player_only = imgui.checkbox("Player Only (ignore NPCs)", config.player_only)
        any_changed = any_changed or changed

        if imgui.tree_node("Fallback Multipliers (if native check not called)") then
            changed, config.fallback_phys_multiplier = imgui.slider_float("Ranged Physical Multiplier", config.fallback_phys_multiplier, 0.50, 1.00, "%.2f")
            any_changed = any_changed or changed

            changed, config.fallback_elem_multiplier = imgui.slider_float("Melee Elemental Multiplier", config.fallback_elem_multiplier, 0.50, 1.00, "%.2f")
            any_changed = any_changed or changed
            imgui.tree_pop()
        end

        imgui.separator()
        imgui.text(string.format("Physical hits mitigated (Ranged): %d (%s)", stats.phys_hits, stats.last_phys_mode))
        imgui.text(string.format("Elemental hits mitigated (Melee): %d (%s)", stats.elem_hits, stats.last_elem_mode))

        if any_changed then
            save_config()
        end
        imgui.tree_pop()
    end
end)
