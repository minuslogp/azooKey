"""Regenerate the bundled LaTeX candidates with Python 3.

Pass the three source files listed in LaTeXSymbols-NOTICE.txt in order:
python3 scripts/generate-latex-symbols.py latex_symbols.jl unicode-math-table.tex unicode.xml
"""

import ast
import re
import sys
import unicodedata
from collections import defaultdict
from pathlib import Path
from xml.etree import ElementTree


def write_latex(julia, unicode_math, mathml, output):
    symbols = defaultdict(dict)

    def add(command, symbol):
        if (
            re.fullmatch(r"[A-Za-z][A-Za-z0-9]*", command)
            and any(not char.isascii() for char in symbol)
            and all(unicodedata.category(char) not in {"Cc", "Cs"} for char in symbol)
        ):
            symbols[command][symbol] = None

    julia_text = julia.read_text(encoding="utf-8")
    prefixes = dict(re.findall(r'^const (\w+) = "\\\\(\w+)"$', julia_text, re.M))
    pattern = r'^\s*(?:"\\\\(\w+)"|(\w+)\*"(\w+)")\s*=>\s*("(?:[^"\\]|\\.)*")'
    for command, prefix, suffix, value in re.findall(pattern, julia_text, re.M):
        if command or prefix in prefixes:
            # Julia permits fewer than eight digits in a \U escape.
            value = re.sub(r"\\U([0-9a-fA-F]{1,8})", lambda m: "\\U" + m[1].zfill(8), value)
            value = re.sub(r"\\u([0-9a-fA-F]{1,4})", lambda m: "\\u" + m[1].zfill(4), value)
            add(command or prefixes[prefix] + suffix, ast.literal_eval(value))

    for codepoint, command in re.findall(
        r'\\UnicodeMathSymbol\{"([0-9A-F]+)\}\{\\(\w+)\s*\}', unicode_math.read_text(encoding="utf-8")
    ):
        add(command, chr(int(codepoint, 16)))

    for char in ElementTree.parse(mathml).iter("character"):
        identifier = char.get("id", "")
        if not re.fullmatch(r"U[0-9A-F]+(?:-[0-9A-F]+)*", identifier):
            continue
        surface = "".join(chr(int(codepoint, 16)) for codepoint in identifier[1:].split("-"))
        for tag in ("latex", "mathlatex", "varlatex", "AMS", "IEEE"):
            command = char.findtext(tag, "").strip()
            if command.startswith("\\"):
                add(command[1:], surface)

    assert "∞" in symbols["infty"] and "∝" in symbols["propto"]
    output.write_text(
        "".join(f"{command}\t{symbol}\n" for command, values in symbols.items() for symbol in values),
        encoding="utf-8",
    )
    print(f"LaTeX: {len(symbols)} commands, {sum(map(len, symbols.values()))} candidate mappings")


if __name__ == "__main__":
    julia, unicode_math, mathml = map(Path, sys.argv[1:])
    resources = Path(__file__).resolve().parents[1] / "AzooKeyCore/Sources/KeyboardExtensionUtils/Resources"
    write_latex(julia, unicode_math, mathml, resources / "LaTeXSymbols.tsv")
