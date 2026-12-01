"""Generates the FigmaHelper app icon (Assets/AppIcon.png + Assets/AppIcon.icns).

Concept "Selection → JSON": JSON braces with a node inside, framed by a design-tool selection
box with handles, on an indigo → violet squircle. Everything is drawn from geometry (no fonts,
no third-party logos), so the artwork is fully owned by this project.

Usage: python3 Assets/make-icon.py   (needs Pillow; iconutil ships with macOS)
"""
import math
import subprocess
import tempfile
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFilter

HERE = Path(__file__).resolve().parent
SS = 4                       # supersampling factor
SIZE = 1024 * SS
U = SS                       # one unit = 1 px of the 1024 master

INDIGO = (99, 102, 241)
VIOLET = (124, 58, 237)
TEAL = (94, 234, 212)
WHITE = (255, 255, 255)


def squircle_mask(size, inset, n=5.0):
    """Superellipse close to macOS's continuous-corner icon shape."""
    half = (size - 2 * inset) / 2
    center = size / 2
    points = []
    for i in range(2400):
        t = 2 * math.pi * i / 2400
        c, s = math.cos(t), math.sin(t)
        points.append((center + half * abs(c) ** (2 / n) * math.copysign(1, c),
                       center + half * abs(s) ** (2 / n) * math.copysign(1, s)))
    mask = Image.new("L", (size, size), 0)
    ImageDraw.Draw(mask).polygon(points, fill=255)
    return mask


def diagonal_gradient(size, start, end):
    small = Image.new("RGB", (64, 64))
    for x in range(64):
        for y in range(64):
            t = (x + y) / 126
            small.putpixel((x, y), tuple(round(a + (b - a) * t) for a, b in zip(start, end)))
    return small.resize((size, size), Image.BICUBIC)


def brace(draw, x0, y0, w, h, stroke, color, mirror=False):
    """A curly brace built from quarter arcs and straight stems, stroke centred on the path."""
    r = w / 2
    stem = x0 + w / 2
    y1, mid = y0 + h, y0 + h / 2

    def X(x):
        return 2 * x0 + w - x if mirror else x

    def arc(cx, cy, start, end):
        if mirror:
            start, end, cx = 180 - end, 180 - start, X(cx)
        half = r + stroke / 2
        draw.arc([cx - half, cy - half, cx + half, cy + half], start, end, fill=color, width=round(stroke))

    def line(x, ya, yb):
        draw.rectangle([X(x) - stroke / 2, ya, X(x) + stroke / 2, yb], fill=color)

    def cap(x, y):
        draw.ellipse([X(x) - stroke / 2, y - stroke / 2, X(x) + stroke / 2, y + stroke / 2], fill=color)

    arc(stem + r, y0 + r, 180, 270)
    line(stem, y0 + r, mid - r)
    arc(stem - r, mid - r, 0, 90)
    arc(stem - r, mid + r, 270, 360)
    line(stem, mid + r, y1 - r)
    arc(stem + r, y1 - r, 90, 180)
    cap(stem + r, y0)
    cap(stem + r, y1)
    cap(stem - r, mid)


def glyph_layer():
    """Braces + node + selection frame on a transparent layer."""
    layer = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    draw = ImageDraw.Draw(layer)
    cx = cy = SIZE / 2

    # Braces.
    gap, width, height, stroke = 236 * U, 84 * U, 360 * U, 42 * U
    brace(draw, cx - gap / 2 - width, cy - height / 2, width, height, stroke, WHITE)
    brace(draw, cx + gap / 2, cy - height / 2, width, height, stroke, WHITE, mirror=True)

    # Node.
    node = 36 * U
    draw.ellipse([cx - node, cy - node, cx + node, cy + node], fill=TEAL)

    # Selection frame with handles.
    box = [cx - 278 * U, cy - 246 * U, cx + 278 * U, cy + 246 * U]
    draw.rectangle(box, outline=TEAL, width=10 * U)
    handle = 24 * U
    for x, y in [(box[0], box[1]), (box[2], box[1]), (box[0], box[3]), (box[2], box[3])]:
        draw.rectangle([x - handle, y - handle, x + handle, y + handle], fill=WHITE, outline=TEAL, width=10 * U)
    return layer


def build_master():
    body = squircle_mask(SIZE, inset=100 * U)          # macOS icon grid: 824 px body in 1024
    canvas = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))

    # Drop shadow under the body, as in Apple's icon template.
    shadow = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    shadow.paste((0, 0, 0, 80), (0, 0), body)
    canvas.alpha_composite(ImageChops.offset(shadow, 0, 12 * U).filter(ImageFilter.GaussianBlur(14 * U)))

    canvas.paste(diagonal_gradient(SIZE, INDIGO, VIOLET).convert("RGBA"), (0, 0), body)

    # Soft top highlight for depth.
    highlight = Image.new("L", (SIZE, SIZE), 0)
    ImageDraw.Draw(highlight).ellipse([-SIZE * 0.2, -SIZE * 0.75, SIZE * 1.2, SIZE * 0.45], fill=38)
    highlight = ImageChops.multiply(highlight.filter(ImageFilter.GaussianBlur(60 * U)), body)
    canvas.paste((255, 255, 255), (0, 0), highlight)

    glyphs = glyph_layer()
    glyph_shadow = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    glyph_shadow.paste((30, 20, 90, 90), (0, 0), glyphs.split()[3])
    canvas.alpha_composite(ImageChops.offset(glyph_shadow, 0, 8 * U).filter(ImageFilter.GaussianBlur(10 * U)))
    canvas.alpha_composite(glyphs)

    return canvas.resize((1024, 1024), Image.LANCZOS)


def build_icns(master):
    with tempfile.TemporaryDirectory() as tmp:
        iconset = Path(tmp) / "AppIcon.iconset"
        iconset.mkdir()
        for size in [16, 32, 128, 256, 512]:
            master.resize((size, size), Image.LANCZOS).save(iconset / f"icon_{size}x{size}.png")
            master.resize((size * 2, size * 2), Image.LANCZOS).save(iconset / f"icon_{size}x{size}@2x.png")
        subprocess.run(["iconutil", "-c", "icns", str(iconset), "-o", str(HERE / "AppIcon.icns")], check=True)


if __name__ == "__main__":
    master = build_master()
    master.save(HERE / "AppIcon.png")
    build_icns(master)
    print(f"Wrote {HERE / 'AppIcon.png'} and {HERE / 'AppIcon.icns'}")
