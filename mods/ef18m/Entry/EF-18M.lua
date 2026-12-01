-- =============================================================================
-- EF-18M Hornet (C.15M) — Standalone Aircraft Database Registration
-- Verified against:
--   <DCS>/CoreMods/aircraft/FA-18C/FA-18A.lua
--   <DCS>/CoreMods/aircraft/FA-18C/FA-18C_hornet.lua
--   <DCS>/Scripts/Database/db_countries.lua ("Spain", ShortName "SPN")
--   <DCS>/Scripts/Database/troops/Spain.lua (Ala 12, Ala 15, Ala 46)
-- =============================================================================

local wingPylonMass = 140.6  -- [kg] SUU-63 (310 lb)
local ctrPylonMass  = 63.1   -- [kg] SUU-62 (139 lb)
local lau116Mass    = 29.5   -- [kg] LAU-116 launcher
local launch_bar_connected_arg_value_ = 0.815

local function joinTbl(orig, to, from)
    for i, value in ipairs(orig) do
        to[i] = value
    end
    for i, value in ipairs(from) do
        table.insert(to, value)
    end
    return to
end

-------------------------------------------------------------------------------
-- Pylon Loadout Tables (Phase 0: Verified Stock Hornet Stores)
-------------------------------------------------------------------------------
local tips = {
    { CLSID = "{6CEB49FC-DED8-4DED-B053-E1F033FF72D3}", Cx_gain = 0.6 }, -- AIM-9M
    { CLSID = "CATM-9M",                                Cx_gain = 0.6 }, -- CATM-9M
    { CLSID = "{AIM-9L}",                               Cx_gain = 0.6 }, -- AIM-9L
    { CLSID = "{5CE2FF2A-645A-4197-B48D-8720AC69394F}", Cx_gain = 0.6 }, -- AIM-9X
    { CLSID = "{AIS_ASQ_T50}", attach_point_position = { 0.25, 0.0, 0.0 }, Cx_gain = 0.6 }, -- ACMI pod
}

local outboard = {
    { CLSID = "LAU-115_2*LAU-127_AIM-9M",               Cx_gain_empty = 0.786,  Cx_gain_item = 1.576 },
    { CLSID = "LAU-115_2*LAU-127_CATM-9M",              Cx_gain_empty = 0.786,  Cx_gain_item = 1.576 },
    { CLSID = "LAU-115_2*LAU-127_AIM-9L",               Cx_gain_empty = 0.786,  Cx_gain_item = 1.576 },
    { CLSID = "LAU-115_2*LAU-127_AIM-9X",               Cx_gain_empty = 0.786,  Cx_gain_item = 1.576 },
    { CLSID = "{LAU-115 - AIM-7M}",                     Cx_gain_empty = 0.7435, Cx_gain_item = 0.734 },
    { CLSID = "{LAU-115 - AIM-7F}",                     Cx_gain_empty = 0.7435, Cx_gain_item = 0.734 },
    { CLSID = "{LAU-115 - AIM-7H}",                     Cx_gain_empty = 0.7435, Cx_gain_item = 0.734 },
    { CLSID = "{LAU-115 - AIM-7P}",                     Cx_gain_empty = 0.7435, Cx_gain_item = 0.734 },
    { CLSID = "LAU-115_2*LAU-127_AIM-120B",             Cx_gain_empty = 0.786,  Cx_gain_item = 0.543 },
    { CLSID = "LAU-115_2*LAU-127_AIM-120C",             Cx_gain_empty = 0.786,  Cx_gain_item = 0.543 },

    { CLSID = "{F16A4DE0-116C-4A71-97F0-2CF85B0313EC}", Cx_gain_empty = 0.794,  Cx_gain_item = 1.593 }, -- AGM-65E
    { CLSID = "LAU_117_AGM_65F",                        Cx_gain_empty = 0.794,  Cx_gain_item = 1.593 }, -- AGM-65F
    { CLSID = "{B06DD79A-F21E-4EB9-BD9D-AB3844618C93}", Cx_gain_empty = 1.987,  Cx_gain_item = 0.621 }, -- AGM-88C

    { CLSID = "{BCE4E030-38E9-423E-98ED-24BE3DA87C32}", Cx_gain = 1.240 }, -- Mk-82
    { CLSID = "{Mk82SNAKEYE}",                          Cx_gain = 1.773 }, -- Mk-82 Snakeye
    { CLSID = "{Mk_82Y}",                               Cx_gain = 0.943 }, -- Mk-82Y
    { CLSID = "{7A44FF09-527C-4B7E-B42B-3F111CFE50FB}", Cx_gain = 1.466 }, -- Mk-83
    { CLSID = "{Mk_83AIR}",                             Cx_gain = 1.466 }, -- Mk-83 AIR
    { CLSID = "{AB8B8299-F1CC-4359-89B5-2172E0CF4A5A}", Cx_gain = 1.296 }, -- Mk-84
    { CLSID = "{BDU_45}",                               Cx_gain = 0.944 }, -- BDU-45
    { CLSID = "{BDU_45B}",                              Cx_gain = 0.566 }, -- BDU-45B
    { CLSID = "{51F9AAE5-964F-4D21-83FB-502E3BFE5F8A}", Cx_gain = 1.951 }, -- GBU-10
    { CLSID = "{DB769D48-67D7-42ED-A2BE-108D566C8B1E}", Cx_gain = 0.996 }, -- GBU-12
    { CLSID = "{0D33DDAE-524F-4A4E-B5B8-621754FE3ADE}", Cx_gain = 1.530 }, -- GBU-16
    { CLSID = "{CBU_99}",                               Cx_gain = 1.201 }, -- CBU-99
    { CLSID = "{ADD3FAE1-EBF6-4EF9-8EFC-B36B5DDF1E6B}", Cx_gain = 1.871 }, -- Mk-20 Rockeye

    { CLSID = "{BRU33_2X_MK-82}",                       Cx_gain_empty = 0.335, Cx_gain_item = 1.653 },
    { CLSID = "{BRU33_2X_MK-82_Snakeye}",               Cx_gain_empty = 0.328, Cx_gain_item = 2.128 },
    { CLSID = "{BRU33_2X_MK-82Y}",                      Cx_gain_empty = 0.379, Cx_gain_item = 1.132 },
    { CLSID = "{BRU33_2X_MK-83}",                       Cx_gain_empty = 0.339, Cx_gain_item = 1.760 },
    { CLSID = "{BRU33_2X_MK-83AIR}",                    Cx_gain_empty = 0.339, Cx_gain_item = 1.760 },
    { CLSID = "{BRU33_2X_BDU-45}",                      Cx_gain_empty = 0.379, Cx_gain_item = 1.132 },
    { CLSID = "{BRU33_2X_BDU-45B}",                     Cx_gain_empty = 0.398, Cx_gain_item = 0.755 },
    { CLSID = "{BRU33_2X_GBU-12}",                      Cx_gain_empty = 0.373, Cx_gain_item = 1.178 },
    { CLSID = "{BRU33_2X_CBU-99}",                      Cx_gain_empty = 0.325, Cx_gain_item = 1.440 },
    { CLSID = "{BRU33_2X_ROCKEYE}",                     Cx_gain_empty = 0.341, Cx_gain_item = 1.496 },

    { CLSID = "{BRU33_LAU68}",                          Cx_gain = 0.406 },
    { CLSID = "{BRU33_2*LAU68}",                        Cx_gain = 0.443 },
    { CLSID = "{BRU33_LAU68_MK5}",                      Cx_gain = 0.406 },
    { CLSID = "{BRU33_2*LAU68_MK5}",                    Cx_gain = 0.443 },
    { CLSID = "{BRU33_LAU10}",                          Cx_gain = 0.589 },
    { CLSID = "{BRU33_2*LAU10}",                        Cx_gain = 0.699 },
    { CLSID = "{BRU33_LAU61}",                          Cx_gain = 0.692 },
    { CLSID = "{BRU33_2*LAU61}",                        Cx_gain = 0.846 },

    { CLSID = "{BRU41_6X_BDU-33}",                      Cx_gain_empty = 0.5,   Cx_gain_item = 0.581 },

    { CLSID = "{AGM-154A}",                             Type = 1, Cx_gain = 0.277 },
    { CLSID = "{9BCC2A2B-5708-4860-B1F1-053A18442067}", Type = 1, Cx_gain = 0.277 },
    { CLSID = "{BRU55_2*AGM-154A}",                     Type = 1, Cx_gain_empty = 0.371, Cx_gain_item = 0.277 },
    { CLSID = "{BRU55_2*AGM-154C}",                     Type = 1, Cx_gain_empty = 0.371, Cx_gain_item = 0.277 },

    { CLSID = "{GBU-31}",                               Cx_gain = 0.188 },
    { CLSID = "{GBU-31V3B}",                            Cx_gain = 0.292 },
    { CLSID = "{GBU_31_V_2B}",                          Cx_gain = 0.188 },
    { CLSID = "{GBU_31_V_4B}",                          Cx_gain = 0.188 },
    { CLSID = "{GBU_32_V_2B}" },
    { CLSID = "{GBU-24}",                               Cx_gain = 2.073 },
    { CLSID = "{GBU-38}",                               Cx_gain = 0.268 },
    { CLSID = "{BRU55_2*GBU-38}",                       Cx_gain_empty = 0.477, Cx_gain_item = 0.357 },
    { CLSID = "{BRU55_2*GBU-32}",                       Cx_gain_empty = 0.477, Cx_gain_item = 0.357 },
    { CLSID = "{C40A1E3A-DD05-40D9-85A4-217729E37FAE}", Cx_gain = 1.175 },

    { CLSID = "{BDU_45LG}",                             Cx_gain = 0.996 },
    { CLSID = "{BRU33_2X_BDU_45LG}",                    Cx_gain_empty = 0.373, Cx_gain_item = 1.178 },

    { CLSID = "{AGM_84D}",                              Type = 1, Cx_gain = 0.355 },
    { CLSID = "{AF42E6DF-9A60-46D8-A9A0-1708B241AADB}", Type = 1, Cx_gain = 0.519 },
    { CLSID = "{AGM_84H}",                              Type = 1, Cx_gain = 0.467 },
    { CLSID = "{AWW-13}",                               arg_value = 0.1, Cx_gain = 0.784 },

    { CLSID = "{BRU_42A_x3_ADM_141A}",                  Type = 1, Cx_gain_empty = 0.338, Cx_gain_item = 0.237 },
    { CLSID = "{BRU_42A_x2_ADM_141A}",                  Type = 1, Cx_gain_empty = 0.338, Cx_gain_item = 0.237 },
    { CLSID = "{BRU_42A_x1_ADM_141A}",                  Type = 1, Cx_gain_empty = 0.338, Cx_gain_item = 0.237 },

    { CLSID = "<CLEAN>", arg_value = 1, add_mass = -wingPylonMass },
}

local outboardLeft = {}
joinTbl(outboard, outboardLeft, {
    { CLSID = "LAU-115_LAU-127_AIM-9X",    Cx_gain_empty = 0.786, Cx_gain_item = 1.576 },
    { CLSID = "LAU-115_LAU-127_AIM-9L",    Cx_gain_empty = 0.786, Cx_gain_item = 1.576 },
    { CLSID = "LAU-115_LAU-127_AIM-9M",    Cx_gain_empty = 0.786, Cx_gain_item = 1.576 },
    { CLSID = "LAU-115_LAU-127_CATM-9M",   Cx_gain_empty = 0.786, Cx_gain_item = 1.576 },
    { CLSID = "{LAU-115 - AIM-120B}",      Cx_gain_empty = 0.786, Cx_gain_item = 0.543 },
    { CLSID = "{LAU-115 - AIM-120C}",      Cx_gain_empty = 0.786, Cx_gain_item = 0.543 },
})

local outboardRight = {}
joinTbl(outboard, outboardRight, {
    { CLSID = "LAU-115_LAU-127_AIM-9X_R",  Cx_gain_empty = 0.786, Cx_gain_item = 1.576 },
    { CLSID = "LAU-115_LAU-127_AIM-9L_R",  Cx_gain_empty = 0.786, Cx_gain_item = 1.576 },
    { CLSID = "LAU-115_LAU-127_AIM-9M_R",  Cx_gain_empty = 0.786, Cx_gain_item = 1.576 },
    { CLSID = "LAU-115_LAU-127_CATM-9M_R", Cx_gain_empty = 0.786, Cx_gain_item = 1.576 },
    { CLSID = "{LAU-115 - AIM-120B_R}",    Cx_gain_empty = 0.786, Cx_gain_item = 0.543 },
    { CLSID = "{LAU-115 - AIM-120C_R}",    Cx_gain_empty = 0.786, Cx_gain_item = 0.543 },
})

local inboard = {
    { CLSID = "{LAU-115 - AIM-7M}",                     Cx_gain_empty = 0.7435, Cx_gain_item = 0.734 },
    { CLSID = "{LAU-115 - AIM-7F}",                     Cx_gain_empty = 0.7435, Cx_gain_item = 0.734 },
    { CLSID = "{LAU-115 - AIM-7H}",                     Cx_gain_empty = 0.7435, Cx_gain_item = 0.734 },
    { CLSID = "{LAU-115 - AIM-7P}",                     Cx_gain_empty = 0.7435, Cx_gain_item = 0.734 },
    { CLSID = "LAU-115_2*LAU-127_AIM-120B",             Cx_gain_empty = 0.786,  Cx_gain_item = 0.543 },
    { CLSID = "LAU-115_2*LAU-127_AIM-120C",             Cx_gain_empty = 0.786,  Cx_gain_item = 0.543 },

    { CLSID = "{F16A4DE0-116C-4A71-97F0-2CF85B0313EC}", Cx_gain_empty = 0.794,  Cx_gain_item = 1.593 },
    { CLSID = "LAU_117_AGM_65F",                        Cx_gain_empty = 0.794,  Cx_gain_item = 1.593 },
    { CLSID = "{B06DD79A-F21E-4EB9-BD9D-AB3844618C93}", Cx_gain_empty = 1.987,  Cx_gain_item = 0.621 },

    { CLSID = "{BCE4E030-38E9-423E-98ED-24BE3DA87C32}", Cx_gain = 1.240 },
    { CLSID = "{Mk82SNAKEYE}",                          Cx_gain = 1.773 },
    { CLSID = "{Mk_82Y}",                               Cx_gain = 0.943 },
    { CLSID = "{7A44FF09-527C-4B7E-B42B-3F111CFE50FB}", Cx_gain = 1.466 },
    { CLSID = "{Mk_83AIR}",                             Cx_gain = 1.466 },
    { CLSID = "{AB8B8299-F1CC-4359-89B5-2172E0CF4A5A}", Cx_gain = 1.296 },
    { CLSID = "{BDU_45}",                               Cx_gain = 0.944 },
    { CLSID = "{BDU_45B}",                              Cx_gain = 0.566 },
    { CLSID = "{51F9AAE5-964F-4D21-83FB-502E3BFE5F8A}", Cx_gain = 1.951 },
    { CLSID = "{DB769D48-67D7-42ED-A2BE-108D566C8B1E}", Cx_gain = 0.996 },
    { CLSID = "{0D33DDAE-524F-4A4E-B5B8-621754FE3ADE}", Cx_gain = 1.530 },
    { CLSID = "{CBU_99}",                               Cx_gain = 1.201 },
    { CLSID = "{ADD3FAE1-EBF6-4EF9-8EFC-B36B5DDF1E6B}", Cx_gain = 1.871 },

    { CLSID = "{BRU33_2X_MK-82}",                       Cx_gain_empty = 0.335, Cx_gain_item = 1.653 },
    { CLSID = "{BRU33_2X_MK-82_Snakeye}",               Cx_gain_empty = 0.328, Cx_gain_item = 2.128 },
    { CLSID = "{BRU33_2X_MK-82Y}",                      Cx_gain_empty = 0.379, Cx_gain_item = 1.132 },
    { CLSID = "{BRU33_2X_MK-83}",                       Cx_gain_empty = 0.339, Cx_gain_item = 1.760 },
    { CLSID = "{BRU33_2X_MK-83AIR}",                    Cx_gain_empty = 0.339, Cx_gain_item = 1.760 },
    { CLSID = "{BRU33_2X_BDU-45}",                      Cx_gain_empty = 0.379, Cx_gain_item = 1.132 },
    { CLSID = "{BRU33_2X_BDU-45B}",                     Cx_gain_empty = 0.398, Cx_gain_item = 0.755 },
    { CLSID = "{BRU33_2X_GBU-12}",                      Cx_gain_empty = 0.373, Cx_gain_item = 1.178 },
    { CLSID = "{BRU33_2X_CBU-99}",                      Cx_gain_empty = 0.325, Cx_gain_item = 1.440 },
    { CLSID = "{BRU33_2X_ROCKEYE}",                     Cx_gain_empty = 0.341, Cx_gain_item = 1.496 },

    { CLSID = "{BRU33_LAU68}",                          Cx_gain = 0.406 },
    { CLSID = "{BRU33_2*LAU68}",                        Cx_gain = 0.443 },
    { CLSID = "{BRU33_LAU68_MK5}",                      Cx_gain = 0.406 },
    { CLSID = "{BRU33_2*LAU68_MK5}",                    Cx_gain = 0.443 },
    { CLSID = "{BRU33_LAU10}",                          Cx_gain = 0.589 },
    { CLSID = "{BRU33_2*LAU10}",                        Cx_gain = 0.699 },
    { CLSID = "{BRU33_LAU61}",                          Cx_gain = 0.692 },
    { CLSID = "{BRU33_2*LAU61}",                        Cx_gain = 0.846 },

    { CLSID = "{BRU41_6X_BDU-33}",                      Cx_gain_empty = 0.5,   Cx_gain_item = 0.581 },

    { CLSID = "{AGM-154A}",                             Type = 1, Cx_gain = 0.277 },
    { CLSID = "{9BCC2A2B-5708-4860-B1F1-053A18442067}", Type = 1, Cx_gain = 0.277 },
    { CLSID = "{BRU55_2*AGM-154A}",                     Type = 1, Cx_gain_empty = 0.371, Cx_gain_item = 0.277 },
    { CLSID = "{BRU55_2*AGM-154C}",                     Type = 1, Cx_gain_empty = 0.371, Cx_gain_item = 0.277 },

    { CLSID = "{GBU-31}",                               Cx_gain = 0.188 },
    { CLSID = "{GBU-31V3B}",                            Cx_gain = 0.292 },
    { CLSID = "{GBU_31_V_2B}",                          Cx_gain = 0.188 },
    { CLSID = "{GBU_31_V_4B}",                          Cx_gain = 0.188 },
    { CLSID = "{GBU_32_V_2B}" },
    { CLSID = "{GBU-24}",                               Cx_gain = 2.073 },
    { CLSID = "{GBU-38}",                               Cx_gain = 0.268 },
    { CLSID = "{BRU55_2*GBU-38}",                       Cx_gain_empty = 0.477, Cx_gain_item = 0.357 },
    { CLSID = "{BRU55_2*GBU-32}",                       Cx_gain_empty = 0.477, Cx_gain_item = 0.357 },

    { CLSID = "{BDU_45LG}",                             Cx_gain = 0.996 },
    { CLSID = "{BRU33_2X_BDU_45LG}",                    Cx_gain_empty = 0.373, Cx_gain_item = 1.178 },

    { CLSID = "{AGM_84D}",                              Type = 1, Cx_gain = 0.355 },
    { CLSID = "{AF42E6DF-9A60-46D8-A9A0-1708B241AADB}", Type = 1, Cx_gain = 0.519 },
    { CLSID = "{AGM_84H}",                              Type = 1, Cx_gain = 0.467 },
    { CLSID = "{AWW-13}",                               arg_value = 0.1, Cx_gain = 0.784 },

    { CLSID = "{FPU_8A_FUEL_TANK}" },

    { CLSID = "{BRU_42A_x3_ADM_141A}",                  Type = 1, Cx_gain_empty = 0.338, Cx_gain_item = 0.237 },
    { CLSID = "{BRU_42A_x2_ADM_141A}",                  Type = 1, Cx_gain_empty = 0.338, Cx_gain_item = 0.237 },
    { CLSID = "{BRU_42A_x1_ADM_141A}",                  Type = 1, Cx_gain_empty = 0.338, Cx_gain_item = 0.237 },

    { CLSID = "<CLEAN>", arg_value = 1, add_mass = -wingPylonMass },
}

local inboardLeft = {}
joinTbl(inboard, inboardLeft, {
    { CLSID = "{LAU-115 - AIM-120B}",   Cx_gain_empty = 0.786, Cx_gain_item = 0.543 },
    { CLSID = "{LAU-115 - AIM-120C}",   Cx_gain_empty = 0.786, Cx_gain_item = 0.543 },
})

local inboardRight = {}
joinTbl(inboard, inboardRight, {
    { CLSID = "{LAU-115 - AIM-120B_R}", Cx_gain_empty = 0.786, Cx_gain_item = 0.543 },
    { CLSID = "{LAU-115 - AIM-120C_R}", Cx_gain_empty = 0.786, Cx_gain_item = 0.543 },
})

local fuselageLeft = {
    { CLSID = "{8D399DDA-FF81-4F14-904D-099B34FE7918}", Cx_gain = 0.49 },  -- AIM-7M
    { CLSID = "{AIM-7F}",                               Cx_gain = 0.49 },  -- AIM-7F
    { CLSID = "{AIM-7H}",                               Cx_gain = 0.49 },  -- AIM-7H
    { CLSID = "{AIM-7P}",                               Cx_gain = 0.49 },  -- AIM-7P
    { CLSID = "{C8E06185-7CD6-4C90-959F-044679E90751}", Cx_gain = 0.435 }, -- AIM-120B
    { CLSID = "{40EF17B7-F508-45de-8566-6FFECC0C1AB8}", Cx_gain = 0.435 }, -- AIM-120C
    { CLSID = "{AAQ-28_LEFT}", forbidden = { { station = 5, loadout = { "{A111396E-D3E8-4b9c-8AC9-2432489304D5}" } } }, arg_value = 1,   add_mass = -lau116Mass }, -- Litening
    { CLSID = "{AN_ASQ_228}",  forbidden = { { station = 5, loadout = { "{A111396E-D3E8-4b9c-8AC9-2432489304D5}" } } }, arg_value = 0.2, add_mass = -lau116Mass }, -- ATFLIR
}

local fuselageRight = {
    { CLSID = "{8D399DDA-FF81-4F14-904D-099B34FE7918}", Cx_gain = 0.49 },
    { CLSID = "{AIM-7F}",                               Cx_gain = 0.49 },
    { CLSID = "{AIM-7H}",                               Cx_gain = 0.49 },
    { CLSID = "{AIM-7P}",                               Cx_gain = 0.49 },
    { CLSID = "{C8E06185-7CD6-4C90-959F-044679E90751}", Cx_gain = 0.435 },
    { CLSID = "{40EF17B7-F508-45de-8566-6FFECC0C1AB8}", Cx_gain = 0.435 },
}

local centerline = {
    { CLSID = "{BCE4E030-38E9-423E-98ED-24BE3DA87C32}", Cx_gain = 1.240 },
    { CLSID = "{Mk82SNAKEYE}",                          Cx_gain = 1.773 },
    { CLSID = "{Mk_82Y}",                               Cx_gain = 0.943 },
    { CLSID = "{7A44FF09-527C-4B7E-B42B-3F111CFE50FB}", Cx_gain = 1.466 },
    { CLSID = "{Mk_83AIR}",                             Cx_gain = 1.466 },
    { CLSID = "{AB8B8299-F1CC-4359-89B5-2172E0CF4A5A}", Cx_gain = 1.296 },
    { CLSID = "{BDU_45}",                               Cx_gain = 0.944 },
    { CLSID = "{BDU_45B}",                              Cx_gain = 0.566 },
    { CLSID = "{CBU_99}",                               Cx_gain = 1.201 },
    { CLSID = "{ADD3FAE1-EBF6-4EF9-8EFC-B36B5DDF1E6B}", Cx_gain = 1.871 },

    { CLSID = "{BRU33_2X_MK-82}",                       Cx_gain_empty = 0.335, Cx_gain_item = 1.653 },
    { CLSID = "{BRU33_2X_MK-82_Snakeye}",               Cx_gain_empty = 0.328, Cx_gain_item = 2.128 },
    { CLSID = "{BRU33_2X_MK-82Y}",                      Cx_gain_empty = 0.379, Cx_gain_item = 1.132 },
    { CLSID = "{BRU33_2X_BDU-45}",                      Cx_gain_empty = 0.379, Cx_gain_item = 1.132 },
    { CLSID = "{BRU33_2X_BDU-45B}",                     Cx_gain_empty = 0.398, Cx_gain_item = 0.755 },
    { CLSID = "{BRU33_2X_CBU-99}",                      Cx_gain_empty = 0.325, Cx_gain_item = 1.440 },
    { CLSID = "{BRU33_2X_ROCKEYE}",                     Cx_gain_empty = 0.341, Cx_gain_item = 1.496 },

    { CLSID = "{A111396E-D3E8-4b9c-8AC9-2432489304D5}", forbidden = { { station = 4, loadout = { "{AAQ-28_LEFT}", "{AN_ASQ_228}" } } }, arg_value = 0.1, Cx_gain = 3.559 }, -- Litening
    { CLSID = "{AWW-13}",                               arg_value = 0.1, Cx_gain = 0.784 },
    { CLSID = "{FPU_8A_FUEL_TANK}",                     Cx_gain = 0.691 },

    { CLSID = "<CLEAN>", arg_value = 1, add_mass = -ctrPylonMass },
}

-------------------------------------------------------------------------------
-- Standalone Aircraft Table ("EF-18M")
-------------------------------------------------------------------------------
local EF_18M = {
    -- Distinct Database & UI Identity
    Name                 = "EF-18M",
    DisplayName          = _("EF-18M Hornet (C.15M)"),
    DisplayNameShort     = _("EF-18M"),
    date_of_introduction = 2004.01,
    encyclopedia_hidden  = false,

    -- Operator Assignment (Spain -> Ala 12 / Ala 15 / Ala 46; auto-merged to CJTF/Aggressors)
    Countries            = { "Spain" },
    country_of_origin    = "SPN",

    -- Isolated Input Profile & Zero-Copy Stock Spanish Liveries
    input_profile_entry  = "EF-18M",
    livery_entry         = "FA-18C_hornet",

    -- External 3D Model & Mission Editor Presentation
    Shape                = "fa-18c",
    Picture              = "FA-18A.png",
    mapclasskey          = "P0091000024",
    WorldID              = WSTYPE_PLACEHOLDER,
    Rate                 = "50",

    -- Retain username = "FA-18C_hornet" in shape_table_data so native Hornet
    -- sounders, pilot skeletal animations, and EFM avionics bind cleanly.
    shape_table_data = {
        {
            file        = "fa-18c",
            username    = "FA-18C_hornet",
            index       = WSTYPE_PLACEHOLDER,
            life        = 20,
            vis         = 3,
            desrt       = "F_A-18C_destr",
            fire        = { 300, 2 },
            classname   = "lLandPlane",
            positioning = "BYNORMAL",
        },
        {
            name = "F_A-18C_destr",
            file = "f-18c-oblomok",
            fire = { 0, 1 },
        },
    },

    attribute = {
        wsType_Air,
        wsType_Airplane,
        wsType_Fighter,
        WSTYPE_PLACEHOLDER,
        "Multirole fighters",
        "Refuelable",
        "Datalink",
        "Link16",
        "Link4",
        "ACLS",
    },

    Categories     = { "{78EFB7A2-FD52-4b57-A6A6-3BF0E1D6555F}", "Interceptor" },
    CanopyGeometry = makeAirplaneCanopyGeometry(LOOK_AVERAGE, LOOK_AVERAGE, LOOK_GOOD),

    Tasks = {
        aircraft_task(CAP),
        aircraft_task(Escort),
        aircraft_task(FighterSweep),
        aircraft_task(Intercept),
        aircraft_task(PinpointStrike),
        aircraft_task(CAS),
        aircraft_task(GroundAttack),
        aircraft_task(RunwayAttack),
        aircraft_task(SEAD),
        aircraft_task(AFAC),
        aircraft_task(AntishipStrike),
        aircraft_task(Reconnaissance),
    },
    DefaultTask = aircraft_task(CAP),

    LandRWCategories = {
        [1] = { Name = "AircraftCarrier With Arresting Gear" },
    },
    TakeOffRWCategories = {
        [1] = { Name = "AircraftCarrier With Catapult" },
    },

    -- Mass, Dimensions & AI Flight Envelope
    EmptyWeight              = "11382",
    MaxFuelWeight            = "4900",
    MaxTakeOffWeight         = "23541",
    MaxHeight                = "18200",
    MaxSpeed                 = "1920",
    WingSpan                 = "11.43",

    M_empty                  = 11382,
    M_nominal                = 16651,
    M_max                    = 23541,
    M_fuel_max               = 4900,
    H_max                    = 18200,
    CAS_min                  = 62,
    V_opt                    = 180,
    V_take_off               = 69,
    V_land                   = 65,
    V_max_sea_level          = 361.1,
    V_max_h                  = 541.7,
    Vy_max                   = 254,
    Mach_max                 = 1.8,
    Ny_min                   = -3,
    Ny_max                   = 7,
    Ny_max_e                 = 7.5,
    AOA_take_off             = 0.16,
    bank_angle_max           = 78,
    range                    = 1520,

    engines_count            = 2,
    has_afteburner           = true,
    has_speedbrake           = true,
    brakeshute_name          = 0,
    average_fuel_consumption = 0.85,
    thrust_sum_max           = 12000,
    thrust_sum_ab            = 19580,

    length                   = 17.07,
    height                   = 4.66,
    wing_area                = 37,
    wing_span                = 11.43,
    wing_type                = FOLDED_WING,
    wing_tip_pos             = { -2.466, 0.115, 5.73 },

    flaps_maneuver           = 0.5,
    stores_number            = 10,
    radar_can_see_ground     = true,
    RCS                      = 5,
    detection_range_max      = 160,
    IR_emission_coeff        = 0.75,
    IR_emission_coeff_ab     = 4.0,
    air_refuel_receptacle_pos = { 6.731, 0.825, 0.492 },
    tanker_type              = 2,
    EPLRS                    = true,
    TACAN_AA                 = true,
    DTC                      = true,

    -- Landing Gear Geometry
    tand_gear_max                            = 3.73,
    nose_gear_pos                            = { 2.9851, -2.221, 0 },
    nose_gear_amortizer_direct_stroke        = 0.0,
    nose_gear_amortizer_reversal_stroke      = -0.54,
    nose_gear_amortizer_normal_weight_stroke = -0.4,
    nose_gear_wheel_diameter                 = 0.5385,
    nose_gear_door_close_after_retract       = false,

    main_gear_pos                            = { -2.4378, -2.383, 1.55 },
    main_gear_amortizer_direct_stroke        = 0.0,
    main_gear_amortizer_reversal_stroke      = -0.64258,
    main_gear_amortizer_normal_weight_stroke = -0.50,
    main_gear_wheel_diameter                 = 0.68,
    main_gear_door_close_after_retract       = false,

    launch_bar_connected_arg_value           = launch_bar_connected_arg_value_,

    -- Sensors & Countermeasures (AN/APG-73 + AN/ALQ-165 + 120 ALE-47/39 dispensers)
    Sensors = {
        RADAR = "AN/APG-73",
        RWR   = "Abstract RWR",
    },
    Countermeasures = {
        ECM = { "AN/ALQ-165" },
    },
    passivCounterm = {
        CMDS_Edit            = true,
        SingleChargeTotal    = 120,
        chaff                = { default = 60, increment = 10, chargeSz = 1 },
        flare                = { default = 60, increment = 10, chargeSz = 1 },
        preferred_flare_kind = 2,
    },
    chaff_flare_dispenser = {
        [1] = { dir = { 0, -1, 0 }, pos = { -0.94, -0.71, -0.843 } },
        [2] = { dir = { 0, -1, 0 }, pos = { -1.19, -0.71, -0.843 } },
        [3] = { dir = { 0, -1, 0 }, pos = { -0.94, -0.71,  0.843 } },
        [4] = { dir = { 0, -1, 0 }, pos = { -1.19, -0.71,  0.843 } },
    },

    -- Hardpoints (Stations 1..10)
    Pylons = {
        pylon(1, 0, -2.218, -0.063, -5.779,
            { use_full_connector_position = true, connector = "Pylon1" },
            tips
        ),
        pylon(2, 0, -1.212, -0.487, -3.369,
            { arg = 309, arg_value = 0, use_full_connector_position = true, connector = "Pylon2", mass = wingPylonMass },
            outboardLeft
        ),
        pylon(3, 0, -1.069, -0.42, -2.212,
            { arg = 310, arg_value = 0, use_full_connector_position = true, connector = "Pylon3", mass = wingPylonMass },
            inboardLeft
        ),
        pylon(4, 1, -2.321, -0.654, -1.044,
            { arg = 311, arg_value = 0, use_full_connector_position = true, connector = "Pylon4", mass = lau116Mass, eject_dir = { 0, -0.9085, -0.4179 } },
            fuselageLeft
        ),
        pylon(5, 1, 0, -0.652, 0.000000,
            { arg = 312, arg_value = 0, use_full_connector_position = true, connector = "Pylon5", mass = ctrPylonMass },
            centerline
        ),
        pylon(6, 1, -2.321, -0.654, 1.044,
            { arg = 313, arg_value = 0, use_full_connector_position = true, connector = "Pylon6", mass = lau116Mass, eject_dir = { 0, -0.9085, 0.4179 } },
            fuselageRight
        ),
        pylon(7, 0, -1.069, -0.42, 2.212,
            { arg = 314, arg_value = 0, use_full_connector_position = true, connector = "Pylon7", mass = wingPylonMass },
            inboardRight
        ),
        pylon(8, 0, -1.212, -0.487, 3.369,
            { arg = 315, arg_value = 0, use_full_connector_position = true, connector = "Pylon8", mass = wingPylonMass },
            outboardRight
        ),
        pylon(9, 0, -2.218, -0.063, 5.779,
            { use_full_connector_position = true, connector = "Pylon9" },
            tips
        ),
        pylon(10, 2, -8.1, 0.1, -0.49,
            { connector = "disable", DisplayName = _("SMK") },
            {
                { CLSID = "{INV-SMOKE-RED}" },
                { CLSID = "{INV-SMOKE-GREEN}" },
                { CLSID = "{INV-SMOKE-BLUE}" },
                { CLSID = "{INV-SMOKE-WHITE}" },
                { CLSID = "{INV-SMOKE-YELLOW}" },
                { CLSID = "{INV-SMOKE-ORANGE}" },
            }
        ),
    },

    -- Internal M61A1 20mm Cannon
    Guns = {
        gun_mount("M_61",
            {
                mixes = {
                    { 1 },
                    { 2 },
                    { 3 },
                    { 4, 5 },
                    { 6 },
                    { 7, 8 },
                },
                count = 578,
            },
            {
                supply_position      = { 6.0, 0.0, 0.0 },
                muzzle_pos_connector = "Gun_point_00",
                effects = {
                    { name = "FireEffect" },
                    { name = "SmokeEffect", sparks_enabled = true },
                },
            }
        ),
    },
    ammo_type = {
        _("HEI-T High Explosive Incendiary-Tracer"),
        _("HEI High Explosive Incendiary"),
        _("AP Armor Piercing"),
        _("TP Target Practice-Tracer"),
        _("SAPHEI High Explosive Armor Piercing PGU"),
        _("TP Target Practice-Tracer PGU"),
    },

    -- Dual ARC-210 Radios (EdAE UHF/VHF tactical channel defaults)
    HumanRadio = {
        frequency     = 251.0,
        editable      = true,
        minFrequency  = 30.000,
        maxFrequency  = 399.975,
        rangeFrequency = {
            { min =  30.0, max =  87.995, modulation = MODULATION_FM },
            { min = 118.0, max = 135.995, modulation = MODULATION_AM },
            { min = 136.0, max = 155.995, modulation = MODULATION_AM_AND_FM, modulationDef = MODULATION_FM },
            { min = 156.0, max = 173.995, modulation = MODULATION_FM },
            { min = 225.0, max = 399.975, modulation = MODULATION_AM_AND_FM, modulationDef = MODULATION_AM },
        },
        modulation = MODULATION_AM,
    },
    panelRadio = {
        [1] = {
            name = _("COMM 1: ARC-210"),
            range = {
                { min =  30.0, max =  87.995, modulation = MODULATION_FM },
                { min = 118.0, max = 135.995, modulation = MODULATION_AM },
                { min = 136.0, max = 155.995, modulation = MODULATION_AM_AND_FM, modulationDef = MODULATION_FM },
                { min = 156.0, max = 173.995, modulation = MODULATION_FM },
                { min = 225.0, max = 399.975, modulation = MODULATION_AM_AND_FM, modulationDef = MODULATION_AM },
            },
            channels = {
                [1]  = { name = _("Channel 1"),  default = 251.0, connect = true }, -- Ala 12 / Torrejón TWR UHF
                [2]  = { name = _("Channel 2"),  default = 257.8 },                 -- Zaragoza TWR UHF (Ala 15)
                [3]  = { name = _("Channel 3"),  default = 259.0 },                 -- Gando TWR UHF (Ala 46)
                [4]  = { name = _("Channel 4"),  default = 122.1 },                 -- NATO Common VHF TWR
                [5]  = { name = _("Channel 5"),  default = 130.1 },                 -- Zaragoza APP VHF
                [6]  = { name = _("Channel 6"),  default = 121.5 },                 -- VHF Guard
                [7]  = { name = _("Channel 7"),  default = 243.0 },                 -- UHF Guard
                [8]  = { name = _("Channel 8"),  default = 264.0 },
                [9]  = { name = _("Channel 9"),  default = 265.0 },
                [10] = { name = _("Channel 10"), default = 256.0 },
                [11] = { name = _("Channel 11"), default = 254.0 },
                [12] = { name = _("Channel 12"), default = 250.0 },
                [13] = { name = _("Channel 13"), default = 270.0 },
                [14] = { name = _("Channel 14"), default = 255.0 },
                [15] = { name = _("Channel 15"), default = 262.0 },
                [16] = { name = _("Channel 16"), default = 268.0 },
                [17] = { name = _("Channel 17"), default = 269.0 },
                [18] = { name = _("Channel 18"), default = 260.0 },
                [19] = { name = _("Channel 19"), default = 263.0 },
                [20] = { name = _("Channel 20"), default = 305.0 },
            },
        },
        [2] = {
            name = _("COMM 2: ARC-210"),
            range = {
                { min =  30.0, max =  87.995, modulation = MODULATION_FM },
                { min = 118.0, max = 135.995, modulation = MODULATION_AM },
                { min = 136.0, max = 155.995, modulation = MODULATION_AM_AND_FM, modulationDef = MODULATION_FM },
                { min = 156.0, max = 173.995, modulation = MODULATION_FM },
                { min = 225.0, max = 399.975, modulation = MODULATION_AM_AND_FM, modulationDef = MODULATION_AM },
            },
            channels = {
                [1]  = { name = _("Channel 1"),  default = 305.0 }, -- Tac Flight 1
                [2]  = { name = _("Channel 2"),  default = 310.5 }, -- Tac Flight 2
                [3]  = { name = _("Channel 3"),  default = 288.0 }, -- GCI / POA (Pegaso / Polo)
                [4]  = { name = _("Channel 4"),  default = 292.5 }, -- AAR Tanker (TK.23 / KC-130)
                [5]  = { name = _("Channel 5"),  default = 243.0 }, -- UHF Guard
                [6]  = { name = _("Channel 6"),  default = 250.0 },
                [7]  = { name = _("Channel 7"),  default = 270.0 },
                [8]  = { name = _("Channel 8"),  default = 257.0 },
                [9]  = { name = _("Channel 9"),  default = 255.0 },
                [10] = { name = _("Channel 10"), default = 262.0 },
                [11] = { name = _("Channel 11"), default = 259.0 },
                [12] = { name = _("Channel 12"), default = 268.0 },
                [13] = { name = _("Channel 13"), default = 269.0 },
                [14] = { name = _("Channel 14"), default = 260.0 },
                [15] = { name = _("Channel 15"), default = 263.0 },
                [16] = { name = _("Channel 16"), default = 261.0 },
                [17] = { name = _("Channel 17"), default = 267.0 },
                [18] = { name = _("Channel 18"), default = 251.0 },
                [19] = { name = _("Channel 19"), default = 253.0 },
                [20] = { name = _("Channel 20"), default = 266.0 },
            },
        },
    },

    -- Spanish Air Force (Ejercito del Aire y del Espacio) Callsigns
    InheriteCommonCallnames = true,
    SpecificCallnames = {
        ["Spain"] = {
            { _("Halcon"), "Halcon" }, -- Ala 46 (462 Escuadron)
            { _("Lince"),  "Lince"  }, -- Ala 12 (122 Escuadron)
            { _("Poker"),  "Poker"  }, -- Ala 12 (121 Escuadron)
            { _("Gato"),   "Gato"   }, -- Ala 12
            { _("Titan"),  "Titan"  }, -- Ala 15
            { _("Marte"),  "Marte"  }, -- Ala 15 (152 Escuadron)
            { _("Dardo"),  "Dardo"  }, -- Ala 15 (151 Escuadron)
            { _("Sombra"), "Sombra" }, -- Tactical EdAE
        },
        ["USA"] = {
            { _("Hornet"), "Hornet" },
            { _("Squid"),  "Squid"  },
            { _("Ragin"),  "Ragin"  },
            { _("Roman"),  "Roman"  },
            { _("Sting"),  "Sting"  },
            { _("Jury"),   "Jury"   },
        },
    },

    -- Engine Nozzles & Crew
    engines_nozzles = {
        [1] = {
            pos                        = { -8.005, -0.003, -0.48 },
            elevation                  = -1.5,
            diameter                   = 0.765,
            exhaust_length_ab          = 4,
            exhaust_length_ab_K        = 0.707,
            smokiness_level            = 0.05,
            afterburner_effect_texture = "afterburner_f-18c",
        },
        [2] = {
            pos                        = { -8.005, -0.003, 0.48 },
            elevation                  = -1.5,
            diameter                   = 0.765,
            exhaust_length_ab          = 4,
            exhaust_length_ab_K        = 0.707,
            smokiness_level            = 0.05,
            afterburner_effect_texture = "afterburner_f-18c",
            afterburner_light_color    = { 1, 1, 1 },
        },
    },

    crew_members = {
        [1] = {
            ejection_seat_name       = "pilot_f18_seat",
            pilot_name               = "pilot_f18",
            drop_canopy_name         = "fa-18c_fonar",
            canopy_pos               = { 0, 0, 0 },
            pos                      = { 3.5, 0.578, 0 },
            bailout_arg              = -1,
            skeleton_crew_class_name = "woCharacterPilot",
            skeleton_crew_unit_name  = "Crew FA-18C",
            skeleton_crew_connector  = "seat_pilot",
            ejection_seat_connector  = "center",
        },
    },

    mechanimations = {
        Door0 = {
            { Transition = { "Close", "Open" },  Sequence = { { C = { { "Arg", 38, "to", 0.9, "in", 9.0 } } } }, Flags = { "Reversible" } },
            { Transition = { "Open", "Close" },  Sequence = { { C = { { "Arg", 38, "to", 0.0, "in", 6.0 } } } }, Flags = { "Reversible", "StepsBackwards" } },
            { Transition = { "Any", "Bailout" }, Sequence = { { C = { { "JettisonCanopy", 0 } } } } },
        },
        FoldableWings = {
            {
                Transition = { "Retract", "Extend" },
                Sequence = {
                    { C = { { "Arg", 8,  "to", 0.0, "in", 5.0 } } },
                    { C = { { "Arg", 19, "to", 0.0, "in", 0.3 } } },
                },
                Flags = { "Reversible" },
            },
            {
                Transition = { "Extend", "Retract" },
                Sequence = {
                    { C = { { "Arg", 8,  "to", 1.0, "in", 15.0 } } },
                    { C = { { "Arg", 19, "to", 1.0, "in", 0.3 } } },
                },
                Flags = { "Reversible", "StepsBackwards" },
            },
        },
        ServiceHatches = {
            { Transition = { "Close", "Open" }, Sequence = { { C = { { "PosType", 3 }, { "Sleep", "for", 30.0 } } }, { C = { { "Arg", 24, "set", 1.0 } } } } },
            { Transition = { "Open", "Close" }, Sequence = { { C = { { "PosType", 6 }, { "Sleep", "for", 5.0 } } },  { C = { { "Arg", 24, "set", 0.0 } } } } },
        },
        CrewLadder = {
            { Transition = { "Dismantle", "Erect" }, Sequence = { { C = { { "Arg", 323, "to", 1.0, "in", 3.0 } } } } },
            { Transition = { "Erect", "Dismantle" }, Sequence = { { C = { { "Arg", 323, "to", 0.0, "in", 3.0 } } } } },
        },
        LaunchBar = {
            { Transition = { "Retract", "Extend" }, Sequence = { { C = { { "ChangeDriveTo", "HydraulicGravityAssisted" }, { "VelType", 3 }, { "Arg", 85, "to", 0.881, "in", 4.4 } } } } },
            { Transition = { "Retract", "Stage" },  Sequence = { { C = { { "ChangeDriveTo", "HydraulicGravityAssisted" }, { "VelType", 3 }, { "Arg", 85, "to", 0.815, "in", 4.4 } } } } },
            { Transition = { "Any", "Retract" },    Sequence = { { C = { { "ChangeDriveTo", "Hydraulic" },                { "VelType", 2 }, { "Arg", 85, "to", 0.000, "in", 4.5 } } } } },
            {
                Transition = { "Extend", "Stage" },
                Sequence = {
                    { C = { { "ChangeDriveTo", "Mechanical" }, { "Sleep", "for", 0.000 } } },
                    { C = { { "Arg", 85, "from", 0.881, "to", 0.766, "in", 0.600 } } },
                    { C = { { "Arg", 85, "from", 0.766, "to", 0.753, "in", 0.200 } } },
                    { C = { { "Sleep", "for", 0.15 } } },
                    { C = { { "Arg", 85, "from", 0.753, "to", 0.784, "in", 0.1, "sign", 2 } } },
                    { C = { { "Arg", 85, "from", 0.784, "to", 0.881, "in", 1.0 } } },
                },
            },
            {
                Transition = { "Stage", "Pull" },
                Sequence = {
                    { C = { { "ChangeDriveTo", "Mechanical" }, { "VelType", 2 }, { "Arg", 85, "from", 0.881, "to", launch_bar_connected_arg_value_, "in", 0.15 } } },
                    { C = { { "ChangeDriveTo", "Mechanical" }, { "VelType", 2 }, { "Arg", 85, "to", 0.78, "speed", 0.1 } } },
                    { C = { { "ChangeDriveTo", "Mechanical" }, { "VelType", 2 }, { "Arg", 85, "to", 0.7792, "speed", 0.02 } } },
                },
            },
            { Transition = { "Stage", "Extend" }, Sequence = { { C = { { "ChangeDriveTo", "HydraulicGravityAssisted" }, { "VelType", 3 }, { "Arg", 85, "from", 0.815, "to", 0.881, "in", 0.2 } } } } },
        },
        Crewman0Gestures = {
            {
                Transition = { "Any", "GestureSaluteLeft" },
                Sequence = {
                    {
                        C = {
                            { "Arg", 39,  "to", 0.0, "speed", 0.50 },
                            { "Arg", 99,  "to", 0.0, "speed", 0.50 },
                            { "Arg", 500, "to", 0.0, "speed", 5.0 },
                            { "Arg", 395, "to", 0.0, "speed", 5.0 },
                            { "Arg", 501, "to", 0.0, "speed", 5.0 },
                            { "Arg", 396, "to", 0.0, "speed", 5.0 },
                            { "Arg", 530, "to", 0.0, "speed", 5.0 },
                            { "Arg", 531, "to", 0.0, "speed", 5.0 },
                            { "Arg", 521, "set", 0.01 },
                        },
                    },
                    { C = { { "Arg", 521, "from", 0.01, "to", 0.6, "in", 2.0 } } },
                    { C = { { "Arg", 521, "from", 0.6,  "to", 1.0, "in", 1.5 } } },
                    { C = { { "Arg", 522, "set", 0.01 } } },
                },
            },
            {
                Transition = { "Any", "GestureSaluteRight" },
                Sequence = {
                    {
                        C = {
                            { "Arg", 39,  "to", 0.0, "speed", 0.50 },
                            { "Arg", 99,  "to", 0.0, "speed", 0.50 },
                            { "Arg", 500, "to", 0.0, "speed", 5.0 },
                            { "Arg", 395, "to", 0.0, "speed", 5.0 },
                            { "Arg", 501, "to", 0.0, "speed", 5.0 },
                            { "Arg", 396, "to", 0.0, "speed", 5.0 },
                            { "Arg", 530, "to", 0.0, "speed", 5.0 },
                            { "Arg", 531, "to", 0.0, "speed", 5.0 },
                            { "Arg", 520, "set", 0.01 },
                        },
                    },
                    { C = { { "Arg", 520, "from", 0.01, "to", 0.55, "in", 2.0 } } },
                    { C = { { "Arg", 520, "from", 0.55, "to", 1.0,  "in", 1.7 } } },
                    { C = { { "Arg", 522, "set", 0.01 } } },
                },
            },
            {
                Transition = { "Any", "GestureSaluteTakeOffFinalize" },
                Sequence = {
                    { C = { { "Arg", 522, "to", 1.0, "speed", 0.33 } } },
                    {
                        C = {
                            { "Arg", 522, "set", 0.0 },
                            { "Arg", 521, "set", 0.0 },
                            { "Arg", 520, "set", 0.0 },
                        },
                    },
                },
            },
            {
                Transition = { "Any", "GestureSaluteTaxi" },
                Sequence = {
                    {
                        C = {
                            { "Arg", 99,  "to", 0.0, "speed", 0.50 },
                            { "Arg", 500, "to", 0.0, "speed", 5.0 },
                            { "Arg", 395, "to", 0.0, "speed", 5.0 },
                            { "Arg", 501, "to", 0.0, "speed", 5.0 },
                            { "Arg", 396, "to", 0.0, "speed", 5.0 },
                            { "Arg", 530, "to", 0.0, "speed", 5.0 },
                            { "Arg", 531, "to", 0.0, "speed", 5.0 },
                            { "Arg", 520, "set", 0.01 },
                        },
                    },
                    { C = { { "Arg", 520, "from", 0.01, "to", 0.55, "in", 2.0 } } },
                    { C = { { "Arg", 520, "from", 0.55, "to", 0.0,  "in", 2.0 } } },
                },
            },
            { Transition = { "Any", "GestureSaluteReset" }, Sequence = { { C = { { "Sleep", "for", 0.0 } } } } },
        },
    },

    net_animation = {
        2, 13, 14, 25, 84, 85, 89, 90, 274, 336,
        39, 99,
        506, 507, 508, 509,
        459,
        500, 501, 502, 503,
        395, 396, 397, 398, 420,
        539,
        520, 521, 522,
        530, 531, 532,
        533,
    },

    fires_pos = {
        [1]  = { -0.232, 0.262,  0 },
        [2]  = { -1.938, 0.08,   1.344 },
        [3]  = { -1.945, 0.056, -1.359 },
        [4]  = { -2.52,  0.265,  3.274 },
        [5]  = { -2.52,  0.265, -3.274 },
        [6]  = { -2.73,  0.255,  4.634 },
        [7]  = { -2.73,  0.255, -4.634 },
        [8]  = { -7.128, 0.039,  0.5 },
        [9]  = { -7.728, 0.039, -0.5 },
        [10] = { -7.728, 0.039,  0.5 },
        [11] = { -7.728, 0.039, -0.5 },
    },

    -- Point directly to ED CoreMods vapor script (never relative to Saved Games)
    effects_presets = {
        { effect = "APU_STARTUP_BLAST", preset = "F18", ttl = 3.0 },
        { effect = "OVERWING_VAPOR",    file = "CoreMods/aircraft/FA-18C/Effects/FA-18C_overwingVapor.lua" },
    },

    Failures = {
        { id = "Failure_Elec_UtilityBattery",             label = _("Utility Battery FAILURE"),                          enable = false, hh = 0, mm = 0, mmint = 1, prob = 100 },
        { id = "Failure_Elec_EmergencyBattery",           label = _("Emergency Battery FAILURE"),                        enable = false, hh = 0, mm = 0, mmint = 1, prob = 100 },
        { id = "Failure_Elec_LeftGenerator",              label = _("Left Generator FAILURE"),                           enable = false, hh = 0, mm = 0, mmint = 1, prob = 100 },
        { id = "Failure_Elec_RightGenerator",             label = _("Right Generator FAILURE"),                          enable = false, hh = 0, mm = 0, mmint = 1, prob = 100 },
        { id = "Failure_Elec_LeftTransformerRectifier",   label = _("Left Transformer-Rectifier FAILURE"),               enable = false, hh = 0, mm = 0, mmint = 1, prob = 100 },
        { id = "Failure_Elec_RightTransformerRectifier",  label = _("Right Transformer-Rectifier FAILURE"),              enable = false, hh = 0, mm = 0, mmint = 1, prob = 100 },
        { id = "Failure_Hyd_HYD1A_Leak",                  label = _("HYD 1A LEAKAGE"),                                   enable = false, hh = 0, mm = 0, mmint = 1, prob = 100 },
        { id = "Failure_Hyd_HYD1B_Leak",                  label = _("HYD 1B LEAKAGE"),                                   enable = false, hh = 0, mm = 0, mmint = 1, prob = 100 },
        { id = "Failure_Hyd_HYD2A_Leak",                  label = _("HYD 2A LEAKAGE"),                                   enable = false, hh = 0, mm = 0, mmint = 1, prob = 100 },
        { id = "Failure_Hyd_HYD2B_Leak",                  label = _("HYD 2B LEAKAGE"),                                   enable = false, hh = 0, mm = 0, mmint = 1, prob = 100 },
        { id = "Failure_Hyd_IsolatedHYD2BSystem_Leak",    label = _("Isolated HYD 2B System LEAKAGE"),                   enable = false, hh = 0, mm = 0, mmint = 1, prob = 100 },
        { id = "Failure_PP_EngL_Main_FFCS",               label = _("Left Engine: Main Fuel Flow Control System FAILURE"),  enable = false, hh = 0, mm = 0, mmint = 1, prob = 100 },
        { id = "Failure_PP_EngR_Main_FFCS",               label = _("Right Engine: Main Fuel Flow Control System FAILURE"), enable = false, hh = 0, mm = 0, mmint = 1, prob = 100 },
        { id = "Failure_PP_EngL_AB_FFCS",                 label = _("Left Engine: AB Fuel Flow Control System FAILURE"),    enable = false, hh = 0, mm = 0, mmint = 1, prob = 100 },
        { id = "Failure_PP_EngR_AB_FFCS",                 label = _("Right Engine: AB Fuel Flow Control System FAILURE"),   enable = false, hh = 0, mm = 0, mmint = 1, prob = 100 },
        { id = "Failure_PP_EngL_Nozzle_CS",               label = _("Left Engine: Nozzle Control System FAILURE"),       enable = false, hh = 0, mm = 0, mmint = 1, prob = 100 },
        { id = "Failure_PP_EngR_Nozzle_CS",               label = _("Right Engine: Nozzle Control System FAILURE"),      enable = false, hh = 0, mm = 0, mmint = 1, prob = 100 },
        { id = "Failure_PP_EngL_OilLeak",                 label = _("Left Engine: Oil LEAKAGE"),                         enable = false, hh = 0, mm = 0, mmint = 1, prob = 100 },
        { id = "Failure_PP_EngR_OilLeak",                 label = _("Right Engine: Oil LEAKAGE"),                        enable = false, hh = 0, mm = 0, mmint = 1, prob = 100 },
        { id = "Failure_PP_LeftPTS",                      label = _("Left PTS FAILURE"),                                 enable = false, hh = 0, mm = 0, mmint = 1, prob = 100 },
        { id = "Failure_PP_RightPTS",                     label = _("Right PTS FAILURE"),                                enable = false, hh = 0, mm = 0, mmint = 1, prob = 100 },
        { id = "Failure_PP_LeftAMAD_OilLeak",             label = _("Left AMAD Oil LEAKAGE"),                            enable = false, hh = 0, mm = 0, mmint = 1, prob = 100 },
        { id = "Failure_PP_RightAMAD_OilLeak",            label = _("Right AMAD Oil LEAKAGE"),                           enable = false, hh = 0, mm = 0, mmint = 1, prob = 100 },
        { id = "Failure_Fuel_LeftBoostPump",              label = _("Left Boost Pump FAILURE"),                          enable = false, hh = 0, mm = 0, mmint = 1, prob = 100 },
        { id = "Failure_Fuel_RightBoostPump",             label = _("Right Boost Pump FAILURE"),                         enable = false, hh = 0, mm = 0, mmint = 1, prob = 100 },
        { id = "Failure_Fuel_Tank1Transfer",              label = _("Tank 1 Transfer FAILURE"),                          enable = false, hh = 0, mm = 0, mmint = 1, prob = 100 },
        { id = "Failure_Fuel_Tank4Transfer",              label = _("Tank 4 Transfer FAILURE"),                          enable = false, hh = 0, mm = 0, mmint = 1, prob = 100 },
        { id = "Failure_Fuel_ExtTankTransferL",           label = _("External Left Wing Tank Transfer FAILURE"),         enable = false, hh = 0, mm = 0, mmint = 1, prob = 100 },
        { id = "Failure_Fuel_ExtTankTransferR",           label = _("External Right Wing Tank Transfer FAILURE"),        enable = false, hh = 0, mm = 0, mmint = 1, prob = 100 },
        { id = "Failure_Fuel_ExtTankTransferC",           label = _("External Centerline Tank Transfer FAILURE"),        enable = false, hh = 0, mm = 0, mmint = 1, prob = 100 },
        { id = "Failure_Fuel_QuantityGaging",             label = _("Fuel Quantity Gaging System FAILURE"),              enable = false, hh = 0, mm = 0, mmint = 1, prob = 100 },
        { id = "Failure_Gear_WOW",                        label = _("WOW System FAILURE"),                               enable = false, hh = 0, mm = 0, mmint = 1, prob = 100 },
        { id = "Failure_Gear_NWS",                        label = _("NWS FAILURE"),                                      enable = false, hh = 0, mm = 0, mmint = 1, prob = 100 },
        { id = "Failure_ECS_Valve",                       label = _("ECS Valve FAILURE"),                                enable = false, hh = 0, mm = 0, mmint = 1, prob = 100 },
        { id = "Failure_ECS_OBOGS",                       label = _("OBOGS FAILURE"),                                    enable = false, hh = 0, mm = 0, mmint = 1, prob = 100 },
        { id = "Failure_Ctrl_LEF",                        label = _("LEF FAILURE"),                                      enable = false, hh = 0, mm = 0, mmint = 1, prob = 100 },
        { id = "Failure_Ctrl_Aileron",                    label = _("Aileron FAILURE"),                                  enable = false, hh = 0, mm = 0, mmint = 1, prob = 100 },
        { id = "Failure_Ctrl_FCS_Ch1",                    label = _("FCS Channel 1 FAILURE"),                            enable = false, hh = 0, mm = 0, mmint = 1, prob = 100 },
        { id = "Failure_Ctrl_FCS_Ch2",                    label = _("FCS Channel 2 FAILURE"),                            enable = false, hh = 0, mm = 0, mmint = 1, prob = 100 },
        { id = "Failure_Ctrl_FCS_Ch3",                    label = _("FCS Channel 3 FAILURE"),                            enable = false, hh = 0, mm = 0, mmint = 1, prob = 100 },
        { id = "Failure_Ctrl_FCS_Ch4",                    label = _("FCS Channel 4 FAILURE"),                            enable = false, hh = 0, mm = 0, mmint = 1, prob = 100 },
        { id = "Failure_Comp_ADC",                        label = _("ADC FAILURE"),                                      enable = false, hh = 0, mm = 0, mmint = 1, prob = 100 },
        { id = "Failure_Comp_MC1",                        label = _("MC 1 FAILURE"),                                     enable = false, hh = 0, mm = 0, mmint = 1, prob = 100 },
        { id = "Failure_Comp_MC2",                        label = _("MC 2 FAILURE"),                                     enable = false, hh = 0, mm = 0, mmint = 1, prob = 100 },
        { id = "Failure_Sens_LeftPitotHeater",            label = _("Left PITOT Heater FAILURE"),                        enable = false, hh = 0, mm = 0, mmint = 1, prob = 100 },
        { id = "Failure_Sens_RightPitotHeater",           label = _("Right PITOT Heater FAILURE"),                       enable = false, hh = 0, mm = 0, mmint = 1, prob = 100 },
    },

    -- Verified Damage Cells matching fa-18c.edm collision shells (zero "Corrupt damage model" warnings)
    Damage = verbose_to_dmg_properties({
        ["NOSE_CENTER"]        = { args = { 146 }, critical_damage = 3 },
        ["NOSE_BOTTOM"]        = { args = { 148 }, critical_damage = 3 },
        ["NOSE_LEFT_SIDE"]     = { args = { 150 }, critical_damage = 3 },
        ["NOSE_RIGHT_SIDE"]    = { args = { 149 }, critical_damage = 3 },

        ["COCKPIT"]            = { args = { 65 },  critical_damage = 8 },
        ["CABIN_BOTTOM"]       = { args = { 152 }, critical_damage = 3 },
        ["CABIN_LEFT_SIDE"]    = { args = { 298 }, critical_damage = 3 },
        ["CABIN_RIGHT_SIDE"]   = { args = { 299 }, critical_damage = 3 },
        ["FRONT_GEAR_BOX"]     = { args = { 265 }, critical_damage = 2 },
        ["WHEEL_F"]            = { args = { 135 }, critical_damage = 3 },

        ["FUSELAGE_LEFT_SIDE"] = { args = { 154 }, critical_damage = 3 },
        ["FUSELAGE_RIGHT_SIDE"]= { args = { 153 }, critical_damage = 3 },
        ["FUSELAGE_BOTTOM"]    = { args = { 152 }, critical_damage = 4 },
        ["LEFT_GEAR_BOX"]      = { args = { 267 }, critical_damage = 3 },
        ["WHEEL_L"]            = { args = { 137 }, critical_damage = 3 },
        ["RIGHT_GEAR_BOX"]     = { args = { 266 }, critical_damage = 3 },
        ["WHEEL_R"]            = { args = { 136 }, critical_damage = 3 },

        ["TAIL_LEFT_SIDE"]     = { args = { 158 }, critical_damage = 3 },
        ["TAIL_RIGHT_SIDE"]    = { args = { 157 }, critical_damage = 3 },
        ["TAIL_BOTTOM"]        = { args = { 156 }, critical_damage = 3 },
        ["HOOK"]               = { critical_damage = 2 },
        ["AIR_BRAKE"]          = { args = { 183 }, critical_damage = 2 },

        ["ENGINE_L"]           = { args = { 166 }, critical_damage = 2 },
        ["ENGINE_R"]           = { args = { 160 }, critical_damage = 2 },

        ["WING_L_IN"]          = { args = { 225 }, critical_damage = 5, deps_cells = { "WING_L_CENTER", "WING_L_OUT", "WING_L_PART_IN", "WING_L_PART_OUT", "ELERON_L", "FLAP_L_IN" } },
        ["WING_L_CENTER"]      = { args = { 224 }, critical_damage = 4, deps_cells = { "WING_L_OUT", "WING_L_PART_IN", "WING_L_PART_OUT", "ELERON_L", "FLAP_L_IN" } },
        ["WING_L_OUT"]         = { args = { 223 }, critical_damage = 3, deps_cells = { "WING_L_PART_OUT", "ELERON_L" } },
        ["WING_L_PART_IN"]     = { args = { 230 }, critical_damage = 2 },
        ["WING_L_PART_OUT"]    = { args = { 232 }, critical_damage = 2 },
        ["FLAP_L_IN"]          = { args = { 227 }, critical_damage = 2 },
        ["ELERON_L"]           = { args = { 226 }, critical_damage = 2 },

        ["WING_R_IN"]          = { args = { 215 }, critical_damage = 5, deps_cells = { "WING_R_CENTER", "WING_R_OUT", "WING_R_PART_IN", "WING_R_PART_OUT", "ELERON_R", "FLAP_R_IN" } },
        ["WING_R_CENTER"]      = { args = { 214 }, critical_damage = 4, deps_cells = { "WING_R_OUT", "WING_R_PART_IN", "WING_R_PART_OUT", "ELERON_R", "FLAP_R_IN" } },
        ["WING_R_OUT"]         = { args = { 213 }, critical_damage = 3, deps_cells = { "WING_R_PART_OUT", "ELERON_R" } },
        ["WING_R_PART_IN"]     = { args = { 220 }, critical_damage = 2 },
        ["WING_R_PART_OUT"]    = { args = { 222 }, critical_damage = 2 },
        ["FLAP_R_IN"]          = { args = { 217 }, critical_damage = 2 },
        ["ELERON_R"]           = { args = { 216 }, critical_damage = 2 },

        ["FIN_L_BOTTOM"]       = { args = { 245 }, critical_damage = 4, deps_cells = { "RUDDER_L" } },
        ["FIN_L_CENTER"]       = { args = { 245 }, critical_damage = 4, deps_cells = { "RUDDER_L" } },
        ["FIN_L_TOP"]          = { args = { 244 }, critical_damage = 4 },
        ["RUDDER_L"]           = { args = { 248 }, critical_damage = 1 },

        ["FIN_R_BOTTOM"]       = { args = { 242 }, critical_damage = 4, deps_cells = { "RUDDER_R" } },
        ["FIN_R_CENTER"]       = { args = { 242 }, critical_damage = 4, deps_cells = { "RUDDER_R" } },
        ["FIN_R_TOP"]          = { args = { 241 }, critical_damage = 4 },
        ["RUDDER_R"]           = { args = { 247 }, critical_damage = 1 },

        ["STABILIZER_L_IN"]    = { args = { 235 }, critical_damage = 2 },
        ["STABILIZER_R_IN"]    = { args = { 233 }, critical_damage = 2 },

        ["LAUNCH_BAR"]         = { critical_damage = 2 },
    }),

    DamageParts = {
        [1] = "FA-18C_oblomok_wing_R",
        [2] = "FA-18C_oblomok_wing_L",
    },

    -- Mission Editor Additional Properties & Link-16 Datalink
    AddPropAircraft = {
        {
            id = "OuterBoard",
            control = "comboList",
            label = _("Outerboard rockets mode"),
            values = {
                { id = 0, dispName = _("Single") },
                { id = 1, dispName = _("Ripple") },
            },
            defValue   = 0,
            wCtrl      = 150,
            playerOnly = true,
        },
        {
            id = "InnerBoard",
            control = "comboList",
            label = _("Innerboard rockets mode"),
            values = {
                { id = 0, dispName = _("Single") },
                { id = 1, dispName = _("Ripple") },
            },
            defValue   = 0,
            wCtrl      = 150,
            playerOnly = true,
        },
        {
            id = "HelmetMountedDevice",
            control = "comboList",
            label = _("Helmet Mounted Device"),
            values = {
                { id = 0, dispName = _("Not installed"), value = 0.5 },
                { id = 1, dispName = _("JHMCS"),         value = 0.0 },
                { id = 2, dispName = _("NVG"),           value = 1.0 },
            },
            defValue   = 1,
            wCtrl      = 150,
            playerOnly = true,
            arg        = 509,
        },
        { id = "datalink_Label",      control = "label",   label = _("DATALINK"),              xLbl = 150, playerOnly = false },
        { id = "VoiceCallsignLabel",  control = "editbox", label = _("Voice Callsign Label"),  getDefault = getCallsignLabel,  onChange = onChange_VoiceCallsignLabel,  playerOnly = false },
        { id = "VoiceCallsignNumber", control = "editbox", label = _("Voice Callsign Number"), getDefault = getCallsignNumber, onChange = onChange_VoiceCallsignNumber, playerOnly = false },
        { id = "STN_L16",             control = "editbox", label = _("STN"),                   getDefault = getSTN,            onChange = onChange_STN, onFocus = onFocus_STN, playerOnly = false },
    },

    connectDatalinks = {
        "Link16",
    },
    datalinks = {
        Link16 = "Datalinks/Link16.lua",
    },

    -- AI Standard Flight Model (SFM) Aerodynamics & F404-GE-400/402 Table
    SFM_Data = {
        aerodynamics = {
            Cy0      = 0,
            Mzalfa   = 4.355,
            Mzalfadt = 0.8,
            kjx      = 2.75,
            kjz      = 0.00125,
            Czbe     = -0.016,
            cx_gear  = 0.0268,
            cx_flap  = 0.23,
            cy_flap  = 0.79,
            cx_brk   = 0.08,
            table_data = {
                [1]  = { 0,    0.0151,            0.07,              0.134,             0.0567,            0.5,   30,              2.4  },
                [2]  = { 0.2,  0.0154,            0.07,              0.134,             0.056,             1.5,   30,              2.4  },
                [3]  = { 0.4,  0.0156,            0.07,              0.134,             0.0549,            2.5,   30,              2.4  },
                [4]  = { 0.6,  0.0164,            0.073,             0.134,             0.0474,            3.5,   30,              2.4  },
                [5]  = { 0.7,  0.0172,            0.076,             0.134,             0.052,             3.5,   28.666666666667, 2.36 },
                [6]  = { 0.8,  0.0201,            0.079,             0.144,             0.0607,            3.5,   27.333333333333, 2.32 },
                [7]  = { 0.9,  0.0284,            0.083,             0.159,             0.0666,            3.5,   26,              2.28 },
                [8]  = { 1,    0.0538,            0.085,             0.219,             0.0812,            3.5,   24.666666666667, 2.24 },
                [9]  = { 1.05, 0.053618181818182, 0.085454545454545, 0.24854545454545,  0.080972727272727, 3.5,   24,              2.22 },
                [10] = { 1.1,  0.053436363636364, 0.085909090909091, 0.27809090909091,  0.080745454545455, 3.15,  18,              2.2  },
                [11] = { 1.11, 0.0534,            0.086,             0.284,             0.0807,            3.08,  17.9,            2.19 },
                [12] = { 1.2,  0.0493,            0.083,             0.35,              0.0784,            2.45,  17,              2.1  },
                [13] = { 1.3,  0.04536,           0.077,             0.4,               0.078,             1.75,  16,              2    },
                [14] = { 1.4,  0.0432,            0.062,             0.468,             0.0751,            1.625, 14.5,            1.9  },
                [15] = { 1.5,  0.0429,            0.054,             0.545,             0.0708,            1.5,   13,              1.8  },
                [16] = { 1.6,  0.0426,            0.046,             0.622,             0.0665,            1.2,   12.5,            1.6  },
                [17] = { 1.7,  0.04145,           0.0425,            0.743,             0.0618,            0.9,   12,              1.4  },
                [18] = { 1.8,  0.0403,            0.039,             0.864,             0.0571,            0.86,  11.4,            1.28 },
                [19] = { 2.2,  0.0377,            0.034,             1,                 0.048,             0.7,   9,               0.8  },
                [20] = { 2.35, 0.0377,            0.033,             1,                 0.0448,            0.7,   9,               0.8  },
                [21] = { 3.9,  0.0377,            0.033,             1,                 0.0448,            0.7,   9,               0.8  },
            },
        },
        engine = {
            type             = "TurboFan",
            Nmg              = 64.1,
            Nominal_RPM      = 16810.0,
            Nominal_Fan_RPM  = 13270.0,
            Startup_Duration = 33.0,
            MinRUD           = 0.1,
            MaxRUD           = 1,
            MaksRUD          = 0.85,
            ForsRUD          = 0.91,
            hMaxEng          = 19,
            dcx_eng          = 0.0144,
            cemax            = 1.24,
            cefor            = 2.56,
            dpdh_m           = 3500,
            dpdh_f           = 6500,
            table_data = {
                [1]  = { 0,    68000, 140000 },
                [2]  = { 0.2,  68000, 140000 },
                [3]  = { 0.4,  73000, 140000 },
                [4]  = { 0.6,  80000, 137000 },
                [5]  = { 0.7,  92000, 140000 },
                [6]  = { 0.8,  90000, 145000 },
                [7]  = { 0.9,  86000, 143000 },
                [8]  = { 1,    60000, 143000 },
                [9]  = { 1.11, 27000, 145000 },
                [10] = { 1.2,  13000, 149000 },
                [11] = { 1.3,  7000,  145000 },
                [12] = { 1.4,  5000,  147000 },
                [13] = { 1.6,  3000,  149000 },
                [14] = { 1.8,  2000,  145000 },
                [15] = { 2.2,  1500,  113000 },
                [16] = { 2.35, 1000,  94000  },
                [17] = { 3.9,  0,     30000  },
            },
        },
    },

    lights_data = {
        typename = "collection",
        lights = {
            [WOLALIGHT_STROBES] = {
                typename = "collection",
                lights   = { { typename = "argnatostrobelight", argument = 193, period = 1.2 } },
            },
            [WOLALIGHT_LANDING_LIGHTS] = {
                typename = "collection",
                lights   = { { typename = "argumentlight", argument = 210 } },
            },
            [WOLALIGHT_TAXI_LIGHTS] = {
                typename = "collection",
                lights   = { { typename = "argumentlight", argument = 210 } },
            },
            [WOLALIGHT_NAVLIGHTS] = {
                typename = "collection",
                lights   = {
                    { typename = "argumentlight", argument = 190 },
                    { typename = "argumentlight", argument = 191 },
                    { typename = "argumentlight", argument = 192 },
                },
            },
            [WOLALIGHT_FORMATION_LIGHTS] = {
                typename = "collection",
                lights   = { { typename = "argumentlight", argument = 88 } },
            },
            [WOLALIGHT_REFUEL_LIGHTS] = {
                typename = "collection",
                lights   = { { typename = "argumentlight", argument = 212 } },
            },
            [WOLALIGHT_CABIN_NIGHT] = {
                typename = "collection",
                lights   = { { typename = "argumentlight", argument = 69 } },
            },
        },
    },

    ColdStartDefaultControls = {
        [15] = -1.0,
        [16] = -1.0,
        [9]  =  1.0,
        [10] =  1.0,
        [17] =  0.5,
        [18] = -0.5,
        [11] = -0.2,
        [12] = -0.2,
    },
}

add_aircraft(EF_18M)
