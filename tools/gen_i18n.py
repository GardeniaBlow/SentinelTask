#!/usr/bin/env python3
"""Generate crates/sentinel-core/src/i18n_tr.rs from locales/zh-CN.json.

The English source text is the key. Run this after editing the JSON:

    python tools/gen_i18n.py

It also validates that formatted strings keep the same `{…}` placeholders in
the same order as the English original, so a translation can never break a
`format!` call at compile time.
"""
from __future__ import annotations

import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LOCALES = ROOT / "locales"
OUT = ROOT / "crates" / "sentinel-core" / "src" / "i18n_tr.rs"

PLACEHOLDER = re.compile(r"\{[^{}]*\}")


def rust_str(s: str) -> str:
    out = (s.replace("\\", "\\\\").replace('"', '\\"').replace("\n", "\\n").replace("\r", "\\r").replace("\t", "\\t"))
    return '"' + out + '"'


def placeholders(s: str) -> list[str]:
    return PLACEHOLDER.findall(s)


def load(path: Path) -> dict[str, str]:
    with path.open(encoding="utf-8") as f:
        data = json.load(f)
    if not isinstance(data, dict):
        sys.exit(f"{path}: expected a JSON object of English -> Chinese strings")
    for k, v in data.items():
        if not isinstance(k, str) or not isinstance(v, str):
            sys.exit(f"{path}: all keys and values must be strings ({k!r})")
        if k == "" or v == "":
            sys.exit(f"{path}: empty key or value ({k!r})")
    return data


def validate(entries: dict[str, str], where: str) -> None:
    problems = []
    for en, zh in entries.items():
        pe, pz = placeholders(en), placeholders(zh)
        if pe != pz:
            problems.append(f"  placeholders differ: {en!r}\n      en: {pe}\n      zh: {pz}")
    if problems:
        sys.exit(f"{where}: placeholder mismatch:\n" + "\n".join(problems))


def generate(entries: dict[str, str]) -> str:
    lines = [
        "//! GENERATED FILE — do not edit by hand.",
        "//! Edit `locales/zh-CN.json` and run `python tools/gen_i18n.py`.",
        "",
        "/// Translate a UI string. With extra arguments it formats like `format!`.",
        "///",
        "/// The English literal is the lookup key. Unknown strings fall back to English.",
        "#[macro_export]",
        "macro_rules! tr {",
    ]
    plain = [(en, zh) for en, zh in entries.items() if not placeholders(en)]
    formatted = [(en, zh) for en, zh in entries.items() if placeholders(en)]
    for en, zh in plain:
        lines.append(
            f"    ({rust_str(en)}) => {{ if $crate::i18n::is_zh() {{ {rust_str(zh)} }} else {{ {rust_str(en)} }} }};"
        )
    for en, zh in formatted:
        lines.append(
            f"    ({rust_str(en)}, $($arg:tt)*) => {{ if $crate::i18n::is_zh() {{ format!({rust_str(zh)}, $($arg)*) }} else {{ format!({rust_str(en)}, $($arg)*) }} }};"
        )
    lines += [
        "    ($en:literal) => { $en };",
        "    ($en:literal, $($arg:tt)*) => { format!($en, $($arg)*) };",
        "}",
        "",
    ]
    return "\n".join(lines)


def main() -> None:
    path = LOCALES / "zh-CN.json"
    if len(sys.argv) > 1:
        path = Path(sys.argv[1])
    entries = load(path)
    validate(entries, str(path))
    OUT.write_text(generate(entries), encoding="utf-8", newline="\n")
    print(f"wrote {OUT.relative_to(ROOT)} ({len(entries)} strings)")


if __name__ == "__main__":
    main()
