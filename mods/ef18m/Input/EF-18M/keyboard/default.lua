-- Delegates keyboard bindings to stock F/A-18C while isolating user .diff.lua
-- files under Saved Games/DCS/Config/Input/EF-18M/keyboard/.
-- Second argument (folder_new) is mandatory per <DCS>/Scripts/Input/Data.lua:263
-- so relative "../../../Cockpit/Scripts/" inside ED's default.lua resolves cleanly.
return external_profile(
    "Mods/aircraft/FA-18C/Input/FA-18C/keyboard/default.lua",
    "Mods/aircraft/FA-18C/Input/FA-18C/keyboard/"
)
