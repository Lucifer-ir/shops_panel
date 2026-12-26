from pathlib import Path
from fontTools.ttLib import TTFont

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "assets"
OUTPUT = SOURCE / "generated_dana"
OUTPUT.mkdir(parents=True, exist_ok=True)

fonts = sorted(SOURCE.glob("11zon_dana-*.ttf"))
if not fonts:
    raise SystemExit("No source Dana fonts found in assets/")

converted = 0
for source in fonts:
    # These source files are WOFF2 data despite their misleading .ttf suffix.
    data = source.read_bytes()
    if data[:4] not in (b"wOF2", b"OTTO", b"\x00\x01\x00\x00"):
        raise SystemExit(f"Unsupported font signature in {source.name}: {data[:4]!r}")
    font = TTFont(source)
    font.flavor = None
    target = OUTPUT / source.name
    font.save(target)
    result = target.read_bytes()
    if result[:4] == b"wOF2":
        raise SystemExit(f"Conversion did not produce a TrueType/OpenType font: {target}")
    converted += 1

print(f"Converted {converted} Dana WOFF2 font files to real TTF/OTF files in {OUTPUT}")
