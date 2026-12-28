import importlib.util
import json
from pathlib import Path
import plistlib
import subprocess
import sys
import tempfile
import unittest


ROOT = Path(__file__).resolve().parents[2]
SCRIPT = ROOT / "Scripts/localize.py"
SPEC = importlib.util.spec_from_file_location("localize", SCRIPT)
localize = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(localize)


def literals(source):
    return [(item.key, item.callee, item.label) for item in localize.SwiftLiterals(source).found]


class LocalizeTests(unittest.TestCase):
    def test_every_interface_string_has_a_translation(self):
        result = subprocess.run([sys.executable, SCRIPT, "check"], capture_output=True, text=True)
        self.assertEqual(result.returncode, 0, result.stderr)

    def test_literals_carry_their_call_and_numbered_interpolations(self):
        self.assertEqual(
            literals('Label(on ? "On \\(a("x", b: 1)) of \\(c)" : "Off", systemImage: "gear") // "no"\n'),
            [("x", "a", None), ("On {1} of {2}", "Label", None), ("Off", "Label", None), ("gear", "Label", "systemImage")],
        )
        self.assertEqual(literals('f(of: /"[a]/) { "b\\u{2192}" }'), [("b→", "{", None)])

    def test_swiftui_formats_keep_argument_positions_and_percent_signs(self):
        variants = dict(localize.format_variants("{1}% of {2}", "{2} 的 {1}%"))
        self.assertEqual(variants["%lld%% of %@"], "%2$@ 的 %1$lld%%")

    def test_widget_comparisons_are_not_translated(self):
        source = 'local a = "Open"\nif a == "Open" or "Open" ~= a then return "Open Me" end'
        self.assertEqual(
            localize.translate_widget(source, {"Open": "打开"}),
            'local a = "打开"\nif a == "Open" or "Open" ~= a then return "Open Me" end',
        )

    @unittest.skipUnless(sys.platform == "darwin", "Checks the output with plutil")
    def test_the_built_resources_are_valid_and_complete(self):
        with tempfile.TemporaryDirectory() as folder:
            resources = Path(folder)
            localize.build(resources)
            for path in resources.rglob("*.strings"):
                subprocess.run(["plutil", "-lint", path], check=True, capture_output=True)
            strings = subprocess.run(
                ["plutil", "-convert", "json", "-o", "-", resources / "zh-Hans.lproj/Localizable.strings"],
                check=True, capture_output=True,
            )
            table = json.loads((ROOT / "Resources/Localization/zh-Hans.json").read_text())
            self.assertLessEqual(table.items(), json.loads(strings.stdout).items())
            widgets = resources / "zh-Hans.lproj/ShellDefault"
            self.assertEqual(
                sorted(path.relative_to(widgets) for path in widgets.rglob("*")),
                sorted(path.relative_to(localize.WIDGETS) for path in localize.WIDGETS.rglob("*")),
            )

    def test_the_app_declares_every_language(self):
        info = plistlib.loads((ROOT / "Info.plist").read_bytes())
        self.assertEqual(set(info["CFBundleLocalizations"]), {"en", *localize.languages()})


if __name__ == "__main__":
    unittest.main()
