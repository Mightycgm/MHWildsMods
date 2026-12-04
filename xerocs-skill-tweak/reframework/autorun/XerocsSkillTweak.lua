local is_first_load = true
local is_dynamically_initialized = false

-- Font / CJK / Unicode handler
local has_catlib, Core = pcall(require, "_CatLib")
local FontUtils = nil
local LibConf = nil
if has_catlib then
    pcall(function() FontUtils = require("_CatLib.font") end)
    pcall(function() LibConf = require("_CatLib.config") end)
end

local colors = {
    blue_64        = 1078276140,
    blue_128       = 2152017964,
    blue_192       = 3225759788,
    blue_255       = 4282724396,
    red_64         = 1076636741,
    red_128        = 2150378565,
    red_192        = 3224120389,
    red_255        = 4281084997,
    warning        = 427825559,
    yellow         = 4278253311,
    gold           = 4278242559,
    green          = 4283743538,
    cyan           = 4294950672,
    gray           = 3233857728,
    dark_gray      = 2155905152,
    weapon_header  = 4281561087,
    armor_header   = 4293967872,
}

local ui_state = {
    is_window_open = false,
    search_query = "",
    view_mode = "weapon", -- default to "weapon" for clean focused view
    font_size = 20,       -- Crisp, compact default size
}

-- Registry of all skills: key -> skill_def
local skills = {}
local weapon_skills_order = {}
local armor_skills_order = {}

-- Helper to register skills with clean, concise parameter labels
local function register_known_skill(def)
    def.is_custom = false
    def.error = false
    def.update = false
    if def.enabled == nil then def.enabled = false end
    if not def.labels then def.labels = {} end
    if not def.units then def.units = {} end
    if not def.mins then def.mins = {} end
    if not def.maxs then def.maxs = {} end
    if not def.default_max_values then
        def.default_max_values = {0, 0, 0, 0}
        if def.lvl and #def.lvl > 0 then
            local max_l = def.lvl[#def.lvl]
            if max_l.default_values then
                for idx = 1, 4 do
                    def.default_max_values[idx] = max_l.default_values[idx] or 0
                end
            end
        end
    end

    -- Determine how many sliders are active
    local max_active = 0
    for i = 1, #def.slider_values do
        if def.slider_values[i] ~= 0 then max_active = i end
    end
    for _, l in ipairs(def.lvl) do
        for i = 1, #l.default_values do
            if l.default_values[i] ~= 0 and i > max_active then max_active = i end
        end
    end
    if max_active == 0 then max_active = 1 end
    def.active_slider_count = max_active

    -- Fill missing labels, bounds, and units
    for i = 1, 4 do
        if not def.labels[i] then def.labels[i] = "Effect " .. i end
        if not def.units[i] then def.units[i] = (def.slider_values[i] >= 50 and "%d%%" or "%d") end
        if not def.mins[i] then
            def.mins[i] = (def.slider_values[i] < 0 and def.slider_values[i] * 3 or 0)
        end
        if not def.maxs[i] then
            def.maxs[i] = math.max(200, def.slider_values[i] * 3)
        end
    end

    skills[def.key] = def
    if def.category == "weapon" then
        table.insert(weapon_skills_order, def.key)
    else
        table.insert(armor_skills_order, def.key)
    end
end

--------------------------------------------------------------------------------
-- 1. AUTHENTIC WEAPON SKILLS (CONCISE LABELS, NO CLUTTER)
--------------------------------------------------------------------------------

register_known_skill({
    key = "artillery",
    name = "Artillery",
    category = "weapon",
    slider_values = {15, 200, 9, 130},
    labels = {
        "Shelling Dmg",
        "Wyvern Fire CD",
        "Explosive Atk",
        "Sticky Ammo"
    },
    units = {"+%d%%", "-%ds", "+%d", "%d%%"},
    mins = {0, 0, 0, 100},
    maxs = {100, 1000, 100, 1000},
    lvl = {
        { index = 248, _Index = 269, default_values = {5, 120, 3, 110} },
        { index = 249, _Index = 270, default_values = {10, 150, 6, 120} },
        { index = 250, _Index = 271, default_values = {15, 200, 9, 130} },
    }
})

register_known_skill({
    key = "focus",
    name = "Focus",
    category = "weapon",
    slider_values = {120, 85, 3, 110},
    labels = {
        "Gauge Fill Rate",
        "Charge Time",
        "Charge Level",
        "Strike Speed"
    },
    units = {"%d%%", "%d%%", "+%d", "%d%%"},
    mins = {100, 1, 1, 100},
    maxs = {1000, 100, 10, 1000},
    lvl = {
        { index = 233, _Index = 254, default_values = {105, 95, 1, 105} },
        { index = 234, _Index = 255, default_values = {110, 90, 2, 107} },
        { index = 235, _Index = 256, default_values = {120, 85, 3, 110} },
    }
})

register_known_skill({
    key = "slugger",
    name = "Slugger",
    category = "weapon",
    slider_values = {140, 0, 0, 0},
    labels = {
        "Stun / KO Power",
        "Exhaust Buildup",
        "Unused",
        "Unused"
    },
    units = {"%d%%", "%d%%", "%d", "%d"},
    mins = {100, 0, 0, 0},
    maxs = {1000, 500, 100, 100},
    lvl = {
        { index = 242, _Index = 263, default_values = {120, 0, 0, 0} },
        { index = 243, _Index = 264, default_values = {130, 0, 0, 0} },
        { index = 244, _Index = 265, default_values = {140, 0, 0, 0} },
    }
})

register_known_skill({
    key = "mindseye",
    name = "Mind's Eye",
    category = "weapon",
    slider_values = {100, 130, 0, 0},
    labels = {
        "Deflect Prevent",
        "Hard Spot Dmg",
        "Unused",
        "Unused"
    },
    units = {"%d%%", "%d%%", "%d", "%d"},
    mins = {50, 100, 0, 0},
    maxs = {100, 1000, 100, 100},
    lvl = {
        { index = 98,  _Index = 110, default_values = {50, 110, 0, 0} },
        { index = 99,  _Index = 111, default_values = {100, 115, 0, 0} },
        { index = 100, _Index = 112, default_values = {100, 130, 0, 0} },
    }
})

register_known_skill({
    key = "quicksheathe",
    name = "Quick Sheathe",
    category = "armor",
    slider_values = {140, 0, 0, 0},
    labels = {
        "Sheathing Speed",
        "Unused",
        "Unused",
        "Unused"
    },
    units = {"%d%%", "%d", "%d", "%d"},
    mins = {100, 0, 0, 0},
    maxs = {1000, 100, 100, 100},
    lvl = {
        { index = 297, _Index = 320, default_values = {110, 0, 0, 0} },
        { index = 298, _Index = 321, default_values = {120, 0, 0, 0} },
        { index = 299, _Index = 322, default_values = {140, 0, 0, 0} },
    }
})

register_known_skill({
    key = "normalshots",
    name = "Normal Shots",
    category = "weapon",
    slider_values = {105, 105, 0, 0},
    labels = {
        "Normal Ammo Dmg",
        "Rapid Normal Dmg",
        "Unused",
        "Unused"
    },
    units = {"%d%%", "%d%%", "%d", "%d"},
    mins = {100, 100, 0, 0},
    maxs = {500, 500, 100, 100},
    lvl = {
        { index = 105, _Index = 117, default_values = {105, 105, 0, 0} },
    }
})

register_known_skill({
    key = "pierceshots",
    name = "Pierce Shots",
    category = "weapon",
    slider_values = {105, 105, 0, 0},
    labels = {
        "Pierce Ammo Dmg",
        "Rapid Pierce Dmg",
        "Unused",
        "Unused"
    },
    units = {"%d%%", "%d%%", "%d", "%d"},
    mins = {100, 100, 0, 0},
    maxs = {500, 500, 100, 100},
    lvl = {
        { index = 106, _Index = 120, default_values = {105, 105, 0, 0} },
    }
})

register_known_skill({
    key = "spreadshots",
    name = "Spread Shots",
    category = "weapon",
    slider_values = {105, 105, 0, 0},
    labels = {
        "Spread Ammo Dmg",
        "Rapid Spread Dmg",
        "Unused",
        "Unused"
    },
    units = {"%d%%", "%d%%", "%d", "%d"},
    mins = {100, 100, 0, 0},
    maxs = {500, 500, 100, 100},
    lvl = {
        { index = 107, _Index = 123, default_values = {105, 105, 0, 0} },
    }
})

register_known_skill({
    key = "rapidfireup",
    name = "Rapid Fire Up",
    category = "weapon",
    slider_values = {105, 0, 0, 0},
    labels = {
        "Rapid Fire Dmg",
        "Unused",
        "Unused",
        "Unused"
    },
    units = {"%d%%", "%d", "%d", "%d"},
    mins = {100, 0, 0, 0},
    maxs = {500, 100, 100, 100},
    lvl = {
        { index = 111, _Index = 129, default_values = {105, 0, 0, 0} },
    }
})

register_known_skill({
    key = "specialammoboost",
    name = "Special Ammo Boost",
    category = "weapon",
    slider_values = {120, 120, 0, 0},
    labels = {
        "Special Ammo Dmg",
        "Gauge Recovery",
        "Unused",
        "Unused"
    },
    units = {"%d%%", "%d%%", "%d", "%d"},
    mins = {100, 100, 0, 0},
    maxs = {1000, 1000, 100, 100},
    lvl = {
        { index = 112, _Index = 132, default_values = {110, 110, 0, 0} },
        { index = 113, _Index = 133, default_values = {120, 120, 0, 0} },
    }
})

register_known_skill({
    key = "openingshot",
    name = "Opening Shot",
    category = "weapon",
    slider_values = {15, 15, 110, 110},
    labels = {
        "First Shot Dmg",
        "Special Shot Dmg",
        "Atk Multiplier",
        "Extra Multiplier"
    },
    units = {"+%d%%", "+%d%%", "%d%%", "%d%%"},
    mins = {0, 0, 100, 100},
    maxs = {100, 100, 500, 500},
    lvl = {
        { index = 118, _Index = 139, default_values = {5, 5, 110, 110} },
        { index = 119, _Index = 140, default_values = {10, 10, 110, 110} },
        { index = 120, _Index = 141, default_values = {15, 15, 110, 110} },
    }
})

register_known_skill({
    key = "tetradshot",
    name = "Tetrad Shot",
    category = "weapon",
    slider_values = {12, 10, 105, 105},
    labels = {
        "Proc Rate Bonus",
        "Burst Hit Count",
        "Primary Ammo Dmg",
        "Secondary Ammo Dmg"
    },
    units = {"%d", "%d", "%d%%", "%d%%"},
    mins = {0, 0, 100, 100},
    maxs = {100, 100, 500, 500},
    lvl = {
        { index = 121, _Index = 142, default_values = {8, 3, 105, 105} },
        { index = 122, _Index = 143, default_values = {10, 6, 105, 105} },
        { index = 123, _Index = 144, default_values = {12, 10, 105, 105} },
    }
})

register_known_skill({
    key = "flayer",
    name = "Flayer",
    category = "armor",
    slider_values = {130, 200, 0, 0},
    labels = {
        "Wound Damage",
        "Wound Gauge Rate",
        "Unused",
        "Unused"
    },
    units = {"%d%%", "%d%%", "%d", "%d"},
    mins = {100, 50, 0, 0},
    maxs = {500, 1000, 100, 100},
    lvl = {
        { index = 218, _Index = 239, default_values = {105, 100, 0, 0} },
        { index = 219, _Index = 240, default_values = {110, 120, 0, 0} },
        { index = 220, _Index = 241, default_values = {115, 140, 0, 0} },
        { index = 221, _Index = 242, default_values = {120, 170, 0, 0} },
        { index = 222, _Index = 243, default_values = {130, 200, 0, 0} },
    }
})

--------------------------------------------------------------------------------
-- 2. AUTHENTIC ARMOR SKILLS (CONCISE LABELS, NO CLUTTER)
--------------------------------------------------------------------------------

register_known_skill({
    key = "attackboost",
    name = "Attack Boost",
    category = "weapon",
    slider_values = {104, 9, 0, 0},
    labels = {
        "Atk Multiplier (Lv4+)",
        "Flat Attack Bonus",
        "Unused",
        "Unused"
    },
    units = {"%d%%", "+%d", "%d", "%d"},
    mins = {100, 0, 0, 0},
    maxs = {500, 1000, 100, 100},
    lvl = {
        { index = 1, _Index = 1, default_values = {100, 3, 0, 0} },
        { index = 2, _Index = 2, default_values = {100, 5, 0, 0} },
        { index = 3, _Index = 3, default_values = {100, 7, 0, 0} },
        { index = 4, _Index = 4, default_values = {102, 8, 0, 0} },
        { index = 5, _Index = 5, default_values = {104, 9, 0, 0} },
    }
})

register_known_skill({
    key = "criticaleye",
    name = "Critical Eye",
    category = "weapon",
    slider_values = {20, 0, 0, 0},
    labels = {
        "Affinity (Crit Rate)",
        "Unused",
        "Unused",
        "Unused"
    },
    units = {"+%d%%", "%d", "%d", "%d"},
    mins = {0, 0, 0, 0},
    maxs = {100, 100, 100, 100},
    lvl = {
        { index = 32, _Index = 34, default_values = {4, 0, 0, 0} },
        { index = 33, _Index = 35, default_values = {8, 0, 0, 0} },
        { index = 34, _Index = 36, default_values = {12, 0, 0, 0} },
        { index = 35, _Index = 37, default_values = {16, 0, 0, 0} },
        { index = 36, _Index = 38, default_values = {20, 0, 0, 0} },
    }
})

register_known_skill({
    key = "criticalboost",
    name = "Critical Boost",
    category = "weapon",
    slider_values = {140, 0, 0, 0},
    labels = {
        "Critical Hit Dmg",
        "Unused",
        "Unused",
        "Unused"
    },
    units = {"%d%%", "%d", "%d", "%d"},
    mins = {125, 0, 0, 0},
    maxs = {300, 100, 100, 100},
    lvl = {
        { index = 27, _Index = 29, default_values = {128, 0, 0, 0} },
        { index = 28, _Index = 30, default_values = {131, 0, 0, 0} },
        { index = 29, _Index = 31, default_values = {134, 0, 0, 0} },
        { index = 30, _Index = 32, default_values = {137, 0, 0, 0} },
        { index = 31, _Index = 33, default_values = {140, 0, 0, 0} },
    }
})

register_known_skill({
    key = "weaknessexploit",
    name = "Weakness Exploit",
    category = "armor",
    slider_values = {30, 20, 0, 0},
    labels = {
        "Weak Spot Crit",
        "Wound Extra Crit",
        "Unused",
        "Unused"
    },
    units = {"+%d%%", "+%d%%", "%d", "%d"},
    mins = {0, 0, 0, 0},
    maxs = {100, 100, 100, 100},
    lvl = {
        { index = 40, _Index = 42, default_values = {5, 3, 0, 0} },
        { index = 41, _Index = 43, default_values = {10, 5, 0, 0} },
        { index = 42, _Index = 44, default_values = {15, 10, 0, 0} },
        { index = 43, _Index = 45, default_values = {20, 15, 0, 0} },
        { index = 44, _Index = 46, default_values = {30, 20, 0, 0} },
    }
})

register_known_skill({
    key = "agitator",
    name = "Agitator",
    category = "armor",
    slider_values = {20, 15, 0, 0},
    labels = {
        "Enrage Attack",
        "Enrage Affinity",
        "Unused",
        "Unused"
    },
    units = {"+%d", "+%d%%", "%d", "%d"},
    mins = {0, 0, 0, 0},
    maxs = {1000, 100, 100, 100},
    lvl = {
        { index = 203, _Index = 224, default_values = {4, 3, 0, 0} },
        { index = 204, _Index = 225, default_values = {8, 5, 0, 0} },
        { index = 205, _Index = 226, default_values = {12, 7, 0, 0} },
        { index = 206, _Index = 227, default_values = {16, 10, 0, 0} },
        { index = 207, _Index = 228, default_values = {20, 15, 0, 0} },
    }
})

register_known_skill({
    key = "peakperformance",
    name = "Peak Performance",
    category = "armor",
    slider_values = {20, 0, 0, 0},
    labels = {
        "Full HP Attack",
        "Unused",
        "Unused",
        "Unused"
    },
    units = {"+%d", "%d", "%d", "%d"},
    mins = {0, 0, 0, 0},
    maxs = {1000, 100, 100, 100},
    lvl = {
        { index = 19, _Index = 21, default_values = {3, 0, 0, 0} },
        { index = 20, _Index = 22, default_values = {6, 0, 0, 0} },
        { index = 21, _Index = 23, default_values = {10, 0, 0, 0} },
        { index = 22, _Index = 24, default_values = {15, 0, 0, 0} },
        { index = 23, _Index = 25, default_values = {20, 0, 0, 0} },
    }
})

register_known_skill({
    key = "resentment",
    name = "Resentment",
    category = "armor",
    slider_values = {25, 0, 0, 0},
    labels = {
        "Red HP Attack",
        "Unused",
        "Unused",
        "Unused"
    },
    units = {"+%d", "%d", "%d", "%d"},
    mins = {0, 0, 0, 0},
    maxs = {1000, 100, 100, 100},
    lvl = {
        { index = 6,  _Index = 8,  default_values = {5, 0, 0, 0} },
        { index = 7,  _Index = 9,  default_values = {10, 0, 0, 0} },
        { index = 8,  _Index = 10, default_values = {15, 0, 0, 0} },
        { index = 9,  _Index = 11, default_values = {20, 0, 0, 0} },
        { index = 10, _Index = 12, default_values = {25, 0, 0, 0} },
    }
})

register_known_skill({
    key = "adrenalinerush",
    name = "Adrenaline Rush",
    category = "armor",
    slider_values = {30, 0, 0, 0},
    labels = {
        "Evade Attack",
        "Unused",
        "Unused",
        "Unused"
    },
    units = {"+%d", "%d", "%d", "%d"},
    mins = {0, 0, 0, 0},
    maxs = {1000, 100, 100, 100},
    lvl = {
        { index = 11, _Index = 13, default_values = {10, 0, 0, 0} },
        { index = 12, _Index = 14, default_values = {15, 0, 0, 0} },
        { index = 13, _Index = 15, default_values = {20, 0, 0, 0} },
        { index = 14, _Index = 16, default_values = {25, 0, 0, 0} },
        { index = 15, _Index = 17, default_values = {30, 0, 0, 0} },
    }
})

register_known_skill({
    key = "counterstrike",
    name = "Counterstrike",
    category = "armor",
    slider_values = {25, 0, 0, 0},
    labels = {
        "Knockback Attack",
        "Unused",
        "Unused",
        "Unused"
    },
    units = {"+%d", "%d", "%d", "%d"},
    mins = {0, 0, 0, 0},
    maxs = {1000, 100, 100, 100},
    lvl = {
        { index = 24, _Index = 26, default_values = {10, 0, 0, 0} },
        { index = 25, _Index = 27, default_values = {15, 0, 0, 0} },
        { index = 26, _Index = 28, default_values = {25, 0, 0, 0} },
    }
})

register_known_skill({
    key = "latentpower",
    name = "Latent Power",
    category = "armor",
    slider_values = {50, 50, 0, 0},
    labels = {
        "Active Affinity",
        "Stamina Cost Red.",
        "Unused",
        "Unused"
    },
    units = {"+%d%%", "-%d%%", "%d", "%d"},
    mins = {0, 0, 0, 0},
    maxs = {100, 100, 100, 100},
    lvl = {
        { index = 208, _Index = 229, default_values = {10, 70, 0, 0} },
        { index = 209, _Index = 230, default_values = {20, 70, 0, 0} },
        { index = 210, _Index = 231, default_values = {30, 50, 0, 0} },
        { index = 211, _Index = 232, default_values = {40, 50, 0, 0} },
        { index = 212, _Index = 233, default_values = {50, 50, 0, 0} },
    }
})

register_known_skill({
    key = "antivirus",
    name = "Antivirus",
    category = "armor",
    slider_values = {30, 10, 0, 0},
    labels = {
        "Frenzy Recovery",
        "Overcome Affinity",
        "Unused",
        "Unused"
    },
    units = {"%d%%", "+%d%%", "%d", "%d"},
    mins = {0, 0, 0, 0},
    maxs = {1000, 100, 100, 100},
    lvl = {
        { index = 268, _Index = 289, default_values = {10, 3, 0, 0} },
        { index = 269, _Index = 290, default_values = {20, 6, 0, 0} },
        { index = 270, _Index = 291, default_values = {30, 10, 0, 0} },
    }
})

register_known_skill({
    key = "divineblessing",
    name = "Divine Blessing",
    category = "armor",
    slider_values = {25, 50, 0, 0},
    labels = {
        "Proc Chance",
        "Damage Taken",
        "Unused",
        "Unused"
    },
    units = {"%d%%", "%d%%", "%d", "%d"},
    mins = {0, 0, 0, 0},
    maxs = {100, 100, 100, 100},
    lvl = {
        { index = 131, _Index = 152, default_values = {25, 85, 0, 0} },
        { index = 132, _Index = 153, default_values = {25, 70, 0, 0} },
        { index = 133, _Index = 154, default_values = {25, 50, 0, 0} },
    }
})

register_known_skill({
    key = "partbreaker",
    name = "Partbreaker",
    category = "armor",
    slider_values = {130, 130, 0, 0},
    labels = {
        "Partbreak Dmg",
        "Wound Dmg",
        "Unused",
        "Unused"
    },
    units = {"%d%%", "%d%%", "%d", "%d"},
    mins = {100, 100, 0, 0},
    maxs = {1000, 1000, 100, 100},
    lvl = {
        { index = 254, _Index = 275, default_values = {110, 110, 0, 0} },
        { index = 255, _Index = 276, default_values = {120, 120, 0, 0} },
        { index = 256, _Index = 277, default_values = {130, 130, 0, 0} },
    }
})

register_known_skill({
    key = "earplugs",
    name = "Earplugs",
    category = "armor",
    slider_values = {0, 0, 0, 0},
    labels = {
        "Small Roars",
        "Large Roars",
        "Unused",
        "Unused"
    },
    units = {"%d", "%d", "%d", "%d"},
    mins = {0, 0, 0, 0},
    maxs = {100, 100, 100, 100},
    lvl = {
        { index = 291, _Index = 314, default_values = {20, 100, 0, 0} },
        { index = 292, _Index = 315, default_values = {0, 10, 0, 0} },
        { index = 293, _Index = 316, default_values = {0, 0, 0, 0} },
    }
})

register_known_skill({
    key = "windproof",
    name = "Windproof",
    category = "armor",
    slider_values = {0, 0, 0, 0},
    labels = {
        "Minor Wind",
        "Major Wind",
        "Dragon Wind",
        "Unused"
    },
    units = {"%d", "%d", "%d", "%d"},
    mins = {0, 0, 0, 0},
    maxs = {100, 100, 100, 100},
    lvl = {
        { index = 300, _Index = 323, default_values = {0, 50, 100, 0} },
        { index = 301, _Index = 324, default_values = {0, 0, 50, 0} },
        { index = 302, _Index = 325, default_values = {0, 0, 0, 0} },
    }
})

register_known_skill({
    key = "tremorres",
    name = "Tremor Resistance",
    category = "armor",
    slider_values = {0, 0, 0, 0},
    labels = {
        "Minor Tremor",
        "Major Tremor",
        "Heavy Tremor",
        "Unused"
    },
    units = {"%d", "%d", "%d", "%d"},
    mins = {0, 0, 0, 0},
    maxs = {100, 100, 100, 100},
    lvl = {
        { index = 303, _Index = 326, default_values = {0, 50, 100, 0} },
        { index = 304, _Index = 327, default_values = {0, 0, 20, 0} },
        { index = 305, _Index = 328, default_values = {0, 0, 0, 0} },
    }
})

register_known_skill({
    key = "intimidator",
    name = "Intimidator",
    category = "armor",
    slider_values = {0, 0, 0, 0},
    labels = {
        "Detect Distance",
        "Aggro Encounter",
        "Unused",
        "Unused"
    },
    units = {"%d", "%d", "%d", "%d"},
    mins = {0, 0, 0, 0},
    maxs = {100, 100, 100, 100},
    lvl = {
        { index = 309, _Index = 332, default_values = {50, 100, 0, 0} },
        { index = 310, _Index = 333, default_values = {0, 50, 0, 0} },
        { index = 311, _Index = 334, default_values = {0, 0, 0, 0} },
    }
})

register_known_skill({
    key = "constitution",
    name = "Constitution",
    category = "armor",
    slider_values = {50, 0, 0, 0},
    labels = {
        "Fixed Stamina Red.",
        "Unused",
        "Unused",
        "Unused"
    },
    units = {"-%d%%", "%d", "%d", "%d"},
    mins = {0, 0, 0, 0},
    maxs = {100, 100, 100, 100},
    lvl = {
        { index = 189, _Index = 210, default_values = {10, 0, 0, 0} },
        { index = 190, _Index = 211, default_values = {20, 0, 0, 0} },
        { index = 191, _Index = 212, default_values = {30, 0, 0, 0} },
        { index = 192, _Index = 213, default_values = {40, 0, 0, 0} },
        { index = 193, _Index = 214, default_values = {50, 0, 0, 0} },
    }
})

register_known_skill({
    key = "marathonrunner",
    name = "Marathon Runner",
    category = "armor",
    slider_values = {50, 0, 0, 0},
    labels = {
        "Drain Rate",
        "Unused",
        "Unused",
        "Unused"
    },
    units = {"%d%%", "%d", "%d", "%d"},
    mins = {0, 0, 0, 0},
    maxs = {100, 100, 100, 100},
    lvl = {
        { index = 197, _Index = 218, default_values = {85, 0, 0, 0} },
        { index = 198, _Index = 219, default_values = {70, 0, 0, 0} },
        { index = 199, _Index = 220, default_values = {50, 0, 0, 0} },
    }
})

register_known_skill({
    key = "staminasurge",
    name = "Stamina Surge",
    category = "armor",
    slider_values = {150, 0, 0, 0},
    labels = {
        "Recovery Speed",
        "Unused",
        "Unused",
        "Unused"
    },
    units = {"%d%%", "%d", "%d", "%d"},
    mins = {100, 0, 0, 0},
    maxs = {500, 100, 100, 100},
    lvl = {
        { index = 194, _Index = 215, default_values = {110, 0, 0, 0} },
        { index = 195, _Index = 216, default_values = {130, 0, 0, 0} },
        { index = 196, _Index = 217, default_values = {150, 0, 0, 0} },
    }
})

register_known_skill({
    key = "recoveryup",
    name = "Recovery Up",
    category = "armor",
    slider_values = {130, 0, 0, 0},
    labels = {
        "Healing Potency",
        "Unused",
        "Unused",
        "Unused"
    },
    units = {"%d%%", "%d", "%d", "%d"},
    mins = {100, 0, 0, 0},
    maxs = {500, 100, 100, 100},
    lvl = {
        { index = 178, _Index = 199, default_values = {110, 0, 0, 0} },
        { index = 179, _Index = 200, default_values = {120, 0, 0, 0} },
        { index = 180, _Index = 201, default_values = {130, 0, 0, 0} },
    }
})

register_known_skill({
    key = "recoveryspeed",
    name = "Recovery Speed",
    category = "armor",
    slider_values = {400, 0, 0, 0},
    labels = {
        "Red HP Recovery",
        "Unused",
        "Unused",
        "Unused"
    },
    units = {"%d%%", "%d", "%d", "%d"},
    mins = {100, 0, 0, 0},
    maxs = {2000, 100, 100, 100},
    lvl = {
        { index = 181, _Index = 202, default_values = {200, 0, 0, 0} },
        { index = 182, _Index = 203, default_values = {300, 0, 0, 0} },
        { index = 183, _Index = 204, default_values = {400, 0, 0, 0} },
    }
})

register_known_skill({
    key = "blightres",
    name = "Blight Resistance",
    category = "armor",
    slider_values = {0, 0, 0, 0},
    labels = {
        "Blight Duration",
        "Unused",
        "Unused",
        "Unused"
    },
    units = {"%d%%", "%d", "%d", "%d"},
    mins = {0, 0, 0, 0},
    maxs = {100, 100, 100, 100},
    lvl = {
        { index = 161, _Index = 182, default_values = {50, 0, 0, 0} },
        { index = 162, _Index = 183, default_values = {25, 0, 0, 0} },
        { index = 163, _Index = 184, default_values = {0, 0, 0, 0} },
    }
})

register_known_skill({
    key = "stunres",
    name = "Stun Resistance",
    category = "armor",
    slider_values = {0, 0, 0, 0},
    labels = {
        "Stun Duration",
        "Unused",
        "Unused",
        "Unused"
    },
    units = {"%d%%", "%d", "%d", "%d"},
    mins = {0, 0, 0, 0},
    maxs = {100, 100, 100, 100},
    lvl = {
        { index = 164, _Index = 185, default_values = {70, 0, 0, 0} },
        { index = 165, _Index = 186, default_values = {40, 0, 0, 0} },
        { index = 166, _Index = 187, default_values = {0, 0, 0, 0} },
    }
})

register_known_skill({
    key = "bleedingres",
    name = "Bleeding Resistance",
    category = "armor",
    slider_values = {0, 0, 0, 0},
    labels = {
        "Bleed Duration",
        "Unused",
        "Unused",
        "Unused"
    },
    units = {"%d%%", "%d", "%d", "%d"},
    mins = {0, 0, 0, 0},
    maxs = {100, 100, 100, 100},
    lvl = {
        { index = 167, _Index = 188, default_values = {50, 0, 0, 0} },
        { index = 168, _Index = 189, default_values = {25, 0, 0, 0} },
        { index = 169, _Index = 190, default_values = {0, 0, 0, 0} },
    }
})

register_known_skill({
    key = "paralysisres",
    name = "Paralysis Resistance",
    category = "armor",
    slider_values = {0, 0, 0, 0},
    labels = {
        "Paralysis Duration",
        "Unused",
        "Unused",
        "Unused"
    },
    units = {"%d%%", "%d", "%d", "%d"},
    mins = {0, 0, 0, 0},
    maxs = {100, 100, 100, 100},
    lvl = {
        { index = 152, _Index = 173, default_values = {70, 0, 0, 0} },
        { index = 153, _Index = 174, default_values = {40, 0, 0, 0} },
        { index = 154, _Index = 175, default_values = {0, 0, 0, 0} },
    }
})

register_known_skill({
    key = "sleepres",
    name = "Sleep Resistance",
    category = "armor",
    slider_values = {0, 0, 0, 0},
    labels = {
        "Sleep Duration",
        "Unused",
        "Unused",
        "Unused"
    },
    units = {"%d%%", "%d", "%d", "%d"},
    mins = {0, 0, 0, 0},
    maxs = {100, 100, 100, 100},
    lvl = {
        { index = 155, _Index = 176, default_values = {70, 0, 0, 0} },
        { index = 156, _Index = 177, default_values = {40, 0, 0, 0} },
        { index = 157, _Index = 178, default_values = {0, 0, 0, 0} },
    }
})

register_known_skill({
    key = "botanist",
    name = "Botanist",
    category = "armor",
    slider_values = {1, 1, 1, 1},
    labels = {
        "Herbs Bonus",
        "Seeds / Nuts Bonus",
        "Mushrooms Bonus",
        "Berries Bonus"
    },
    units = {"+%d", "+%d", "+%d", "+%d"},
    mins = {1, 0, 0, 0},
    maxs = {20, 20, 20, 20},
    lvl = {
        { index = 350, _Index = 377, default_values = {1, 0, 0, 0} },
        { index = 351, _Index = 378, default_values = {1, 1, 0, 0} },
        { index = 352, _Index = 379, default_values = {1, 1, 1, 0} },
        { index = 353, _Index = 380, default_values = {1, 1, 1, 1} },
    }
})

register_known_skill({
    key = "geologist",
    name = "Geologist",
    category = "armor",
    slider_values = {1, 1, 1, 0},
    labels = {
        "Mining Outcrops",
        "Bonepiles Bonus",
        "Special Gather",
        "Unused"
    },
    units = {"+%d", "+%d", "+%d", "%d"},
    mins = {1, 0, 0, 0},
    maxs = {20, 20, 20, 20},
    lvl = {
        { index = 354, _Index = 381, default_values = {1, 0, 0, 0} },
        { index = 355, _Index = 382, default_values = {1, 1, 0, 0} },
        { index = 356, _Index = 383, default_values = {1, 1, 1, 0} },
    }
})

--------------------------------------------------------------------------------
-- CONFIG SAVE / LOAD (AUTO-SAVE & DIRTY DEBOUNCE)
--------------------------------------------------------------------------------

local is_config_dirty = false
local dirty_timestamp = 0
local show_saved_banner_time = 0

local function mark_config_dirty(immediate)
    is_config_dirty = true
    if immediate then
        dirty_timestamp = 0
    else
        dirty_timestamp = os.clock()
    end
end

local function save_config()
    if not is_dynamically_initialized then return end

    local save = {}
    for key, skill in pairs(skills) do
        if skill.slider_values ~= nil then
            save[key] = {
                slider_values = skill.slider_values,
                enabled = (skill.enabled == true)
            }
        end
    end
    save["is_window_open"] = ui_state.is_window_open
    save["font_size"] = ui_state.font_size
    save["view_mode"] = ui_state.view_mode
    json.dump_file("XerocsSkillTweak.json", save)
end

local function load_config()
    local data = json.load_file("XerocsSkillTweak.json")
    if not data then return end

    for key, value in pairs(data) do
        if key == "is_window_open" then
            ui_state.is_window_open = value
        elseif key == "font_size" then
            ui_state.font_size = value
        elseif key == "view_mode" then
            ui_state.view_mode = value
        elseif type(value) == "table" and skills[key] ~= nil then
            if value.slider_values ~= nil then
                for i = 1, math.min(#skills[key].slider_values, #value.slider_values) do
                    skills[key].slider_values[i] = value.slider_values[i]
                end
            end
            if value.enabled ~= nil then
                skills[key].enabled = value.enabled
            end
        end
    end
end

-- Pre-load config for known skills
load_config()

--------------------------------------------------------------------------------
-- DYNAMIC ENGINE: DISCOVER ALL SKILLS FROM GAME MEMORY & EXTRACT _Explain
--------------------------------------------------------------------------------

local function resolve_msg(guid)
    if not guid then return nil end
    local GetMsgFunc = nil
    pcall(function()
        GetMsgFunc = sdk.find_type_definition("via.gui.message"):get_method("get(System.Guid)")
    end)
    if not GetMsgFunc then return nil end
    local ok, text = pcall(function() return GetMsgFunc:call(nil, guid) end)
    if ok and text and text ~= "" and not string.find(text, "^%[") then
        return text
    end
    return nil
end

local function discover_all_game_skills()
    if is_dynamically_initialized then return end

    local mgr = sdk.get_managed_singleton("app.VariousDataManager")
    if not mgr then return end

    local setting = mgr._Setting
    if not setting then return end

    local common_array = setting._SkillCommonData and setting._SkillCommonData._Values
    local skill_data_array = setting._SkillData and setting._SkillData._Values
    if not common_array or not skill_data_array then return end

    local GetSkillNameFunc = nil
    pcall(function()
        GetSkillNameFunc = sdk.find_type_definition("app.MessageUtil"):get_method("getHunterSkillName(app.HunterDef.Skill)")
    end)

    -- Map known skills by their lvl[1]._Index to associate live game objects
    local known_by_first_index = {}
    for _, skill in pairs(skills) do
        if skill.lvl and #skill.lvl > 0 and skill.lvl[1]._Index then
            known_by_first_index[skill.lvl[1]._Index] = skill
        end
    end

    -- Group all SkillData by skillId
    local skill_data_by_id = {}
    for i = 0, #skill_data_array - 1 do
        local cData = skill_data_array[i]
        if cData then
            local sid = cData._skillId
            if not skill_data_by_id[sid] then skill_data_by_id[sid] = {} end
            table.insert(skill_data_by_id[sid], {
                index = i,
                _Index = cData._Index,
                _SkillLv = cData._SkillLv,
                cData = cData
            })
        end
    end

    local category_synced = false

    -- Associate live game objects for known skills & discover any other skills
    for _, common in pairs(common_array) do
        local sid = common._skillId
        if sid and sid ~= 0 then
        local cat = common._skillCategory
        -- Category: 3 = Weapon, 0, 1, 2 = Armor / Series / Group
        local is_weapon = (cat == 3)
        local true_cat = is_weapon and "weapon" or "armor"
        local levels_raw = skill_data_by_id[sid]

        if levels_raw and #levels_raw > 0 then
            table.sort(levels_raw, function(a, b) return a._SkillLv < b._SkillLv end)
            local first_index = levels_raw[1]._Index
            local matched_known = known_by_first_index[first_index]

            -- Extract in-game official skill explanation
            local official_explain = resolve_msg(common._Explain)
            if not official_explain or official_explain == "" then
                local max_lvl_obj = levels_raw[#levels_raw].cData
                if max_lvl_obj then
                    official_explain = resolve_msg(max_lvl_obj._Explain)
                end
            end

            if matched_known then
                if matched_known.category ~= true_cat then
                    matched_known.category = true_cat
                    category_synced = true
                end
                if official_explain and official_explain ~= "" then
                    matched_known.explain = official_explain
                end
                for idx, lvl_def in ipairs(matched_known.lvl) do
                    if levels_raw[idx] then
                        lvl_def.game_obj = levels_raw[idx].cData
                        lvl_def.index = levels_raw[idx].index
                        lvl_def._Index = levels_raw[idx]._Index
                        lvl_def.explain = resolve_msg(levels_raw[idx].cData._Explain)
                    end
                end
                matched_known.bound = true
            else
                local skill_name = nil
                if Core and Core.GetSkillName then
                    local ok, n = pcall(Core.GetSkillName, sid)
                    if ok and n and n ~= "" and not string.find(n, "^%[") then
                        skill_name = n
                    end
                end
                if not skill_name and common._skillName then
                    skill_name = resolve_msg(common._skillName)
                end
                if not skill_name and GetSkillNameFunc then
                    local ok, g = pcall(function() return GetSkillNameFunc:call(nil, sid) end)
                    if ok and g then
                        skill_name = resolve_msg(g)
                    end
                end
                if not skill_name or skill_name == "" then
                    skill_name = (is_weapon and "Weapon Skill #" or "Armor Skill #") .. tostring(sid)
                end

                local upper_name = string.upper(skill_name)
                if upper_name ~= "NONE" and upper_name ~= "-" then
                local dyn_key = "skill_" .. tostring(sid)
                local max_lvl_raw = levels_raw[#levels_raw]
                local def_vals = {0, 0, 0, 0}
                if max_lvl_raw.cData and max_lvl_raw.cData._value then
                    for v_idx = 1, 4 do
                        pcall(function() def_vals[v_idx] = max_lvl_raw.cData._value:get_Item(v_idx - 1) end)
                    end
                end

                local lvls = {}
                for idx, raw in ipairs(levels_raw) do
                    local l_defs = {0, 0, 0, 0}
                    if raw.cData and raw.cData._value then
                        for v_idx = 1, 4 do
                            pcall(function() l_defs[v_idx] = raw.cData._value:get_Item(v_idx - 1) end)
                        end
                    end
                    table.insert(lvls, {
                        index = raw.index,
                        _Index = raw._Index,
                        default_values = l_defs,
                        game_obj = raw.cData,
                        explain = resolve_msg(raw.cData._Explain)
                    })
                end

                local dyn_labels = {}
                local dyn_units = {}
                for p_i = 1, 4 do
                    local v = def_vals[p_i] or 0
                    if v >= 50 then
                        dyn_labels[p_i] = "Multiplier " .. p_i
                        dyn_units[p_i] = "%d%%"
                    elseif v > 0 then
                        dyn_labels[p_i] = "Bonus " .. p_i
                        dyn_units[p_i] = "+%d"
                    else
                        dyn_labels[p_i] = "Factor " .. p_i
                        dyn_units[p_i] = "%d"
                    end
                end

                local dyn_skill = {
                    key = dyn_key,
                    name = skill_name,
                    category = true_cat,
                    slider_values = {def_vals[1], def_vals[2], def_vals[3], def_vals[4]},
                    default_max_values = {def_vals[1], def_vals[2], def_vals[3], def_vals[4]},
                    labels = dyn_labels,
                    units = dyn_units,
                    lvl = lvls,
                    explain = official_explain,
                    is_custom = true,
                    bound = true
                }
                register_known_skill(dyn_skill)
                end
            end
        end
        end
    end

    if category_synced then
        local new_w, new_a = {}, {}
        local seen = {}
        for _, key in ipairs(weapon_skills_order) do
            if skills[key] and not seen[key] then
                seen[key] = true
                if skills[key].category == "weapon" then
                    table.insert(new_w, key)
                else
                    table.insert(new_a, key)
                end
            end
        end
        for _, key in ipairs(armor_skills_order) do
            if skills[key] and not seen[key] then
                seen[key] = true
                if skills[key].category == "weapon" then
                    table.insert(new_w, key)
                else
                    table.insert(new_a, key)
                end
            end
        end
        weapon_skills_order = new_w
        armor_skills_order = new_a
    end

    load_config()
    is_dynamically_initialized = true
end

--------------------------------------------------------------------------------
-- UPDATE LOGIC
--------------------------------------------------------------------------------

local function update_skill(config_skill)
    local skilldata = sdk.get_managed_singleton("app.VariousDataManager")._Setting._SkillData._Values
    if not skilldata then return end

    if config_skill.enabled then
        for i = 1, #config_skill.lvl do
            local lvl_info = config_skill.lvl[i]
            local game_skill = lvl_info.game_obj or skilldata[lvl_info.index]
            if game_skill and game_skill._Index == lvl_info._Index then
                for j = 1, 4 do
                    local val = config_skill.slider_values[j] or 0
                    pcall(function() game_skill._value:set_Item(j - 1, val) end)
                end
                config_skill.error = false
            else
                config_skill.error = true
            end
        end
    else
        for i = 1, #config_skill.lvl do
            local lvl_info = config_skill.lvl[i]
            local game_skill = lvl_info.game_obj or skilldata[lvl_info.index]
            if game_skill and game_skill._Index == lvl_info._Index then
                for j = 1, 4 do
                    local val = lvl_info.default_values[j] or 0
                    pcall(function() game_skill._value:set_Item(j - 1, val) end)
                end
                config_skill.error = false
            else
                config_skill.error = true
            end
        end
    end
end

local function update_all()
    for _, skill in pairs(skills) do
        update_skill(skill)
        skill.update = false
    end
end

local function update_some()
    for _, skill in pairs(skills) do
        if skill.update == true then
            update_skill(skill)
            skill.update = false
        end
    end
end

local function set_category_enabled(cat, enable_state)
    for _, skill in pairs(skills) do
        if skill.category == cat then
            skill.enabled = enable_state
            skill.update = true
        end
    end
    mark_config_dirty(true)
end

local function reset_skill_defaults(skill)
    local max_l = #skill.lvl
    if max_l > 0 then
        local def = skill.lvl[max_l].default_values
        for j = 1, 4 do
            skill.slider_values[j] = def[j] or 0
        end
        skill.update = true
    end
end

--------------------------------------------------------------------------------
-- GAME STATE & HOOKS
--------------------------------------------------------------------------------

local function is_game_loaded()
    local player_manager = sdk.get_managed_singleton("app.PlayerManager")
    if not player_manager then return false end

    local master_player = player_manager:getMasterPlayer()
    if not master_player then return false end

    local character = master_player:get_Character()
    if not character then return false end

    local status = character:get_HunterStatus()
    if not status then return false end

    local bad_cond = status._BadConditions
    if not bad_cond then return false end

    local sleep_cond = bad_cond:get_Sleep()
    if not sleep_cond then return false end

    return sleep_cond:get_StatusParam() ~= nil
end

local function first_load()
    if not is_first_load then return end
    if not is_game_loaded() then return end

    discover_all_game_skills()
    update_all()
    is_first_load = false
end

--------------------------------------------------------------------------------
-- UI RENDERING (CLEAN, COMPACT, SLEEK CARDS, ZERO CLUTTER)
--------------------------------------------------------------------------------

local function draw_skill_card(skill)
    imgui.begin_rect()
    imgui.spacing()
    imgui.indent(6)

    -- Compact Header Row: Checkbox + Name + [Lv.X] + [ON/OFF] + Reset
    local changed, new_en = imgui.checkbox("##en_" .. skill.key, skill.enabled)
    if changed then
        skill.enabled = new_en
        skill.update = true
        mark_config_dirty(true)
    end

    imgui.same_line()
    local title_color = (skill.category == "weapon") and colors.gold or colors.cyan
    imgui.text_colored(skill.name, title_color)

    imgui.same_line()
    local max_l = #skill.lvl
    imgui.text_colored("[Lv." .. max_l .. "]", colors.dark_gray)

    imgui.same_line()
    if skill.enabled then
        imgui.text_colored("[ON]", colors.green)
    else
        imgui.text_colored("[OFF]", colors.dark_gray)
    end

    imgui.same_line()
    if imgui.button("Reset##rst_" .. skill.key) then
        reset_skill_defaults(skill)
        mark_config_dirty(true)
    end
    if imgui.is_item_hovered() then
        imgui.set_tooltip("Reset all sliders of this skill to vanilla default")
    end

    -- In-Game Official Description (shown in subtle gray if available)
    if skill.explain and skill.explain ~= "" then
        imgui.text_colored(skill.explain, colors.gray)
    end

    -- Sliders: Clean compact layout with tooltip for vanilla progression
    imgui.begin_disabled(not skill.enabled)
    for j = 1, skill.active_slider_count do
        local label = skill.labels[j] or ("Param " .. j)
        local fmt = skill.units[j] or "%d"
        local min_val = skill.mins[j] or 0
        local max_val = skill.maxs[j] or 500
        local cur_val = skill.slider_values[j] or 0
        local def_val = (skill.default_max_values and skill.default_max_values[j]) or (skill.lvl[#skill.lvl] and skill.lvl[#skill.lvl].default_values[j]) or 0

        local s_changed, new_val = imgui.slider_int(
            label .. "##s_" .. skill.key .. "_" .. j,
            cur_val,
            min_val,
            max_val,
            fmt
        )
        if s_changed then
            skill.slider_values[j] = new_val
            skill.update = true
            mark_config_dirty(false)
        end

        -- Tooltip on hover showing vanilla max & per-level progression
        if imgui.is_item_hovered() then
            local tt = label .. "\nVanilla Max: " .. string.format(fmt, def_val)
            if #skill.lvl > 1 then
                tt = tt .. "\nVanilla Scaling:"
                for lv_i = 1, #skill.lvl do
                    local v_l = skill.lvl[lv_i].default_values[j] or 0
                    tt = tt .. "\n  Lv." .. lv_i .. ": " .. string.format(fmt, v_l)
                end
            end
            imgui.set_tooltip(tt)
        end
    end
    imgui.end_disabled()

    imgui.unindent(6)
    imgui.spacing()
    imgui.end_rect()
end

local function matches_search(skill, query)
    if not query or query == "" then return true end
    local q = string.lower(query)
    if string.find(string.lower(skill.name), q, 1, true) then return true end
    if string.find(string.lower(skill.key), q, 1, true) then return true end
    if skill.explain and string.find(string.lower(skill.explain), q, 1, true) then return true end
    return false
end

local function get_active_count()
    local c = 0
    for _, s in pairs(skills) do
        if s.enabled then c = c + 1 end
    end
    return c
end

re.on_draw_ui(function()
    if imgui.tree_node("Xeroc's Skill Tweak##ref_menu") then
        if imgui.button("Open Tweaks Window") then
            ui_state.is_window_open = not ui_state.is_window_open
            if ui_state.is_window_open then
                imgui.set_next_window_size({1450, 950}, 2)
                imgui.set_next_window_pos({250, 150}, 2)
            end
        end
        imgui.tree_pop()
    end

    if not is_game_loaded() then return end
    if not reframework:is_drawing_ui() then return end
    if not ui_state.is_window_open then return end

    -- Load scaled font to ensure sharp, readable text with NO ???
    local font_pushed = false
    if FontUtils and FontUtils.LoadImguiCJKFont then
        local target_px = ui_state.font_size or 20
        local scale = 1.0
        if LibConf then
            scale = (LibConf.UIScale or 1.0) * (LibConf.FontScale or 1.0)
            if scale <= 0 then scale = 1.0 end
        end
        local req_size = math.ceil(target_px / scale)
        if req_size == 18 then req_size = 19 end
        local font = FontUtils.LoadImguiCJKFont(req_size)
        if font then
            imgui.push_font(font)
            font_pushed = true
        end
    end

    local was_win_open = ui_state.is_window_open
    ui_state.is_window_open = imgui.begin_window("Xeroc's Skill Tweak##main_window", ui_state.is_window_open, 0)
    if was_win_open and not ui_state.is_window_open then
        save_config()
        is_config_dirty = false
    end

    -- Row 1: Title, Active stats, Font Size, Search Box
    imgui.indent(6)
    local active_cnt = get_active_count()
    imgui.text_colored("Xeroc's Skill Tweak", colors.gold)
    imgui.same_line()
    imgui.text("| Active: " .. active_cnt .. " / " .. (#weapon_skills_order + #armor_skills_order))

    imgui.same_line()
    imgui.text("   Font:")
    imgui.same_line()
    if imgui.button(" - ##dec_font") then
        ui_state.font_size = math.max(14, (ui_state.font_size or 20) - 2)
        mark_config_dirty(false)
    end
    imgui.same_line()
    imgui.text_colored(tostring(ui_state.font_size or 20), colors.yellow)
    imgui.same_line()
    if imgui.button(" + ##inc_font") then
        ui_state.font_size = math.min(32, (ui_state.font_size or 20) + 2)
        mark_config_dirty(false)
    end

    imgui.same_line()
    imgui.text("   Search:")
    imgui.same_line()
    imgui.set_next_item_width(240)
    local s_changed, new_q = imgui.input_text("##search_box", ui_state.search_query)
    if s_changed then ui_state.search_query = new_q end
    if ui_state.search_query ~= "" then
        imgui.same_line()
        if imgui.button("X##clr") then ui_state.search_query = "" end
    end

    -- Row 2: Streamlined View Mode Tabs & Quick Action Buttons
    imgui.spacing()
    local is_w = (ui_state.view_mode == "weapon")
    local is_a = (ui_state.view_mode == "armor")
    local is_act = (ui_state.view_mode == "active")
    local is_all = (ui_state.view_mode == "all")

    if is_w then imgui.push_style_color(21, colors.gold) end
    if imgui.button(" [ ⚔ Weapon Skills (" .. #weapon_skills_order .. ") ] ") then
        ui_state.view_mode = "weapon"
        mark_config_dirty(false)
    end
    if is_w then imgui.pop_style_color() end

    imgui.same_line()
    if is_a then imgui.push_style_color(21, colors.cyan) end
    if imgui.button(" [ 🛡 Armor Skills (" .. #armor_skills_order .. ") ] ") then
        ui_state.view_mode = "armor"
        mark_config_dirty(false)
    end
    if is_a then imgui.pop_style_color() end

    imgui.same_line()
    if is_act then imgui.push_style_color(21, colors.green) end
    if imgui.button(" [ ★ Active (" .. active_cnt .. ") ] ") then
        ui_state.view_mode = "active"
        mark_config_dirty(false)
    end
    if is_act then imgui.pop_style_color() end

    imgui.same_line()
    if is_all then imgui.push_style_color(21, colors.yellow) end
    if imgui.button(" [ Show Both ] ") then
        ui_state.view_mode = "all"
        mark_config_dirty(false)
    end
    if is_all then imgui.pop_style_color() end

    imgui.same_line()
    imgui.text("  ")

    imgui.same_line()
    if imgui.button("Enable All") then
        for _, s in pairs(skills) do s.enabled = true s.update = true end
        mark_config_dirty(true)
    end
    imgui.same_line()
    if imgui.button("Disable All") then
        for _, s in pairs(skills) do s.enabled = false s.update = true end
        mark_config_dirty(true)
    end
    imgui.same_line()
    if imgui.button("Re-Apply") then
        update_all()
        mark_config_dirty(true)
    end


    imgui.unindent(6)
    imgui.spacing()
    imgui.separator()
    imgui.spacing()

    ----------------------------------------------------------------------------
    -- WEAPON SKILLS SECTION
    ----------------------------------------------------------------------------
    if ui_state.view_mode == "weapon" or ui_state.view_mode == "all" or ui_state.view_mode == "active" then
        if ui_state.view_mode == "all" then
            imgui.indent(6)
            imgui.text_colored("=== [ WEAPON SKILLS ] ===", colors.weapon_header)
            imgui.same_line()
            if imgui.button("Enable All Weapon##w_en") then set_category_enabled("weapon", true) end
            imgui.same_line()
            if imgui.button("Disable All Weapon##w_dis") then set_category_enabled("weapon", false) end
            imgui.unindent(6)
            imgui.spacing()
        elseif ui_state.view_mode == "active" then
            imgui.indent(6)
            imgui.text_colored("=== [ ACTIVE WEAPON SKILLS ] ===", colors.weapon_header)
            imgui.unindent(6)
            imgui.spacing()
        end

        local w_h = (ui_state.view_mode == "all" and 380) or (ui_state.view_mode == "active" and 340) or 0
        imgui.begin_child_window("weapon_scroll_box", {0, w_h}, true)
        if imgui.begin_table("weapon_grid_table", 3, 0) then
            for _, key in ipairs(weapon_skills_order) do
                local skill = skills[key]
                if skill and matches_search(skill, ui_state.search_query) then
                    if ui_state.view_mode ~= "active" or skill.enabled then
                        imgui.table_next_column()
                        draw_skill_card(skill)
                    end
                end
            end
            imgui.end_table()
        end
        imgui.end_child_window()

        if ui_state.view_mode == "all" then
            imgui.spacing()
            imgui.separator()
            imgui.spacing()
        end
    end

    ----------------------------------------------------------------------------
    -- ARMOR SKILLS SECTION
    ----------------------------------------------------------------------------
    if ui_state.view_mode == "armor" or ui_state.view_mode == "all" or (ui_state.view_mode == "active" and false) then
        if ui_state.view_mode == "all" then
            imgui.indent(6)
            imgui.text_colored("=== [ ARMOR SKILLS ] ===", colors.armor_header)
            imgui.same_line()
            if imgui.button("Enable All Armor##a_en") then set_category_enabled("armor", true) end
            imgui.same_line()
            if imgui.button("Disable All Armor##a_dis") then set_category_enabled("armor", false) end
            imgui.unindent(6)
            imgui.spacing()
        end

        local a_h = (ui_state.view_mode == "all") and 440 or 0
        imgui.begin_child_window("armor_scroll_box", {0, a_h}, true)
        if imgui.begin_table("armor_grid_table", 3, 0) then
            for _, key in ipairs(armor_skills_order) do
                local skill = skills[key]
                if skill and matches_search(skill, ui_state.search_query) then
                    imgui.table_next_column()
                    draw_skill_card(skill)
                end
            end
            imgui.end_table()
        end
        imgui.end_child_window()
    end

    -- If in "Active Only" mode, also show active armor skills
    if ui_state.view_mode == "active" then
        imgui.spacing()
        imgui.indent(6)
        imgui.text_colored("=== [ ACTIVE ARMOR SKILLS ] ===", colors.armor_header)
        imgui.unindent(6)
        imgui.spacing()

        imgui.begin_child_window("active_armor_scroll_box", {0, 0}, true)
        if imgui.begin_table("active_armor_grid_table", 3, 0) then
            for _, key in ipairs(armor_skills_order) do
                local skill = skills[key]
                if skill and skill.enabled and matches_search(skill, ui_state.search_query) then
                    imgui.table_next_column()
                    draw_skill_card(skill)
                end
            end
            imgui.end_table()
        end
        imgui.end_child_window()
    end

    imgui.end_window()

    if font_pushed then
        imgui.pop_font()
    end
end)

re.on_frame(function()
    first_load()
    update_some()

    if is_config_dirty and is_dynamically_initialized then
        local now = os.clock()
        if dirty_timestamp == 0 or (now - dirty_timestamp >= 0.5) then
            save_config()
            is_config_dirty = false
            dirty_timestamp = 0
            show_saved_banner_time = now + 2.5
        end
    end
end)

re.on_config_save(function()
    save_config()
end)
