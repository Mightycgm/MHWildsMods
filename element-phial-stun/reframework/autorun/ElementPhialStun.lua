-- ==============================================================================
-- Element Phial Stun & Impact Buff Mod for Monster Hunter Wilds
-- ==============================================================================

local config_file_path = "ElementPhialStun.json"

local default_config = {
    enabled = true,
    stun_multiplier = 1.2,
    enable_exhaust = true,
    exhaust_multiplier = 1.0,
    element_multiplier = 1.0,
    apply_to_impact_too = true,

    -- Base stun values per phial explosion
    saed_stun = 120.0,
    aed_stun = 120.0,
    followup_stun = 100.0,
    ed_stun = 70.0,
    power_axe_tick_stun = 35.0,
    sword_shield_stun = 50.0,
    general_stun = 80.0,

    saed_exhaust = 40.0,
    aed_exhaust = 45.0,
    followup_exhaust = 35.0,
    ed_exhaust = 30.0,
    power_axe_tick_exhaust = 20.0,
    sword_shield_exhaust = 20.0,
    general_exhaust = 25.0,

    enable_power_axe_ticks = true,
}

local function merge_tables(target, source)
    if type(target) ~= "table" or type(source) ~= "table" then return end
    for k, v in pairs(source) do
        if type(v) == "table" and type(target[k] or false) == "table" then
            merge_tables(target[k], v)
        else
            target[k] = v
        end
    end
end

local config = {}
merge_tables(config, default_config)

local saved_config = json.load_file(config_file_path)
if saved_config then
    merge_tables(config, saved_config)
end

local function save_config()
    json.dump_file(config_file_path, config)
end

re.on_config_save(save_config)

-- ------------------------------------------------------------------------------
-- Helper: Get Local Master Hunter Character & Weapon
-- ------------------------------------------------------------------------------
local function get_master_hunter()
    local ok, hunter = pcall(function()
        local player_manager = sdk.get_managed_singleton("app.PlayerManager")
        if not player_manager then return nil end
        local player_info = player_manager:getMasterPlayer()
        if not player_info then return nil end
        return player_info:get_Character()
    end)
    if ok then return hunter else return nil end
end

-- ------------------------------------------------------------------------------
-- Engine Shell Hook: Redirect Element Collider to Grenade (Impact) Collider
-- ------------------------------------------------------------------------------
local wp09_shell_type = sdk.find_type_definition("app.mcShellPlWp09")
if wp09_shell_type then
    local on_setup = wp09_shell_type:get_method("onSetup")
    if on_setup then
        sdk.hook(on_setup, function(args)
            if not config.enabled then return end
            local this = sdk.to_managed_object(args[2])
            if not this then return end

            local param = this:get_field("_Param")
            if param then
                local g_oc = param:get_field("_OverChargedGrenadeColID")
                local g_cd = param:get_field("_ComboDischarge_GrenadeColID")
                local g_cd_oc = param:get_field("_ComboDischarge_OC_GrenadeColID")

                -- Remap element collider IDs to grenade collider IDs
                if g_oc then
                    pcall(function() param:set_field("_AttrColID", g_oc) end)
                    pcall(function() param:set_field("_OverChargedAttrColID", g_oc) end)
                end
                if g_cd then
                    pcall(function() param:set_field("_ComboDischarge_AttrColID", g_cd) end)
                end
                if g_cd_oc then
                    pcall(function() param:set_field("_ComboDischarge_OC_AttrColID", g_cd_oc) end)
                end

                -- Force BinType to Grenade (0) to enable stun pipeline
                pcall(function() this:set_field("_BinType", 0) end)
                pcall(function() this._BinType = 0 end)
            end
        end, nil)
    end
end

-- ------------------------------------------------------------------------------
-- Core Hit Processing
-- ------------------------------------------------------------------------------
local function process_charge_blade_hit(hit_info, source_tag, calling_hunter)
    if not config.enabled then return end
    if not hit_info then return end

    local master_hunter = calling_hunter or get_master_hunter()
    if not master_hunter then return end

    local wp_type = -1
    pcall(function() wp_type = master_hunter:get_WeaponType() end)
    if wp_type ~= 9 then return end -- 9 = Charge Blade

    local attack_data = hit_info:get_field("<AttackData>k__BackingField")
    if not attack_data then return end

    local damage_attack_data = hit_info:get_field("<DamageAttackData>k__BackingField")

    local attack_owner = hit_info:get_field("<AttackOwner>k__BackingField")
    local owner_tag = attack_owner and attack_owner:get_Tag() or ""
    local owner_name = attack_owner and attack_owner:get_Name() or ""

    local is_shell = (source_tag == "mcShellColHit") 
        or string.find(owner_tag, "Shell") 
        or string.find(owner_name, "Shell") 
        or string.find(owner_name, "Wp09")

    local attack_index_obj = hit_info:get_field("<AttackIndex>k__BackingField")
    local attack_index = -1
    if attack_index_obj then
        pcall(function() attack_index = attack_index_obj._Index end)
    end

    local base_stun = config.general_stun
    local base_exhaust = config.general_exhaust
    local base_attr_rate = 2.0

    if attack_index == 20 or attack_index == 7 or attack_index == 8 then
        base_stun = config.saed_stun
        base_exhaust = config.saed_exhaust
        base_attr_rate = 6.5
    elseif attack_index == 19 or attack_index == 9 or attack_index == 10 then
        base_stun = config.aed_stun
        base_exhaust = config.aed_exhaust
        base_attr_rate = 3.5
    elseif attack_index == 11 then
        base_stun = config.followup_stun
        base_exhaust = config.followup_exhaust
        base_attr_rate = 2.5
    elseif attack_index == 0 or attack_index == 1 then
        base_stun = config.ed_stun
        base_exhaust = config.ed_exhaust
        base_attr_rate = 2.0
    elseif attack_index >= 2 and attack_index <= 6 then
        base_stun = config.sword_shield_stun
        base_exhaust = config.sword_shield_exhaust
        base_attr_rate = 1.5
    else
        if not is_shell and config.enable_power_axe_ticks then
            base_stun = config.power_axe_tick_stun
            base_exhaust = config.power_axe_tick_exhaust
        end
    end

    local final_stun = base_stun * config.stun_multiplier
    local final_exhaust = base_exhaust * config.exhaust_multiplier

    -- Apply Stun & Exhaust to AttackData
    pcall(function() attack_data:set_field("_StunDamage", final_stun) end)
    pcall(function() attack_data._StunDamage = final_stun end)

    if config.enable_exhaust then
        pcall(function() attack_data:set_field("_StaminaDamage", final_exhaust) end)
        pcall(function() attack_data._StaminaDamage = final_exhaust end)
    end

    -- --------------------------------------------------------------------------
    -- 1. Preserve Severing (ตัดหาง):
    -- We deliberately DO NOT touch _ActionType!
    -- Weapon attacks remain Slash (0) to cut tails normally while dealing KO on head.
    -- --------------------------------------------------------------------------

    -- --------------------------------------------------------------------------
    -- 2. Preserve & Enforce Elemental Damage on Phial Explosions:
    -- Enable _UseStatusAttrPower so weapon's element scales into phials.
    -- --------------------------------------------------------------------------
    if is_shell then
        pcall(function() attack_data:set_field("_UseStatusAttrPower", true) end)
        pcall(function() attack_data._UseStatusAttrPower = true end)

        local current_attr_rate = 0
        pcall(function() current_attr_rate = attack_data:get_field("_StatusAttrRate") or 0 end)
        local target_attr_rate
        if current_attr_rate > 0.001 then
            target_attr_rate = current_attr_rate * (config.element_multiplier or 1.0)
        else
            target_attr_rate = base_attr_rate * (config.element_multiplier or 1.0)
        end
        pcall(function() attack_data:set_field("_StatusAttrRate", target_attr_rate) end)
        pcall(function() attack_data._StatusAttrRate = target_attr_rate end)
    end

    -- Mirror to DamageAttackData if present
    if damage_attack_data then
        pcall(function() damage_attack_data:set_field("_StunDamage", final_stun) end)
        pcall(function() damage_attack_data._StunDamage = final_stun end)
        if config.enable_exhaust then
            pcall(function() damage_attack_data:set_field("_StaminaDamage", final_exhaust) end)
            pcall(function() damage_attack_data._StaminaDamage = final_exhaust end)
        end
        if is_shell then
            pcall(function() damage_attack_data:set_field("_UseStatusAttrPower", true) end)
            pcall(function() damage_attack_data._UseStatusAttrPower = true end)
            local final_rate = attack_data:get_field("_StatusAttrRate") or (base_attr_rate * (config.element_multiplier or 1.0))
            pcall(function() damage_attack_data:set_field("_StatusAttrRate", final_rate) end)
            pcall(function() damage_attack_data._StatusAttrRate = final_rate end)
        end
    end
end

-- ------------------------------------------------------------------------------
-- Hook 1: app.mcShellColHit.evAttackPreProcess (Shell Attacks)
-- ------------------------------------------------------------------------------
local shell_col_hit_type = sdk.find_type_definition("app.mcShellColHit")
if shell_col_hit_type then
    local ev_attack_pre_process = shell_col_hit_type:get_method("evAttackPreProcess(app.HitInfo)")
    if ev_attack_pre_process then
        sdk.hook(ev_attack_pre_process, function(args)
            local hit_info = sdk.to_managed_object(args[3])
            process_charge_blade_hit(hit_info, "mcShellColHit", nil)
        end, nil)
    end
end

-- ------------------------------------------------------------------------------
-- Hook 2: app.HunterCharacter.evHit_AttackPreProcess (Hunter Hit Pipeline)
-- ------------------------------------------------------------------------------
local hunter_character_type = sdk.find_type_definition("app.HunterCharacter")
if hunter_character_type then
    local ev_hit_attack_pre_process = hunter_character_type:get_method("evHit_AttackPreProcess(app.HitInfo)")
    if ev_hit_attack_pre_process then
        sdk.hook(ev_hit_attack_pre_process, function(args)
            local this_hunter = sdk.to_managed_object(args[2])
            if not this_hunter then return end
            local is_master = false
            pcall(function() is_master = this_hunter:get_IsMaster() end)
            if not is_master then return end

            local hit_info = sdk.to_managed_object(args[3])
            process_charge_blade_hit(hit_info, "HunterCharacter", this_hunter)
        end, nil)
    end
end

-- ------------------------------------------------------------------------------
-- UI: REFramework In-Game Menu
-- ------------------------------------------------------------------------------

re.on_draw_ui(function()
    if imgui.tree_node("Element Phial Stun (Charge Blade)") then
        local changed = false
        local c

        c, config.enabled = imgui.checkbox("Enable Mod", config.enabled)
        changed = changed or c

        if config.enabled then
            imgui.spacing()
            imgui.text_colored("Status & Compatibility:", 0xFF66FF66)
            imgui.text("Severing (Tail Cut): PRESERVED (100% Slash)")
            imgui.text("Phial Explosions: DUAL (Element + Stun/KO)")

            imgui.spacing()
            imgui.text_colored("Multipliers:", 0xFF66CCFF)

            c, config.stun_multiplier = imgui.slider_float("Stun (KO) Multiplier", config.stun_multiplier, 0.1, 10.0, "%.2fx")
            changed = changed or c

            c, config.element_multiplier = imgui.slider_float("Phial Element Multiplier", config.element_multiplier or 1.0, 0.1, 5.0, "%.2fx")
            changed = changed or c

            c, config.enable_exhaust = imgui.checkbox("Enable Exhaust (Stamina Damage)", config.enable_exhaust)
            changed = changed or c

            if config.enable_exhaust then
                c, config.exhaust_multiplier = imgui.slider_float("Exhaust Multiplier", config.exhaust_multiplier, 0.1, 5.0, "%.2fx")
                changed = changed or c
            end

            imgui.spacing()
            c, config.enable_power_axe_ticks = imgui.checkbox("Enable Power Axe Mode Stun (Savage Axe)", config.enable_power_axe_ticks)
            changed = changed or c

            imgui.spacing()
            if imgui.tree_node("Action Base Stun Tuning (Per Phial)") then
                imgui.text_colored("AED & Axe Combos:", 0xFFFFFF99)
                c, config.aed_stun = imgui.slider_float("AED Stun (Amped Discharge)", config.aed_stun, 0.0, 500.0, "%.0f")
                changed = changed or c
                c, config.followup_stun = imgui.slider_float("Follow-up Stun", config.followup_stun, 0.0, 500.0, "%.0f")
                changed = changed or c
                c, config.ed_stun = imgui.slider_float("ED1 / ED2 Stun", config.ed_stun, 0.0, 500.0, "%.0f")
                changed = changed or c
                c, config.power_axe_tick_stun = imgui.slider_float("Power Axe Saw Ticks Stun", config.power_axe_tick_stun, 0.0, 200.0, "%.0f")
                changed = changed or c

                imgui.spacing()
                imgui.text_colored("Other Attacks:", 0xFFFFFF99)
                c, config.saed_stun = imgui.slider_float("SAED Stun (Super Amped Discharge)", config.saed_stun, 0.0, 500.0, "%.0f")
                changed = changed or c
                c, config.sword_shield_stun = imgui.slider_float("Sword & Shield Burst Stun", config.sword_shield_stun, 0.0, 300.0, "%.0f")
                changed = changed or c
                c, config.general_stun = imgui.slider_float("General Phial Stun", config.general_stun, 0.0, 300.0, "%.0f")
                changed = changed or c

                if config.enable_exhaust then
                    imgui.spacing()
                    imgui.text_colored("Base Exhaust (Stamina) Values:", 0xFF99FF99)
                    c, config.aed_exhaust = imgui.slider_float("AED Exhaust", config.aed_exhaust, 0.0, 200.0, "%.0f")
                    changed = changed or c
                    c, config.followup_exhaust = imgui.slider_float("Follow-up Exhaust", config.followup_exhaust, 0.0, 200.0, "%.0f")
                    changed = changed or c
                    c, config.ed_exhaust = imgui.slider_float("ED1 / ED2 Exhaust", config.ed_exhaust, 0.0, 200.0, "%.0f")
                    changed = changed or c
                    c, config.power_axe_tick_exhaust = imgui.slider_float("Power Axe Saw Ticks Exhaust", config.power_axe_tick_exhaust, 0.0, 100.0, "%.0f")
                    changed = changed or c
                    c, config.saed_exhaust = imgui.slider_float("SAED Exhaust", config.saed_exhaust, 0.0, 200.0, "%.0f")
                    changed = changed or c
                end

                imgui.tree_pop()
            end

            imgui.spacing()
            c, config.apply_to_impact_too = imgui.checkbox("Also scale Impact Phials with Multipliers", config.apply_to_impact_too)
            changed = changed or c

            imgui.spacing()
            if imgui.button("Reset to Default Values") then
                merge_tables(config, default_config)
                changed = true
            end
        end

        if changed then
            save_config()
        end

        imgui.tree_pop()
    end
end)
