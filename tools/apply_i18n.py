#!/usr/bin/env python3
"""Wrap UI string literals in `tr!(…)` based on locales/zh-CN.json.

Usage: python tools/apply_i18n.py FILE...

* `format!("English {}", x)` whose template is in the dictionary becomes
  `tr!("English {}", x)` (inline `{name}` captures get an explicit `name = name`
  argument so the generated macro can format them hygienically).
* Plain `"English"` literals that are keys in the dictionary become
  `tr!("English")`.

Strings inside log calls, other macros, const/static items and comments are
left alone. Review the diff afterwards: this is a mechanical helper, not a
compiler.
"""
from __future__ import annotations

import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LOCALES = ROOT / "locales" / "zh-CN.json"

PLACEHOLDER = re.compile(r"\{[^{}]*\}")
NAMED = re.compile(r"\{([A-Za-z_][A-Za-z0-9_]*)(?::[^{}]*)?\}")


def load_dict() -> dict[str, str]:
    with (LOCALES).open(encoding="utf-8") as f:
        return json.load(f)


def decode_rust_string(src: str) -> str | None:
    """Decode a plain Rust string literal (with quotes). None for raw strings."""
    if not (src.startswith('"') and src.endswith('"')):
        return None
    s = src[1:-1]
    out = []
    i = 0
    while i < len(s):
        c = s[i]
        if c == "\\":
            if i + 1 >= len(s):
                return None
            n = s[i + 1]
            if n == "\n":
                i += 2
                while i < len(s) and s[i] in " \t":
                    i += 1
                continue
            if n == "n":
                out.append("\n")
            elif n == "t":
                out.append("\t")
            elif n == "r":
                out.append("\r")
            elif n == "0":
                out.append("\0")
            elif n == "\\":
                out.append("\\")
            elif n == '"':
                out.append('"')
            elif n == "'":
                out.append("'")
            elif n == "x":
                out.append(chr(int(s[i + 2 : i + 4], 16)))
                i += 4
                continue
            elif n == "u":
                m = re.match(r"\{([0-9a-fA-F_]+)\}", s[i + 2 :])
                if not m:
                    return None
                out.append(chr(int(m.group(1).replace("_", ""), 16)))
                i += 2 + m.end()
                continue
            else:
                return None
            i += 2
        else:
            out.append(c)
            i += 1
    return "".join(out)


def scan(text: str):
    """Return (string_tokens, masked_text).

    string_tokens: list of (start, end, value, src) for normal string literals in code.
    masked_text: same length as text with comments and literal contents blanked
    (newlines kept) so regex/paren scanning only sees code.
    """
    n = len(text)
    masked = list(text)
    tokens = []

    def blank(a, b):
        for k in range(a, b):
            if masked[k] != "\n":
                masked[k] = " "

    i = 0
    while i < n:
        c = text[i]
        # line comment
        if c == "/" and i + 1 < n and text[i + 1] == "/":
            j = text.find("\n", i)
            j = n if j < 0 else j
            blank(i, j)
            i = j
            continue
        # block comment (nested)
        if c == "/" and i + 1 < n and text[i + 1] == "*":
            depth = 1
            j = i + 2
            while j < n and depth:
                if text.startswith("/*", j):
                    depth += 1
                    j += 2
                elif text.startswith("*/", j):
                    depth -= 1
                    j += 2
                else:
                    j += 1
            blank(i, j)
            i = j
            continue
        # raw string
        if c == "r" and i + 1 < n and (text[i + 1] in ('"', "#")):
            m = re.match(r'r(#*)"', text[i:])
            if m:
                hashes = m.group(1)
                end_marker = '"' + hashes
                j = text.find(end_marker, i + m.end())
                if j >= 0:
                    j += len(end_marker)
                    blank(i, j)
                    i = j
                    continue
        # normal string
        if c == '"':
            j = i + 1
            ok = False
            while j < n:
                if text[j] == "\\":
                    j += 2
                    continue
                if text[j] == '"':
                    ok = True
                    j += 1
                    break
                j += 1
            if not ok:
                raise SystemExit("unterminated string literal at offset %d" % i)
            src = text[i:j]
            tokens.append((i, j, decode_rust_string(src), src))
            blank(i + 1, j - 1)
            i = j
            continue
        # char literal / lifetime
        if c == "'":
            m = re.match(r"'(\\.[^']*|[^'\\])'", text[i:])
            if m:
                blank(i, i + m.end())
                i += m.end()
                continue
            i += 1
            continue
        i += 1
    return tokens, "".join(masked)


def match_paren(masked: str, open_at: int) -> int:
    depth = 0
    for k in range(open_at, len(masked)):
        ch = masked[k]
        if ch == "(":
            depth += 1
        elif ch == ")":
            depth -= 1
            if depth == 0:
                return k
    raise SystemExit("unbalanced parentheses at offset %d" % open_at)


def protected_spans(masked: str) -> list[tuple[int, int]]:
    """Spans of logging macro / function calls whose strings stay English."""
    spans = []
    for m in re.finditer(r"\b(?:log_info|log_warn|log_debug|log_error|log)\s*!(?=\s*\()", masked):
        open_at = masked.index("(", m.end())
        spans.append((open_at, match_paren(masked, open_at) + 1))
    for m in re.finditer(r"\blogging::log\s*\(", masked):
        open_at = masked.index("(", m.start())
        spans.append((open_at, match_paren(masked, open_at) + 1))
    return spans


def in_spans(pos: int, spans) -> bool:
    return any(a <= pos < b for a, b in spans)


def transform_file(path: Path, d: dict[str, str]) -> tuple[int, int]:
    text = path.read_text(encoding="utf-8")
    tokens, masked = scan(text)
    tok_by_start = {t[0]: t for t in tokens}
    edits: list[tuple[int, int, str]] = []  # (start, end, replacement) applied later
    handled: set[int] = set()  # start offsets of literals already used as templates
    prot = protected_spans(masked)

    # ---- pass A: format!("...", args) -> tr!("...", args) ----
    for m in re.finditer(r"\bformat\s*!(?=\s*\()", masked):
        if in_spans(m.start(), prot):
            continue
        open_at = masked.index("(", m.end())
        close_at = match_paren(masked, open_at)
        # first token inside must be a string literal
        k = open_at + 1
        while k < close_at and text[k] in " \t\r\n":
            k += 1
        tok = tok_by_start.get(k)
        if not tok or tok[1] > close_at:
            continue
        value, src = tok[2], tok[3]
        if value is None or value not in d or not PLACEHOLDER.search(value):
            continue
        args = text[tok[1] : close_at]
        # add explicit bindings for inline named captures
        for name in NAMED.findall(value):
            if not re.search(r"(?:^|,)\s*" + re.escape(name) + r"\s*=", args):
                stripped = args.rstrip()
                if stripped.strip() == "":
                    args = f", {name} = {name}" + args[len(stripped) :]
                elif stripped.endswith(","):
                    args = stripped + f" {name} = {name} " + args[len(stripped) :]
                else:
                    args = stripped + f", {name} = {name}" + args[len(stripped) :]
        edits.append((m.start(), m.start() + len("format"), "tr"))
        edits.append((close_at, tok[1] + len(args), text[tok[1] : tok[1] + len(args)]))
        # Replace the whole call's args region with adjusted args (edit at tok[1])
        edits[-1] = (tok[1], close_at, args)
        handled.add(tok[0])

    # ---- pass B: plain literals -> tr!("...") ----
    single_lower = {k for k in d if re.fullmatch(r"[a-z]+", k)}
    for start, end, value, src in tokens:
        if start in handled:
            continue
        if value is None or value not in d or PLACEHOLDER.search(value):
            continue
        if value in single_lower:
            continue  # ambiguous single words: wrap those by hand
        if in_spans(start, prot):
            continue
        before = masked[:start]
        # already inside tr!( … )?
        if re.search(r"\btr\s*!\s*\(\s*$", before):
            continue
        # first argument of another macro (println!, write!, concat!, assert!, …)
        if re.search(r"\b[A-Za-z_][A-Za-z0-9_]*\s*!\s*\(\s*$", before):
            continue
        # const / static initialisers (tr! is not const)
        line_start = before.rfind("\n") + 1
        line = text[line_start:start]
        if re.search(r"\b(?:const|static)\b[^;=]*=\s*$", line):
            continue
        # inside an attribute #[...]
        if re.search(r"#\[\s*[^\]]*$", line):
            continue
        edits.append((start, end, f"tr!({src})"))

    if not edits:
        return 0, 0
    edits.sort(key=lambda e: e[0])
    # drop overlapping edits (shouldn't happen; guard)
    out = []
    last = -1
    for a, b, rep in edits:
        if a < last:
            continue
        out.append((a, b, rep))
        last = b
    res = text
    for a, b, rep in reversed(out):
        res = res[:a] + rep + res[b:]
    path.write_text(res, encoding="utf-8", newline="\n")
    n_fmt = sum(1 for a, b, rep in out if rep == "tr")
    n_plain = sum(1 for a, b, rep in out if rep.startswith("tr!(") and b - a > 0 and not rep == "tr")
    return n_fmt, n_plain


def main() -> None:
    d = load_dict()
    for arg in sys.argv[1:]:
        p = Path(arg)
        fmt, plain = transform_file(p, d)
        print(f"{p}: {fmt} format!+{plain} literal(s) wrapped")


if __name__ == "__main__":
    main()
