#!/usr/bin/env python3
"""Build the localized app resources, or check that every interface string has a translation.

Resources/Localization/<language>.json maps the English source text to its translation, with {1}, {2}
standing for interpolated values. A key may carry a "context|" prefix to separate two meanings of one
word. <language>.widgets.json does the same for literals in the bundled Luau widgets, and
<language>.info.json for the Info.plist permission texts.
"""

import argparse
import itertools
import json
import plistlib
import re
import shutil
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
TABLES = ROOT / "Resources/Localization"
SOURCES = ROOT / "Sources/OmniWM"
WIDGETS = SOURCES / "ShellDefault"
SWIFTUI_CALLS = {
    "Text", "Button", "Toggle", "Section", "Picker", "Label", "LabeledContent", "TextField", "Link", "Menu", "Stepper",
    "ColorPicker", "DisclosureGroup", "ProgressView", "ContentUnavailableView", "help", "accessibilityLabel",
    "accessibilityHint", "accessibilityValue", "alert", "confirmationDialog", "navigationTitle",
    "SettingsDisclosure",
}
UISTRING_CALLS = {("String", "ui"), ("SettingsCaption", None), ("setting", None), ("BorderColorOverrideRow", "title")}
PLACEHOLDER = re.compile(r"\{(\d)\}")
ESCAPES = {"n": "\n", "t": "\t", "r": "\r", "0": "\0"}


class Literal:
    def __init__(self, key, start, end, callee, label):
        self.key, self.start, self.end, self.callee, self.label = key, start, end, callee, label


class SwiftLiterals:
    def __init__(self, source):
        self.source = source
        self.found = []
        self.scan(0)

    def scan(self, index):
        source, stack, word = self.source, [], ""
        while index < len(source):
            char = source[index]
            if source.startswith("//", index):
                index = source.find("\n", index) % (len(source) + 1)
            elif source.startswith("/*", index):
                index = source.index("*/", index) + 2
            elif pattern := re.compile(r"(?<=[(\s])/[^/ \n](?:[^/\\\n]|\\.)*/").match(source, index):
                index = pattern.end()
            elif raw := re.compile(r'(#+)("""|")').match(source, index):
                index = source.index(raw[2] + raw[1], raw.end()) + len(raw[0])
                word = ""
            elif char == '"':
                index, word = self.string(index, stack[-1] if stack else ["", None]), ""
            elif char.isalpha() or char == "_":
                match = re.compile(r"\w+").match(source, index)
                word, index = match[0], match.end()
                if stack and re.compile(r"\s*:(?!:)").match(source, index) and source[:match.start()].rstrip()[-1:] in "(,":
                    stack[-1][1] = word
            elif char in "([{":
                stack.append([word if char == "(" else char, None])
                index, word = index + 1, ""
            elif char in ")]}":
                index += 1
                if not stack:
                    return index
                stack.pop()
                word = ""
            else:
                if char == "," and stack:
                    stack[-1][1] = None
                if not char.isspace():
                    word = ""
                index += 1
        return index

    def string(self, start, call):
        source = self.source
        quote = '"""' if source.startswith('"""', start) else '"'
        index, key, count = start + len(quote), "", 0
        while not source.startswith(quote, index):
            if source.startswith("\\(", index):
                count += 1
                key += "{%d}" % count
                index = self.scan(index + 2)
            elif source.startswith("\\u{", index):
                end = source.index("}", index)
                key += chr(int(source[index + 3:end], 16))
                index = end + 1
            elif source[index] == "\\":
                key += ESCAPES.get(source[index + 1], source[index + 1])
                index += 2
            else:
                key += source[index]
                index += 1
        index += len(quote)
        self.found.append(Literal(key, start, index, *call))
        return index


def interface_keys():
    swiftui, uistring = {}, {}
    for path in sorted(SOURCES.rglob("*.swift")):
        if path.name.startswith("ScriptARC"):
            continue
        source = path.read_text()
        for literal in SwiftLiterals(source).found:
            place = f"{path.relative_to(ROOT)}:{source.count(chr(10), 0, literal.start) + 1}"
            if literal.callee == "setting" and not re.match(r",\s*section:", source[literal.end:]):
                continue
            if (literal.callee, literal.label) in UISTRING_CALLS:
                context = re.match(r',\s*context:\s*"([^"]*)"', source[literal.end:])
                key = f"{context[1]}|{literal.key}" if context else literal.key
                uistring.setdefault(key, place)
            elif literal.callee in SWIFTUI_CALLS and literal.label in (None, "title", "prompt", "message"):
                if re.search(r"(==|!=)\s*$", source[:literal.start]):
                    continue
                if re.search(r"[A-Za-z]{2}", PLACEHOLDER.sub("", literal.key)):
                    swiftui.setdefault(literal.key, place)
    return swiftui, uistring


def quoted(text):
    return '"' + text.replace("\\", "\\\\").replace('"', '\\"').replace("\n", "\\n").replace("\t", "\\t") + '"'


def format_variants(key, value):
    count = len(PLACEHOLDER.findall(key))
    kinds = ("@", "lld", "lf", "d", "u", "llu") if count < 3 else ("@", "lld")
    for chosen in itertools.product(kinds, repeat=count):
        specifiers = dict(zip((str(n + 1) for n in range(count)), chosen))
        yield (
            PLACEHOLDER.sub(lambda match: "%" + specifiers[match[1]], key.replace("%", "%%")),
            PLACEHOLDER.sub(lambda match: f"%{match[1]}${specifiers[match[1]]}", value.replace("%", "%%")),
        )


def load(name):
    path = TABLES / name
    return json.loads(path.read_text()) if path.exists() else {}


def languages():
    return sorted(path.stem for path in TABLES.glob("*.json") if "." not in path.stem)


def translate_widget(source, table):
    literals = "|".join(re.escape(text) for text in sorted(table, key=len, reverse=True))
    return re.sub(rf'(?<!== )(?<!~= )"({literals})"(?! [=~]=)', lambda match: f'"{table[match[1]]}"', source)


def write_strings(path, entries):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text("".join(f"{quoted(key)} = {quoted(value)};\n" for key, value in sorted(entries.items())))


def build(resources):
    swiftui, _ = interface_keys()
    info = plistlib.loads((ROOT / "Info.plist").read_bytes())
    write_strings(
        resources / "en.lproj/InfoPlist.strings",
        {key: value for key, value in info.items() if key.endswith("UsageDescription")},
    )
    for language in languages():
        folder = resources / f"{language}.lproj"
        table = load(f"{language}.json")
        strings = dict(table)
        for key in swiftui:
            if key in table and PLACEHOLDER.search(key):
                strings.update(format_variants(key, table[key]))
        write_strings(folder / "Localizable.strings", strings)
        write_strings(folder / "InfoPlist.strings", load(f"{language}.info.json"))
        widgets = load(f"{language}.widgets.json")
        if widgets:
            shutil.rmtree(folder / "ShellDefault", ignore_errors=True)
            shutil.copytree(WIDGETS, folder / "ShellDefault")
            for path in (folder / "ShellDefault").rglob("*.luau"):
                path.write_text(translate_widget(path.read_text(), widgets))


def problems():
    swiftui, uistring = interface_keys()
    used = {**swiftui, **uistring}
    info = plistlib.loads((ROOT / "Info.plist").read_bytes())
    widget_source = "".join(path.read_text() for path in sorted(WIDGETS.rglob("*.luau")))
    for language in languages():
        table = load(f"{language}.json")
        for key in sorted(used.keys() - table.keys()):
            yield False, f"{language}: no translation for {key!r} at {used[key]}"
        for key in sorted(table.keys() - used.keys()):
            yield False, f"{language}: unused translation {key!r}"
        for key, value in table.items():
            if set(PLACEHOLDER.findall(key)) != set(PLACEHOLDER.findall(value)):
                yield True, f"{language}: placeholders differ in {key!r}"
        for key, value in load(f"{language}.widgets.json").items():
            if f'"{key}"' not in widget_source:
                yield False, f"{language}: unused widget translation {key!r}"
            specifiers = re.compile(r"%0?\d*[sdf%]")
            if re.search(r'["\\\n`{}]', value) or specifiers.findall(key) != specifiers.findall(value):
                yield True, f"{language}: unsafe widget translation {key!r}"
        permissions = {key for key in info if key.endswith("UsageDescription")}
        for key in sorted(permissions ^ load(f"{language}.info.json").keys()):
            yield True, f"{language}: permission text {key} is missing or unused"


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    commands = parser.add_subparsers(dest="command", required=True)
    commands.add_parser("check", help="report missing, unused or malformed translations")
    commands.add_parser("build", help="write the .lproj folders").add_argument("resources", type=Path)
    arguments = parser.parse_args()
    found = list(problems())
    for _, message in found:
        print(f"localize: {message}", file=sys.stderr)
    if any(breaking or arguments.command == "check" for breaking, _ in found):
        sys.exit(1)
    if arguments.command == "build":
        build(arguments.resources)


if __name__ == "__main__":
    main()
