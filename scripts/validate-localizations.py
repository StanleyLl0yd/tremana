#!/usr/bin/env python3
"""Validate localized string-table key parity before building any release."""

from pathlib import Path
import plistlib
import re
import sys

ROOT = Path(__file__).resolve().parent.parent
SOURCE = ROOT / "Sources" / "TreMana" / "Resources"
LANGUAGES = plistlib.loads((ROOT / "Config/Info.plist").read_bytes())["CFBundleLocalizations"]
FORMAT = re.compile(r"%(?:lld|@|d|f)")
KEY = re.compile(r'^\s*"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;\s*$')


def parse(path: Path) -> dict[str, str]:
    result: dict[str, str] = {}
    for number, raw in enumerate(path.read_text(encoding="utf-8-sig").splitlines(), start=1):
        line = raw.strip()
        if not line or line.startswith(("//", "/*", "*", "*/")):
            continue
        match = KEY.fullmatch(line)
        if not match:
            raise ValueError(f"{path}:{number}: invalid Localizable.strings entry")
        key, translated = match.groups()
        if key in result:
            raise ValueError(f"{path}:{number}: duplicate key {key!r}")
        if not translated:
            raise ValueError(f"{path}:{number}: empty value {key!r}")
        result[key] = translated
    if not result:
        raise ValueError(f"{path}: empty translation table")
    return result


def main() -> int:
    try:
        registry = (ROOT / "Sources/TreManaCore/LanguagePreference.swift").read_text()
        codes = re.findall(r'\(code: "([^"]+)", name: "', registry)
        folders = {p.stem for p in SOURCE.glob("*.lproj")}
        if codes != LANGUAGES or set(codes) != folders or len(set(codes)) != len(codes):
            raise ValueError(f"Locale mismatch: {codes}, {LANGUAGES}, {folders}")
        info_keys = set(parse(SOURCE / "en.lproj/InfoPlist.strings"))
        dictionaries = {
            language: parse(SOURCE / f"{language}.lproj" / "Localizable.strings")
            for language in LANGUAGES
        }
        base = set(dictionaries["en"])
        for language, values in dictionaries.items():
            keys = set(values)
            if keys != base:
                missing = sorted(base - keys)
                extra = sorted(keys - base)
                raise ValueError(f"{language}: missing={missing} extra={extra}")
            info = SOURCE / f"{language}.lproj" / "InfoPlist.strings"
            if set(parse(info)) != info_keys:
                raise ValueError(f"{language}: InfoPlist.strings keys differ")
            for key, value in values.items():
                if "%" in FORMAT.sub("", value) or FORMAT.findall(key) != FORMAT.findall(value):
                    raise ValueError(f"{language}: format mismatch for {key}")
            print(f"{language}: {sum(p.stat().st_size for p in info.parent.glob('*.strings'))} bytes")
        print(f"Localization parity: {len(base)} keys × {len(LANGUAGES)} languages")
        return 0
    except (OSError, UnicodeError, ValueError) as exc:
        print(f"Localization validation failed: {exc}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    sys.exit(main())
