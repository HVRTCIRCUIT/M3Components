#Subset Material Symbols for a list of QML sources without instancing its axes
import argparse
import re
from pathlib import Path

from fontTools import subset
from fontTools.ttLib import TTFont


def is_private_use(codepoint):
    return (
        0xE000 <= codepoint <= 0xF8FF
        or 0xF0000 <= codepoint <= 0xFFFFD
        or 0x100000 <= codepoint <= 0x10FFFD
    )


def qml_codepoints(path):
    source = path.read_text(encoding="utf-8-sig")
    # Decode both forms of QML JavaScript Unicode escapes before scanning.
    source = re.sub(
        r"\\u(?:\{([0-9a-fA-F]{1,6})\}|([0-9a-fA-F]{4}))",
        lambda match: chr(int(match.group(1) or match.group(2), 16)),
        source,
    )
    source = source.encode("utf-16", errors="surrogatepass").decode(
        "utf-16", errors="surrogatepass"
    )
    return {ord(char) for char in source if is_private_use(ord(char))}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--include", type=lambda value: int(value, 16),
                        action="append", default=[], metavar="HEX")
    parser.add_argument("--font", type=Path, required=True)
    parser.add_argument("--output", type=Path, required=True)
    parser.add_argument("qml_files", type=Path, nargs="+")
    args = parser.parse_args()
    codepoints = set(args.include)
    for path in args.qml_files:
        codepoints.update(qml_codepoints(path))

    with TTFont(args.font, recalcTimestamp=False) as font:
        missing = codepoints - font.getBestCmap().keys()
        if missing:
            parser.error("Missing from Material Symbols: " + ", ".join(
                f"U+{point:04X}" for point in sorted(missing)
            ))
        options = subset.Options()
        options.name_IDs = ["*"]
        options.layout_features = ["*"]
        subsetter = subset.Subsetter(options=options)
        subsetter.populate(unicodes=codepoints)
        subsetter.subset(font)
        font.save(args.output)
    print("Included " + ", ".join(f"U+{point:04X}" for point in sorted(codepoints)))


if __name__ == "__main__":
    main()
