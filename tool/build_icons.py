#!/usr/bin/env python3
"""生成应用图标与通知栏小图标：松柏绿底 + 米白「己」字。"""

from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parent.parent
FONT = ROOT / "assets" / "fonts" / "NotoSerifSC-700.ttf"
ICON_DIR = ROOT / "assets" / "icon"
RES_DIR = ROOT / "android" / "app" / "src" / "main" / "res"

GREEN = (17, 122, 92, 255)
CREAM = (247, 242, 231, 255)
WHITE = (255, 255, 255, 255)


def draw_glyph(canvas: Image.Image, char: str, font_path: Path, font_size: int, color, center=None, offset_y=0):
    draw = ImageDraw.Draw(canvas)
    font = ImageFont.truetype(str(font_path), font_size)
    bbox = draw.textbbox((0, 0), char, font=font)
    w, h = bbox[2] - bbox[0], bbox[3] - bbox[1]
    cx, cy = center if center else (canvas.width / 2, canvas.height / 2)
    x = cx - w / 2 - bbox[0]
    y = cy - h / 2 - bbox[1] + offset_y
    draw.text((x, y), char, font=font, fill=color)


def main():
    ICON_DIR.mkdir(parents=True, exist_ok=True)

    # 传统/Web 图标：满版松柏绿 + 米白「己」
    legacy = Image.new("RGBA", (1024, 1024), GREEN)
    draw_glyph(legacy, "己", FONT, 600, CREAM, offset_y=-8)
    legacy.save(ICON_DIR / "app_icon.png")

    # Android 自适应图标前景：透明底，字落在安全区内
    fg = Image.new("RGBA", (1024, 1024), (0, 0, 0, 0))
    draw_glyph(fg, "己", FONT, 620, CREAM, offset_y=-4)
    fg.save(ICON_DIR / "app_icon_foreground.png")

    # 通知栏小图标：白色剪影
    sizes = {
        "mdpi": 24,
        "hdpi": 36,
        "xhdpi": 48,
        "xxhdpi": 72,
        "xxxhdpi": 96,
    }
    for density, size in sizes.items():
        icon = Image.new("RGBA", (size, size), (0, 0, 0, 0))
        draw_glyph(icon, "己", FONT, int(size * 0.86), WHITE)
        out_dir = RES_DIR / f"drawable-{density}"
        out_dir.mkdir(parents=True, exist_ok=True)
        icon.save(out_dir / "ic_stat_xianji.png")

    print("icons generated")


if __name__ == "__main__":
    main()
