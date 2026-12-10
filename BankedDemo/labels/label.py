#!/usr/bin/env python3
"""Draw the Banked Demo cartridge label: its own eight pictures, one per bank.

    make label

The pictures aren't drawn here: each is read out of its bank in BankedDemo-128K.crt
(pattern, colour and name tables at $C000, $C800 and $C820, as Gallery.inc lays them
out) and painted in the TMS9918A's colours, so the label shows the cart's own bytes.

The size and the strip are the AC6502-VCS Cart Shell's label template: 76.2 x 38.1 mm,
corners R3, 1.5 mm of bleed, words 2 mm inside the cut. The symbols in art/ are copied
from AC6502-VCS, CAD/Parts/Cart Shell/Symbols, and the circle is the boards' own logo.

Outputs, beside this file: BankedDemo-label.svg with its bleed, BankedDemo-label.png as
cut, and BankedDemo-label.pdf on US Letter with cut marks. Print that at 100% and check
its 50 mm bar. Needs fontTools, brotli, Pillow and rsvg-convert.
"""
import base64
import io
import os
import re
import subprocess

from fontTools.pens.boundsPen import BoundsPen
from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.pens.transformPen import TransformPen
from fontTools.ttLib import TTFont
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
ART = os.path.join(HERE, "art")
CART = os.path.join(os.path.dirname(HERE), "BankedDemo-128K.crt")
W, H, R, BLEED, SAFE, STRIP, GAP = 76.2, 38.1, 3, 1.5, 2, 11.2, 0.6
FLOOR = H - STRIP
INK, CREAM = "#16202c", "#fff4d2"

# It needs a picture, from either video card. A joystick or a keyboard steps it if
# one is fitted, and so does a terminal on the serial port.
SYMBOLS = ["TMS or VDP", "JOY or KEY outline", "SER outline"]

# The TMS9918A's sixteen colours, 0 transparent (black here).
PALETTE = [(0, 0, 0), (0, 0, 0), (33, 200, 66), (94, 220, 120), (84, 85, 237), (125, 118, 252),
           (212, 82, 77), (66, 235, 245), (252, 85, 84), (255, 121, 120), (212, 193, 84),
           (230, 206, 128), (33, 176, 59), (201, 91, 186), (204, 204, 204), (255, 255, 255)]
NAMES = ["Checkers", "Rings", "Stripes", "Starfield", "Maze", "Waves", "Spiral", "Lattice"]


def n(v):
    return f"{v:.3f}".rstrip("0").rstrip(".")


class Font:
    def __init__(self, name):
        f = TTFont(os.path.join(ART, name))
        self.gs, self.cmap = f.getGlyphSet(), f.getBestCmap()

    def run(self, text, pen, k=1, x=0, y=0):
        for ch in text:
            g = self.gs[self.cmap[ord(ch)]]
            g.draw(TransformPen(pen, (k, 0, 0, -k, x, y)))
            x += g.width * k

    def text(self, s, x, y, cap, anchor="start", fill=INK):
        """s as a path, its capitals cap mm tall on the baseline y, and its width in mm."""
        b = BoundsPen(self.gs)
        self.gs[self.cmap[ord("E")]].draw(b)
        k = cap / b.bounds[3]
        b = BoundsPen(self.gs)
        self.run(s, b, k)
        x0, _, x1, _ = b.bounds
        left = x - {"start": 0, "middle": (x1 - x0) / 2, "end": x1 - x0}[anchor]
        pen = SVGPathPen(self.gs, n)
        self.run(s, pen, k, left - x0, y)
        return f'<path d="{pen.getCommands()}" fill="{fill}"/>', x1 - x0


BOLD, SMALL = Font("Anton-Regular.ttf"), Font("BebasNeue-Regular.woff2")


def picture(name):
    return re.search(r"(?s)<svg[^>]*>(.*)</svg>", open(os.path.join(ART, name + ".svg")).read())[1]


def bank(k):
    """Bank k's picture, 256 x 192, as the VDP draws it in Graphics I."""
    b = open(CART, "rb").read()[k * 8192:(k + 1) * 8192]
    pattern, colour, name = b[0:0x800], b[0x800:0x820], b[0x820:0x820 + 768]
    im = Image.new("RGB", (256, 192))
    px = im.load()
    for cell in range(768):
        p = name[cell]
        ink, paper = PALETTE[colour[p >> 3] >> 4], PALETTE[colour[p >> 3] & 15]
        for r in range(8):
            row = pattern[p * 8 + r]
            for bit in range(8):
                px[cell % 32 * 8 + bit, cell // 32 * 8 + r] = ink if row & (0x80 >> bit) else paper
    return im


def image(im, x, y, w, h):
    """im at 4 x its pixels, so the cells stay sharp when the label is printed."""
    buf = io.BytesIO()
    im.resize((im.width * 4, im.height * 4), Image.NEAREST).save(buf, "PNG", optimize=True)
    data = base64.b64encode(buf.getvalue()).decode()
    return (f'<image x="{n(x)}" y="{n(y)}" width="{n(w)}" height="{n(h)}" preserveAspectRatio="none" '
            f'xlink:href="data:image/png;base64,{data}"/>')


def strip():
    """The white strip along the bottom, with the symbols centred in it."""
    size = []
    for t in SYMBOLS:
        head = open(os.path.join(ART, t + ".svg")).read()
        size.append([float(v) for v in re.search(r'width="([\d.]+)mm" height="([\d.]+)mm"', head).groups()])
    wide = sum(s[0] for s in size) + GAP * (len(size) - 1)
    if wide > W - 2 * SAFE:
        raise SystemExit(f"the symbols are {wide:.1f} mm wide, and the strip holds {W - 2 * SAFE:.1f}")
    o, x = [f'<rect x="{-BLEED}" y="{n(FLOOR)}" width="{W + 2 * BLEED}" height="{n(STRIP + BLEED)}" fill="#fff"/>'], (W - wide) / 2
    for t, (tw, th) in zip(SYMBOLS, size):
        o.append(f'<g transform="translate({n(x)} {n(FLOOR + (STRIP - th) / 2)})">{picture(t)}</g>')
        x += tw + GAP
    return "".join(o)


def gallery():
    """The eight banks, four by two at the right, each under its bank number."""
    pw, gx, tag, gy = 10.2, 1.0, 2.3, 1.0
    ph = pw * 3 / 4
    x0 = W - SAFE - 4 * pw - 3 * gx
    y0 = (FLOOR - 2 * (tag + ph) - gy) / 2
    o = []
    for k in range(8):
        x, y = x0 + k % 4 * (pw + gx), y0 + k // 4 * (tag + ph + gy)
        o.append(SMALL.text(f"BANK {k}", x, y + tag - 0.7, 1.35, fill=CREAM)[0])
        o.append(image(bank(k), x, y + tag, pw, ph))
    return "".join(o), x0


def art():
    pictures, left = gallery()
    mid = SAFE + (left - 1.6 - SAFE) / 2
    d = 5.2
    # The boards' white circle, as on Wizards Lab's label: a corner of the art, never the strip.
    circle = (f'<g transform="translate({n(SAFE + 0.4 + d / 2)} {n(FLOOR - SAFE - 0.4 - d / 2)}) scale({n(d / 10)})">'
              f'<circle r="5.4" fill="{INK}"/>{picture("acwd-logo")}</g>')
    under = SAFE + 0.4 + d + 1.3
    return (f'<rect x="{-BLEED}" y="{-BLEED}" width="{W + 2 * BLEED}" height="{n(FLOOR + BLEED)}" fill="{INK}"/>'
            + BOLD.text("BANKED", mid, 9.6, 6.2, "middle", CREAM)[0]
            + BOLD.text("DEMO", mid, 17.0, 6.2, "middle", CREAM)[0]
            + circle
            + SMALL.text("EIGHT PICTURES", under, FLOOR - SAFE - 3.3, 1.9, fill=CREAM)[0]
            + SMALL.text("ONE PER BANK", under, FLOOR - SAFE - 0.6, 1.9, fill=CREAM)[0]
            + pictures + strip())


def svg(body, x, y, w, h, title):
    return (f'<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" width="{n(w)}mm" height="{n(h)}mm" viewBox="{n(x)} {n(y)} {n(w)} {n(h)}">'
            f"<!-- Made by a script. Edit that, not this file. --><title>{title}</title>{body}</svg>\n")


def rsvg(text, path, *args):
    subprocess.run(["rsvg-convert", *args, "-o", path], input=text.encode(), check=True, env={**os.environ, "SOURCE_DATE_EPOCH": "0"})


def write(stem, title, body):
    """The label as an SVG with its bleed, a PNG as cut, and a sheet to print."""
    clip = lambda i, b, r: f'<clipPath id="{i}"><rect x="{-b}" y="{-b}" width="{W + 2 * b}" height="{H + 2 * b}" rx="{r}"/></clipPath>'
    bled = f'{clip("bleed", BLEED, 0)}<g clip-path="url(#bleed)">{body}</g>'
    open(stem + ".svg", "w").write(svg(bled, -BLEED, -BLEED, W + 2 * BLEED, H + 2 * BLEED, title))
    cut = f'<rect x="0.1" y="0.1" width="{W - 0.2}" height="{H - 0.2}" rx="{R}" fill="none" stroke="#9aa3ad" stroke-width="0.2"/>'
    rsvg(svg(f'{clip("cut", 0, R)}<g clip-path="url(#cut)">{body}</g>{cut}', 0, 0, W, H, title), stem + ".png", "-d", "600", "-p", "600")
    marks = "".join(f"M{a} {-BLEED - 1}v-4M{a} {n(H + BLEED + 1)}v4" for a in (0, W)) + "".join(f"M{-BLEED - 1} {a}h-4M{n(W + BLEED + 1)} {a}h4" for a in (0, H))
    line = lambda t, y, c: SMALL.text(t, 107.95, y, c, "middle", "#000")[0]
    page = ('<rect width="215.9" height="279.4" fill="#fff"/>' + line(title.upper(), 20, 5) + line("PRINT AT 100%. THE BAR IS 50 MM. CUT AT THE MARKS, CORNERS R3.", 27, 2.6)
            + '<path d="M82.95 31v3M132.95 31v3M82.95 32.5h50" stroke="#000" stroke-width="0.3"/>'
            + f'<g transform="translate({n((215.9 - W) / 2)} 50)">{bled}<path d="{marks}" stroke="#000" stroke-width="0.15"/></g>')
    rsvg(svg(page, 0, 0, 215.9, 279.4, title), stem + ".pdf", "-f", "pdf")


if __name__ == "__main__":
    write(os.path.join(HERE, "BankedDemo-label"), "Banked Demo cartridge label", art())
