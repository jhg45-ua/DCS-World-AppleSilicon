import pathlib
import re
import struct
import unittest


REPO_ROOT = pathlib.Path(__file__).resolve().parent.parent
MOD_ROOT = REPO_ROOT / "mods" / "ef18m"


def strip_lua_comments_and_strings(source: str) -> str:
    """Strip Lua comments and string literals to inspect structural tokens safely."""
    out = []
    i = 0
    n = len(source)
    while i < n:
        # Block comment --[[ ... ]] or --[=[ ... ]=]
        if source.startswith("--[", i):
            m = re.match(r"--\[(=*)\[", source[i:])
            if m:
                eq = m.group(1)
                end_pat = f"]{eq}]"
                end_idx = source.find(end_pat, i + len(m.group(0)))
                if end_idx == -1:
                    raise AssertionError("Unclosed Lua block comment")
                i = end_idx + len(end_pat)
                out.append(" ")
                continue
        # Line comment --
        if source.startswith("--", i):
            nl = source.find("\n", i + 2)
            if nl == -1:
                break
            i = nl
            continue
        # Long bracket string [[ ... ]] or [=[ ... ]=]
        if source[i] == "[":
            m = re.match(r"\[(=*)\[", source[i:])
            if m:
                eq = m.group(1)
                end_pat = f"]{eq}]"
                end_idx = source.find(end_pat, i + len(m.group(0)))
                if end_idx == -1:
                    raise AssertionError("Unclosed Lua long string")
                i = end_idx + len(end_pat)
                out.append('""')
                continue
        # Quoted string '...' or "..."
        if source[i] in ("'", '"'):
            quote = source[i]
            i += 1
            while i < n:
                if source[i] == "\\":
                    i += 2
                    continue
                if source[i] == quote:
                    i += 1
                    break
                if source[i] == "\n":
                    raise AssertionError("Unescaped newline inside Lua string literal")
                i += 1
            else:
                raise AssertionError("Unclosed Lua string literal")
            out.append('""')
            continue
        out.append(source[i])
        i += 1
    return "".join(out)


def assert_balanced_lua_delimiters(testcase: unittest.TestCase, path: pathlib.Path) -> None:
    text = path.read_text(encoding="utf-8")
    cleaned = strip_lua_comments_and_strings(text)

    pairs = {"(": ")", "{": "}", "[": "]"}
    closing = {v: k for k, v in pairs.items()}
    stack = []
    for idx, ch in enumerate(cleaned):
        if ch in pairs:
            stack.append((ch, idx))
        elif ch in closing:
            testcase.assertTrue(
                stack and stack[-1][0] == closing[ch],
                f"Unbalanced delimiter '{ch}' in {path}",
            )
            stack.pop()
    testcase.assertFalse(stack, f"Unclosed delimiters {stack} in {path}")

    # Verify Lua block keywords (function/if/for/while/do/repeat -> end/until)
    tokens = re.findall(r"\b(?:function|if|do|repeat|end|until)\b", cleaned)
    # Note: 'for ... do' and 'while ... do' each open via their 'do' token,
    # whereas standalone 'do ... end', 'function ... end', and 'if ... end' open once.
    block_stack = []
    for tok in tokens:
        if tok in ("function", "if", "do"):
            block_stack.append("end")
        elif tok == "repeat":
            block_stack.append("until")
        elif tok in ("end", "until"):
            testcase.assertTrue(
                block_stack and block_stack[-1] == tok,
                f"Unbalanced Lua block keyword '{tok}' in {path}",
            )
            block_stack.pop()
    testcase.assertFalse(block_stack, f"Unclosed Lua blocks {block_stack} in {path}")


class TestEf18mStandaloneMod(unittest.TestCase):
    def test_required_directory_and_file_layout(self) -> None:
        expected_files = [
            MOD_ROOT / "entry.lua",
            MOD_ROOT / "Views.lua",
            MOD_ROOT / "FM" / "config.lua",
            MOD_ROOT / "Entry" / "EF-18M.lua",
            MOD_ROOT / "Entry" / "Datalinks" / "Link16.lua",
            MOD_ROOT / "Input" / "EF-18M" / "name.lua",
            MOD_ROOT / "Input" / "EF-18M" / "joystick" / "default.lua",
            MOD_ROOT / "Input" / "EF-18M" / "keyboard" / "default.lua",
            MOD_ROOT / "Options" / "optionsDb.lua",
            MOD_ROOT / "Options" / "optionsData.lua",
            MOD_ROOT / "Options" / "options.dlg",
            MOD_ROOT / "Skins" / "1" / "icon.png",
            MOD_ROOT / "Skins" / "1" / "icon_active.png",
            MOD_ROOT / "Skins" / "1" / "icon_select.png",
        ]
        for file_path in expected_files:
            self.assertTrue(file_path.is_file(), f"Missing required mod file: {file_path}")

    def test_all_lua_and_dlg_files_have_balanced_syntax(self) -> None:
        lua_like_files = list(MOD_ROOT.rglob("*.lua")) + list(MOD_ROOT.rglob("*.dlg"))
        self.assertGreaterEqual(len(lua_like_files), 11)
        for path in sorted(lua_like_files):
            with self.subTest(file=str(path.relative_to(MOD_ROOT))):
                assert_balanced_lua_delimiters(self, path)

    def test_entry_lua_manifest_and_hygiene_rules(self) -> None:
        entry_text = (MOD_ROOT / "entry.lua").read_text(encoding="utf-8")
        cleaned = strip_lua_comments_and_strings(entry_text)

        self.assertIn("declare_plugin", cleaned)
        self.assertIn("make_view_settings", cleaned)
        self.assertIn("make_flyable", cleaned)
        self.assertIn("plugin_done()", cleaned)

        # Must NEVER call obsolete mount_vfs_sound_path() in DCS 2.9
        self.assertNotIn("mount_vfs_sound_path", cleaned)
        # Must NOT duplicate F/A-18C AI skeletal animation VFS mounts
        self.assertNotIn("mount_vfs_animations_path", cleaned)

        # Verify standalone ID, isolated InputProfiles, and stock F/A-18C EFM/cockpit delegation
        self.assertIn('local self_ID = "EF-18M"', entry_text)
        self.assertIn('["EF-18M"] = current_mod_path .. "/Input/EF-18M/"', entry_text)
        self.assertIn('EF18M_FM[1]          = "F/A-18C"', entry_text)
        self.assertIn('EF18M_FM[2]          = "FA18C"', entry_text)
        self.assertIn('ED_FA18C_MODS .. "/Cockpit/Scripts/"', entry_text)

    def test_aircraft_database_identity_and_spain_operator(self) -> None:
        ac_text = (MOD_ROOT / "Entry" / "EF-18M.lua").read_text(encoding="utf-8")

        self.assertIn('Name                 = "EF-18M"', ac_text)
        self.assertIn('DisplayName          = _("EF-18M Hornet (C.15M)")', ac_text)
        self.assertIn('Countries            = { "Spain" }', ac_text)
        self.assertIn('input_profile_entry  = "EF-18M"', ac_text)
        self.assertIn('livery_entry         = "FA-18C_hornet"', ac_text)
        self.assertIn('username    = "FA-18C_hornet"', ac_text)
        self.assertIn('file = "CoreMods/aircraft/FA-18C/Effects/FA-18C_overwingVapor.lua"', ac_text)
        self.assertIn("add_aircraft(EF_18M)", ac_text)

    def test_input_profiles_pass_explicit_folder_new_argument(self) -> None:
        for dev in ("joystick", "keyboard"):
            path = MOD_ROOT / "Input" / "EF-18M" / dev / "default.lua"
            text = path.read_text(encoding="utf-8")
            self.assertIn(
                f'"Mods/aircraft/FA-18C/Input/FA-18C/{dev}/default.lua"',
                text,
            )
            self.assertIn(
                f'"Mods/aircraft/FA-18C/Input/FA-18C/{dev}/"',
                text,
            )

    def test_link16_descriptor_points_to_coremods_dlg(self) -> None:
        link16_text = (MOD_ROOT / "Entry" / "Datalinks" / "Link16.lua").read_text(encoding="utf-8")
        self.assertIn('dlgPath = "CoreMods/aircraft/FA-18C/Datalinks/Link16.dlg"', link16_text)

    def test_uma_texture_hygiene_no_png_or_24bpp_dds_in_model_textures(self) -> None:
        for folder in (MOD_ROOT / "Textures", MOD_ROOT / "Liveries"):
            for asset in folder.rglob("*"):
                if not asset.is_file() or asset.name == ".gitkeep":
                    continue
                self.assertNotEqual(
                    asset.suffix.lower(),
                    ".png",
                    f"Uncompressed .png forbidden in 3D texture directories: {asset}",
                )
                if asset.suffix.lower() == ".dds":
                    header = asset.read_bytes()[:128]
                    self.assertGreaterEqual(len(header), 128)
                    self.assertEqual(header[:4], b"DDS ")
                    pf_flags, fourcc, rgb_bit_count = struct.unpack_from("<III", header, 80)
                    # Reject uncompressed 24-bit RGB (8:8:8) DDS that triggers synchronous CPU reprocessing
                    is_uncompressed_rgb = bool(pf_flags & 0x40) and fourcc == 0
                    self.assertFalse(
                        is_uncompressed_rgb and rgb_bit_count == 24,
                        f"24-bit (8:8:8) DDS texture forbidden on Apple M4 UMA: {asset}",
                    )


if __name__ == "__main__":
    unittest.main()
