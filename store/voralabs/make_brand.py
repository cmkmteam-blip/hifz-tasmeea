# VoraLabs studio mark: a "V" built from two strokes, meeting at a single gold point.
# Drawn at 4x and downsized so the edges are smooth. Both outputs are opaque PNG.
from PIL import Image, ImageDraw, ImageFont

NAVY = (13, 38, 56)
PAPER = (244, 239, 228)
GOLD = (201, 163, 90)
FONT_BOLD = "C:/Windows/Fonts/ARIALNB.TTF"
OUT = "store/voralabs"
SS = 4


def v_mark(draw, cx, cy, size, stroke):
    # Two strokes from the top corners down to a shared vertex.
    half = size / 2
    top_y = cy - half
    bottom_y = cy + half
    tip = (cx, bottom_y)
    left = (cx - half, top_y)
    right = (cx + half, top_y)
    w = stroke
    # Left arm: from the top-left corner to the tip, with a parallel inner edge.
    draw.polygon([left, (left[0] + w * 1.15, top_y), (tip[0], tip[1] - w * 1.4), (tip[0] - w * 1.15, tip[1])], fill=PAPER)
    draw.polygon([right, (right[0] - w * 1.15, top_y), (tip[0], tip[1] - w * 1.4), (tip[0] + w * 1.15, tip[1])], fill=PAPER)
    # Gold point at the tip.
    r = w * 0.9
    draw.ellipse([tip[0] - r, tip[1] - r * 1.6, tip[0] + r, tip[1] + r * 0.4], fill=GOLD)


def icon():
    W = 512 * SS
    img = Image.new("RGB", (W, W), NAVY)
    d = ImageDraw.Draw(img)
    v_mark(d, W / 2, W / 2 - 10 * SS, 300 * SS, 58 * SS)
    img = img.resize((512, 512), Image.LANCZOS)
    img.save(f"{OUT}/voralabs-icon-512.png", optimize=True)


def header():
    W, H = 4096 * SS, 2304 * SS
    img = Image.new("RGB", (W, H), NAVY)
    d = ImageDraw.Draw(img)
    v_mark(d, W / 2, H / 2 - 170 * SS, 560 * SS, 110 * SS)
    f = ImageFont.truetype(FONT_BOLD, 200 * SS)
    text = "VoraLabs"
    spacing = 14 * SS
    widths = [d.textlength(ch, font=f) for ch in text]
    total = sum(widths) + spacing * (len(text) - 1)
    x = (W - total) / 2
    y = H / 2 + 230 * SS
    for ch, cw in zip(text, widths):
        d.text((x, y), ch, font=f, fill=PAPER)
        x += cw + spacing
    img = img.resize((4096, 2304), Image.LANCZOS)
    img.save(f"{OUT}/voralabs-header-4096x2304.png", optimize=True)


if __name__ == "__main__":
    icon()
    header()
    print("ok")
