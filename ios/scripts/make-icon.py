#!/usr/bin/env python3
"""Generate the iOS app icon from the Art Stories brand assets.

Produces a single 1024x1024 PNG (Xcode 14+ single-size app icon) using the
brand red and the Flood Std display face from the archived site assets.

Usage: python3 ios/scripts/make-icon.py
"""
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

HERE = Path(__file__).resolve().parent
REPO = HERE.parent.parent
FONT = REPO / "archive/meteor-app/public/fonts/FloodStd/FloodStd.ttf"
OUT = HERE.parent / "App/ArtStories/Resources/Assets.xcassets/AppIcon.appiconset/icon-1024.png"

SIZE = 1024
BRAND = (0xDF, 0x03, 0x02)
INK = (0x16, 0x22, 0x25)


def render_glyph(glyph: str, px: int) -> Image.Image:
    """Render a glyph and crop to its inked pixels.

    Flood Std is a brush face whose font metrics sit well off the visible
    strokes, so centering on the metric box leaves the mark visibly skewed.
    Cropping to the alpha bounds lets us center what the eye actually sees.
    """
    font = ImageFont.truetype(str(FONT), px)
    scratch = Image.new("RGBA", (px * 3, px * 3), (0, 0, 0, 0))
    ImageDraw.Draw(scratch).text((px, px), glyph, font=font, fill=BRAND + (255,))
    return scratch.crop(scratch.getbbox())


def main() -> None:
    # Warm off-white ground so the red mark reads as ink on paper.
    image = Image.new("RGB", (SIZE, SIZE), (0xFA, 0xF7, 0xF2))

    # Scale the inked "A" to a comfortable share of the tile, then center it.
    mark = render_glyph("A", 660)
    target_h = int(SIZE * 0.46)
    scale = target_h / mark.height
    mark = mark.resize(
        (max(1, round(mark.width * scale)), target_h), Image.LANCZOS
    )

    center_y = int(SIZE * 0.45)
    mark_x = (SIZE - mark.width) // 2
    mark_y = center_y - mark.height // 2
    image.paste(mark, (mark_x, mark_y), mark)

    # Understated rule beneath the mark, echoing the site's editorial dividers,
    # matched to the mark's own width so the two read as one lockup.
    rule_w = max(mark.width, int(SIZE * 0.26))
    rule_y = mark_y + mark.height + int(SIZE * 0.10)
    ImageDraw.Draw(image).rectangle(
        [(SIZE - rule_w) // 2, rule_y, (SIZE + rule_w) // 2, rule_y + 14],
        fill=INK,
    )

    OUT.parent.mkdir(parents=True, exist_ok=True)
    image.save(OUT, "PNG")
    print(f"Wrote {OUT.relative_to(REPO)} ({SIZE}x{SIZE})")


if __name__ == "__main__":
    main()
