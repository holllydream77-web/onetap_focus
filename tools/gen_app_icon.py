"""Generate OneTap Focus app icon + adaptive foreground + splash symbol.

Usage:  python tools/gen_app_icon.py [output_dir]   (default: assets/icon)

Outputs (no text anywhere):
  app_icon.png            1024x1024  full icon (dark background + symbol)
  app_icon_foreground.png 1024x1024  adaptive-icon foreground, transparent bg,
                                     symbol inside the 66% safe zone
  splash_icon.png         1152x1152  splash / Android 12 splash symbol,
                                     transparent bg, symbol inside inner circle

Colours come from the app theme (lib/config/theme.dart): dark background
#0E1116; mint #81D5CC is the rendered primary of seed #4FD1C5 in dark mode.
The symbol is a timer ring with a gap (270 degrees of arc, starting at
12 o'clock) with rounded ends, plus a solid focus dot in the centre.
Drawn at 4x and downsampled for smooth anti-aliased edges.
"""
import math
import os
import sys

from PIL import Image, ImageDraw

BG = (0x0E, 0x11, 0x16, 255)
MINT = (0x81, 0xD5, 0xCC, 255)

SS = 4  # supersampling factor

# Fractions of the canvas size.
RING_RADIUS = 0.30   # radius of the ring centre line
RING_STROKE = 0.045  # ring thickness
ARC_START = -90.0    # 12 o'clock
ARC_SWEEP = 270.0    # clockwise; leaves a gap in the top-left quadrant
DOT_RADIUS = 0.105   # solid "focus" dot in the centre


def _ring(size: int, r: float, w: float, start: float, sweep: float) -> Image.Image:
    """Annular sector (arc with rounded caps) on a transparent layer."""
    layer = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    c = size / 2.0
    outer, inner = r + w / 2, r - w / 2
    d.pieslice((c - outer, c - outer, c + outer, c + outer), start, start + sweep, fill=MINT)
    # Punch the hole.
    d.ellipse((c - inner, c - inner, c + inner, c + inner), fill=(0, 0, 0, 0))
    # Rounded caps.
    for a in (start, start + sweep):
        x = c + r * math.cos(math.radians(a))
        y = c + r * math.sin(math.radians(a))
        d.ellipse((x - w / 2, y - w / 2, x + w / 2, y + w / 2), fill=MINT)
    return layer


def make(size: int, background, symbol_scale: float) -> Image.Image:
    big = size * SS
    img = Image.new("RGBA", (big, big), background if background else (0, 0, 0, 0))
    img = Image.alpha_composite(
        img, _ring(big, RING_RADIUS * big * symbol_scale, RING_STROKE * big * symbol_scale,
                   ARC_START, ARC_SWEEP))
    dot = Image.new("RGBA", (big, big), (0, 0, 0, 0))
    c = big / 2.0
    dd = DOT_RADIUS * big * symbol_scale
    ImageDraw.Draw(dot).ellipse((c - dd, c - dd, c + dd, c + dd), fill=MINT)
    img = Image.alpha_composite(img, dot)
    return img.resize((size, size), Image.LANCZOS)


def main() -> None:
    out = sys.argv[1] if len(sys.argv) > 1 else os.path.join("assets", "icon")
    os.makedirs(out, exist_ok=True)
    # Full icon.
    make(1024, BG, 1.0).convert("RGB").save(os.path.join(out, "app_icon.png"))
    # Adaptive foreground: safe zone is the central 66% (radius 338 px of 1024);
    # shrink the symbol so it fits comfortably.
    make(1024, None, 0.72).save(os.path.join(out, "app_icon_foreground.png"))
    # Android 12 splash: 1152 px image, icon must fit in the inner 2/3 circle.
    make(1152, None, 0.72).save(os.path.join(out, "splash_icon.png"))
    for name in ("app_icon.png", "app_icon_foreground.png", "splash_icon.png"):
        p = os.path.join(out, name)
        with Image.open(p) as im:
            print(f"{p}: {im.size} {im.mode}")


if __name__ == "__main__":
    main()
