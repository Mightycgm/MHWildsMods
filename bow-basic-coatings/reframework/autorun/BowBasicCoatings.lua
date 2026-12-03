-- BowBasicCoatings.lua
-- Monster Hunter Wilds REFramework Mod
-- Enables basic coatings (Close-range, Power, Pierce) on all bows.
-- Preserves native support for status coatings (Sleep, Paralysis, Poison, Blast, Exhaust).

local config_file_path = "BowBasicCoatings.json"

local config = {
    enable_close_range = true, -- 接撃ビン
    enable_power = true,       -- 強撃ビン
    enable_pierce = true,      -- 貫通ビン
}

local function merge_tables(target, source)
    if not source then return end
    for k, v in pairs(source) do
        if type(v) == "table" and type(target[k]) == "table" then
            merge_tables(target[k], v)
        else
            target[k] = v
        end
    end
end

local loaded_config = json.load_file(config_file_path)
if loaded_config then
    merge_tables(config, loaded_config)
end

local function save_config()
    json.dump_file(config_file_path, config)
end

re.on_config_save(function()
    save_config()
end)

-- Bottle Type resolution
local bottle_types = {
    NONE = 0,
    CLOSE = 1,     -- 接撃 (Close-range)
    STRONG = 2,    -- 強撃 (Power)
    PENETRATE = 3, -- 貫通 (Pierce)
    PARALYSE = 4,
    POISON = 5,
    SLEEP = 6,
    BLAST = 7,
    STAMINA = 8,
}

local bottle_type_enum = sdk.find_type_definition("app.Wp11Def.BOTTLE_TYPE")
if bottle_type_enum then
    local fields = bottle_type_enum:get_fields()
    if fields then
        for _, field in ipairs(fields) do
            if field:is_static() then
                local fname = field:get_name()
                local fval = field:get_data(nil)
                if fname == "CLOSE" or fname == "CLOSE_RANGE" then
                    bottle_types.CLOSE = fval
                elseif fname == "STRONG" or fname == "POWER" then
                    bottle_types.STRONG = fval
                elseif fname == "PENETRATE" or fname == "PIERCE" then
                    bottle_types.PENETRATE = fval
                elseif fname == "PARALYSE" or fname == "PARALYSIS" then
                    bottle_types.PARALYSE = fval
                elseif fname == "POISON" then
                    bottle_types.POISON = fval
                elseif fname == "SLEEP" then
                    bottle_types.SLEEP = fval
                elseif fname == "BLAST" then
                    bottle_types.BLAST = fval
                elseif fname == "STAMINA" or fname == "EXHAUST" then
                    bottle_types.STAMINA = fval
                end
            end
        end
    end
end

-- Helper to check if a bottle type is a target basic coating
local function is_target_basic_bottle(b_type)
    if config.enable_close_range and b_type == bottle_types.CLOSE then
        return true
    end
    if config.enable_power and b_type == bottle_types.STRONG then
        return true
    end
    if config.enable_pierce and b_type == bottle_types.PENETRATE then
        return true
    end
    return false
end

-- Helper to check if a hunter belongs to the local master player
local function is_master_player(hunter)
    if not hunter then return false end
    local ok1, is_master = pcall(function() return hunter:get_IsMaster() end)
    local ok2, is_user = pcall(function() return hunter:get_IsUserControl() end)
    if ok1 and ok2 then
        return is_master and is_user
    end
    return true
end

-- Safely get a field on an REManagedObject only if the field exists
local function safe_get_field(obj, field_name)
    if not obj then return nil end
    local td = obj:get_type_definition()
    if not td then return nil end
    local f = td:get_field(field_name)
    if not f then return nil end
    local ok, res = pcall(function() return obj:get_field(field_name) end)
    if ok and res ~= nil then return res end
    local ok2, res2 = pcall(function() return f:get_data(obj) end)
    if ok2 then return res2 end
    return nil
end

-- Safely set a field on an REManagedObject only if the field exists
local function safe_set_field(obj, field_name, value)
    if not obj then return false end
    local td = obj:get_type_definition()
    if not td then return false end
    local f = td:get_field(field_name)
    if not f then return false end
    local ok = pcall(function() obj:set_field(field_name, value) end)
    return ok
end

-- Safely set CanLoading on BowBottleInfo
local function set_can_loading(info, value)
    if not info then return false end
    local s1 = safe_set_field(info, "<CanLoading>k__BackingField", value)
    local s2 = pcall(function() info:call("set_CanLoading", value) end)
    local s3 = pcall(function() info:call("set_CanLoading(System.Boolean)", value) end)
    return s1 or s2 or s3
end

-- Safely get CanLoading from BowBottleInfo
local function get_can_loading(info)
    if not info then return nil end
    local val = safe_get_field(info, "<CanLoading>k__BackingField")
    if type(val) == "boolean" then return val end
    local ok, res = pcall(function() return info:call("get_CanLoading") end)
    if ok and type(res) == "boolean" then return res end
    return nil
end

-- Extract all elements from an array or list as a standard 1-indexed Lua table
local function get_container_elements(c)
    if not c then return {} end
    local managed = sdk.to_managed_object(c)
    if not managed then return {} end

    -- Array get_elements()
    local ok_elem, elems = pcall(function() return managed:get_elements() end)
    if ok_elem and type(elems) == "table" and #elems > 0 then
        return elems
    end

    -- List get_Count / get_Item
    local count = 0
    local ok_cnt, c_res = pcall(function() return managed:call("get_Count") end)
    if ok_cnt and type(c_res) == "number" and c_res > 0 then
        count = c_res
    else
        local ok_cnt2, c_res2 = pcall(function() return managed:get_Count() end)
        if ok_cnt2 and type(c_res2) == "number" and c_res2 > 0 then
            count = c_res2
        end
    end
    if count > 0 then
        local list_items = {}
        for i = 0, count - 1 do
            local it = nil
            local ok_it, it_res = pcall(function() return managed:call("get_Item", i) end)
            if ok_it and it_res then
                it = it_res
            else
                pcall(function() it = managed:get_Item(i) end)
            end
            if it then
                table.insert(list_items, it)
            end
        end
        return list_items
    end

    -- Array Length / get_element
    local len = 0
    local ok_l, l_res = pcall(function() return managed:call("get_Length") end)
    if ok_l and type(l_res) == "number" and l_res > 0 then
        len = l_res
    else
        local ok_l2, l_res2 = pcall(function() return managed:get_size() end)
        if ok_l2 and type(l_res2) == "number" and l_res2 > 0 then
            len = l_res2
        end
    end
    if len > 0 then
        local arr_items = {}
        for i = 0, len - 1 do
            local ok_it, it = pcall(function() return managed:get_element(i) end)
            if ok_it and it then
                table.insert(arr_items, it)
            end
        end
        return arr_items
    end

    return {}
end

local dumped_container_log = false

-- Apply CanLoading = true to basic coating elements
local function apply_can_loading_to_infos(raw_infos)
    if not raw_infos then return false end
    local elems = get_container_elements(raw_infos)
    local count = #elems
    if count == 0 then return false end

    local modified = false
    local target_indices = {}

    -- In MH Wilds BOTTLE_TYPE:
    -- 0: NONE, 1: CLOSE, 2: STRONG, 3: PENETRATE, 4..8: STATUS
    if count >= 9 then
        -- 1-based index in elems:
        -- elems[1] = NONE (0)
        -- elems[2] = CLOSE (1)
        -- elems[3] = STRONG (2)
        -- elems[4] = PENETRATE (3)
        if config.enable_close_range then target_indices[2] = true end
        if config.enable_power then target_indices[3] = true end
        if config.enable_pierce then target_indices[4] = true end
    elseif count == 8 then
        -- 0 = CLOSE (elems[1])
        if config.enable_close_range then target_indices[1] = true end
        if config.enable_power then target_indices[2] = true end
        if config.enable_pierce then target_indices[3] = true end
    end

    if not dumped_container_log then
        dumped_container_log = true
        local log_items = {}
        for i, info in ipairs(elems) do
            local cur = get_can_loading(info)
            table.insert(log_items, string.format("[%d]=%s", i, tostring(cur)))
        end
        log.info("[BowBasicCoatings] BottleInfos count=" .. count .. ": " .. table.concat(log_items, ", "))
    end

    for idx, enable in pairs(target_indices) do
        if enable and idx <= count and idx >= 1 then
            local info = elems[idx]
            if info then
                local cur = get_can_loading(info)
                if cur ~= true then
                    set_can_loading(info, true)
                    modified = true
                end
            end
        end
    end

    return modified
end

-- Refresh bottle pouch and HUD on cHunterWp11Handling
local function refresh_wp11_pouch(wp11)
    if not wp11 then return end
    local td = wp11:get_type_definition()
    local methods = {"setBottleInfo", "onSetupBottleInfo", "copyBowBottlePouch", "initBowBottleOrder", "updateBottleList", "resetBottlePouch"}
    for _, name in ipairs(methods) do
        local m = td:get_method(name)
        if m then
            pcall(function() m:call(wp11) end)
        end
    end
end

-- Process cHunterWp11Handling instance
local function process_wp11_handling(wp11)
    if not wp11 then return end
    local hunter = safe_get_field(wp11, "_Hunter")
    if not hunter and wp11.get_Hunter then
        pcall(function() hunter = wp11:get_Hunter() end)
    end
    if hunter and not is_master_player(hunter) then
        return
    end

    local infos = nil
    pcall(function() infos = wp11:get_BottleInfos() end)
    if not infos then
        infos = safe_get_field(wp11, "<BottleInfos>k__BackingField")
    end

    local init_infos = safe_get_field(wp11, "_InitialBottleInfos")

    local m1 = apply_can_loading_to_infos(infos)
    local m2 = apply_can_loading_to_infos(init_infos)

    if m1 or m2 then
        log.info("[BowBasicCoatings] Enabled basic coatings on equipped Bow!")
        refresh_wp11_pouch(wp11)
    end
end

-- Hook 1: app.WeaponUtil.getBowBottleInfo
local weapon_util = sdk.find_type_definition("app.WeaponUtil")
if weapon_util then
    local methods = weapon_util:get_methods() or {}
    for _, m in ipairs(methods) do
        if m:get_name() == "getBowBottleInfo" then
            log.info("[BowBasicCoatings] Hooking WeaponUtil.getBowBottleInfo")
            sdk.hook(m,
                function(args) end,
                function(retval)
                    if retval then
                        apply_can_loading_to_infos(retval)
                    end
                    return retval
                end
            )
        end
    end
end

-- Hook 2: cHunterWp11Handling.onSetupBottleInfo
local wp11_typedef = sdk.find_type_definition("app.cHunterWp11Handling")
if wp11_typedef then
    local setup_any_method = wp11_typedef:get_method("onSetupBottleInfo")
    if setup_any_method then
        log.info("[BowBasicCoatings] Hooking cHunterWp11Handling.onSetupBottleInfo")
        sdk.hook(setup_any_method,
            function(args)
                local self = sdk.to_managed_object(args[2])
                if self then
                    local thread_storage = thread.get_hook_storage()
                    if thread_storage then
                        thread_storage["last_wp11"] = self
                    end
                end
            end,
            function(retval)
                local thread_storage = thread.get_hook_storage()
                local self = thread_storage and thread_storage["last_wp11"]
                if self then
                    process_wp11_handling(self)
                end
                return retval
            end
        )
    end

    -- Hook 3: checkEnableSetBottle(app.Wp11Def.BOTTLE_TYPE)
    local check_method = wp11_typedef:get_method("checkEnableSetBottle")
    if check_method then
        log.info("[BowBasicCoatings] Hooking cHunterWp11Handling.checkEnableSetBottle")
        sdk.hook(check_method,
            function(args)
                local b_type = sdk.to_int64(args[3]) & 0xFFFFFFFF
                if is_target_basic_bottle(b_type) then
                    local self = sdk.to_managed_object(args[2])
                    local hunter = self and (safe_get_field(self, "_Hunter") or (self.get_Hunter and self:get_Hunter()))
                    if not hunter or is_master_player(hunter) then
                        local thread_storage = thread.get_hook_storage()
                        if thread_storage then
                            thread_storage["force_enable_bottle"] = true
                        end
                    end
                end
            end,
            function(retval)
                local thread_storage = thread.get_hook_storage()
                if thread_storage and thread_storage["force_enable_bottle"] then
                    thread_storage["force_enable_bottle"] = nil
                    return sdk.to_ptr(true)
                end
                return retval
            end
        )
    end
end

-- Periodic refresh to update pouch if weapon is drawn or active in area
local last_check_time = 0
re.on_frame(function()
    local now = os.clock()
    if now - last_check_time < 0.3 then return end
    last_check_time = now

    local player_mgr = sdk.get_managed_singleton("app.PlayerManager")
    if not player_mgr then return end
    local master_player = player_mgr:getMasterPlayer()
    if not master_player then return end
    local hunter = master_player:get_Character()
    if not hunter then return end

    local wp_type = hunter:get_WeaponType()
    if wp_type == 11 then
        local weapon_handling = safe_get_field(hunter, "_WeaponHandling")
        if weapon_handling and weapon_handling:get_type_definition():is_a("app.cHunterWp11Handling") then
            process_wp11_handling(weapon_handling)
        end
    end
end)

-- UI Settings Window in REFramework
re.on_draw_ui(function()
    if imgui.tree_node("Bow Basic Coatings (ธนูใช้ Coating พื้นฐานทั้งหมด)") then
        imgui.text_colored("MH Wilds - All Bows Basic Coatings Mod", 0xFF66CCFF)
        imgui.text_colored("เปิดให้ธนูทุกคันสามารถใช้ Coating พื้นฐานได้ตามต้องการ", 0xFFAAAAAA)
        imgui.separator()

        local changed = false
        local c1, c2, c3

        c1, config.enable_close_range = imgui.checkbox("Close-range Coating (接撃ビン - ใกล้ชิด)", config.enable_close_range)
        if c1 then changed = true end

        c2, config.enable_power = imgui.checkbox("Power Coating (強撃ビン - พลังโจมตี)", config.enable_power)
        if c2 then changed = true end

        c3, config.enable_pierce = imgui.checkbox("Pierce Coating (貫通ビン - ทะลวง)", config.enable_pierce)
        if c3 then changed = true end

        if changed then
            save_config()
        end

        imgui.spacing()
        imgui.text_colored("* สถานะผิดปกติ (หลับ / อัมพาต / พิษ / ระเบิด) จะคงอยู่เฉพาะธนูที่รองรับตามปกติ ไม่มีการเปลี่ยนแปลง", 0xFF88FF88)

        imgui.tree_pop()
    end
end)
