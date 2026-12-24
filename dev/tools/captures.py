"""Prépare les captures des PDF : ajoute les boutons de fenêtre, que `--capture` ne dessine pas. Usage : captures.py <source> <docs/img>"""
import sys
from PIL import Image, ImageDraw
src, out = sys.argv[1:3]
for l in ("fr", "en"):
    for s in ("main", "split", "settings", "about", "panel", "hello"):
        im = Image.open(f"{src}/{s}-{l}.png").convert("RGBA")
        if s in ("main", "split", "settings", "about"):
            k = 4; big = Image.new("RGBA", (im.width * k, 120 * k)); d = ImageDraw.Draw(big)
            about = s == "about"; y = 30 if about else 52
            for i, c in enumerate(("#ff5f57",) if about else ("#ff5f57", "#febc2e", "#4a4a4e")):
                x = 28 if about else (20 + 23 * i + 6) * 2
                d.ellipse([(x - 12) * k, (y - 12) * k, (x + 12) * k, (y + 12) * k], fill=c)
            im.alpha_composite(big.resize((im.width, 120), Image.LANCZOS))
        if s in ("panel", "hello", "about"):
            fond = Image.new("RGBA", (max(900, im.width + 160), im.height + 100), "#131316")
            fond.alpha_composite(im, ((fond.width - im.width) // 2, 50)); im = fond
        im.convert("RGB").save(f"{out}/{s}-{l}.png")
