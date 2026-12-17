#!/usr/bin/env python3
"""把思源黑体/宋体可变字体裁剪为界面所需的轻量子集字体。"""

from pathlib import Path

from fontTools.subset import Options, Subsetter
from fontTools.ttLib import TTFont
from fontTools.varLib.instancer import instantiateVariableFont

ROOT = Path(__file__).resolve().parent.parent
SRC = Path("/home/lujianwei/tools/fonts")
OUT = ROOT / "assets" / "fonts"

EXTRA = (
    "　、。·ˉˇ¨〃々—～‖…‘’“”〔〕〈〉《》「」『』〖〗【】±×÷∶∧∨∑∏∪∩∈∷√⊥∥∠⌒⊙∫∮"
    "≡≌≈∽∝≠≮≯≤≥∞∵∴♂♀°′″℃＄¤￠￡‰§№☆★○●◎◇◆□■△▲※→←↑↓〓！＂＃￥％＆＇（）＊＋，－"
    "．／：；＜＝＞？＠［＼］＾＿｀｛｜｝～￣▶✓0123456789"
)


def collect_characters() -> list[int]:
    chars = set(chr(c) for c in range(0x20, 0x7F))
    chars.update(EXTRA)
    for path in list((ROOT / "lib").rglob("*.dart")) + [ROOT / "docs" / "DESIGN.md"]:
        chars.update(path.read_text(encoding="utf-8"))
    return sorted(ord(ch) for ch in chars if ord(ch) >= 0x20)


def build(src: Path, weights: list[int], prefix: str, unicodes: list[int]) -> None:
    for weight in weights:
        font = TTFont(str(src))
        instance = instantiateVariableFont(font, {"wght": weight})
        options = Options()
        options.layout_features = ["kern", "liga", "locl", "ccmp", "mark", "mkmk"]
        options.name_IDs = ["*"]
        options.name_languages = ["*"]
        options.notdef_outline = True
        subsetter = Subsetter(options=options)
        subsetter.populate(unicodes=unicodes)
        subsetter.subset(instance)
        out = OUT / f"{prefix}-{weight}.ttf"
        instance.save(str(out))
        print(f"{out.name}: {out.stat().st_size / 1024:.0f} KB")


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    unicodes = collect_characters()
    print(f"字符数：{len(unicodes)}")
    build(SRC / "NotoSansSC-VF.ttf", [400, 500, 600, 700], "NotoSansSC", unicodes)
    build(SRC / "NotoSerifSC-VF.ttf", [600, 700], "NotoSerifSC", unicodes)


if __name__ == "__main__":
    main()
