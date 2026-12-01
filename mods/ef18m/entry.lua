-- =============================================================================
-- EF-18M Hornet (C.15M) — Standalone Aircraft Module (Phase 0 Baseline)
-- Target Simulator: DCS World 2.9.30.28738 (MT) on Apple Silicon / CrossOver
-- Architecture: Single-plugin standalone unit ("EF-18M") with zero-copy
-- delegation to official F/A-18C EFM, 3D cockpit, and input definitions.
-- =============================================================================

local self_ID = "EF-18M"
local ED_FA18C_COREMODS = "CoreMods/aircraft/FA-18C"
local ED_FA18C_MODS     = "Mods/aircraft/FA-18C"

declare_plugin(self_ID, {
    installed     = true,
    dirName       = current_mod_path,
    displayName   = _("EF-18M Hornet (C.15M)"),
    shortName     = "EF-18M",
    fileMenuName  = _("EF-18M"),
    version       = "0.1.0",
    state         = "installed",
    developerName = _("DCS Apple Silicon / EdAE Project"),
    info          = _("EF-18M Hornet (C.15M MLU) del Ejercito del Aire y del Espacio. Modulo independiente (Fase 0) con avionica y modelo de vuelo EFM oficial F/A-18C."),

    rules = {
        ["F/A-18C AI"]         = { required = true },
        ["F/A-18C"]            = { required = true },
        ["AircraftWeaponPack"] = { required = true },
    },

    Skins = {
        {
            name = "EF-18M",
            dir  = "Skins/1",
        },
    },

    Missions = {
        {
            name  = _("EF-18M"),
            dir   = "Missions",
            CLSID = "{EF-18M missions}",
        },
    },

    LogBook = {
        {
            name = _("EF-18M"),
            type = "EF-18M",
        },
    },

    Options = {
        {
            name   = _("EF-18M"),
            nameId = "EF-18M",
            dir    = "Options",
            CLSID  = "{EF-18M options}",
        },
    },

    InputProfiles = {
        ["EF-18M"] = current_mod_path .. "/Input/EF-18M/",
    },
})

-------------------------------------------------------------------------------
-- Virtual File System (VFS) Mounts
-- Note:
-- 1. Never call obsolete mount_vfs_sound_path() in DCS 2.9.
-- 2. Do not re-mount CoreMods/aircraft/FA-18C/animations/* (already mounted
--    by required plugin "F/A-18C AI", preventing duplicate VFS warnings).
-------------------------------------------------------------------------------
mount_vfs_liveries_path(current_mod_path .. "/Liveries")
mount_vfs_model_path   (current_mod_path .. "/Shapes")
mount_vfs_texture_path (current_mod_path .. "/Textures")
mount_vfs_texture_path (current_mod_path .. "/Skins/1/ME")

-------------------------------------------------------------------------------
-- Datalink AddProp helpers & Standalone Unit Registration ("EF-18M")
-------------------------------------------------------------------------------
dofile(ED_FA18C_COREMODS .. "/Datalinks/AddProp.lua")
dofile(current_mod_path .. "/Entry/EF-18M.lua")

-------------------------------------------------------------------------------
-- Cockpit Camera & SnapViews
-------------------------------------------------------------------------------
dofile(current_mod_path .. "/Views.lua")
make_view_settings("EF-18M", ViewSettings, SnapViews)

-------------------------------------------------------------------------------
-- External Flight Model (EFM) Binding -> Official FA18C.dll
-------------------------------------------------------------------------------
local cfg_path = current_mod_path .. "/FM/config.lua"
dofile(cfg_path)

local EF18M_FM = {}
for k, v in pairs(FA18C) do
    EF18M_FM[k] = v
end
EF18M_FM[1]          = "F/A-18C"
EF18M_FM[2]          = "FA18C"
EF18M_FM.config_path = cfg_path
EF18M_FM.user_options = "EF-18M"

-------------------------------------------------------------------------------
-- Flyable Aircraft Binding
-- Phase 0 delegates Cockpit/Scripts and comm.lua directly to stock F/A-18C
-- to guarantee zero file duplication and zero Version Drift across ED updates.
-------------------------------------------------------------------------------
make_flyable(
    "EF-18M",
    ED_FA18C_MODS .. "/Cockpit/Scripts/",
    EF18M_FM,
    ED_FA18C_MODS .. "/comm.lua"
)

plugin_done()
