"""Aperçus sombre et clair pour mHUB : boutons de fenêtre et coins arrondis. Usage : apercus_mhub.py <sombre.png> <clair.png> <mHUB/previews>"""
import sys
from PIL import Image, ImageDraw
for src, dst, gris in ((sys.argv[1], "mHAZE", "#4a4a4e"), (sys.argv[2], "mHAZE-light", "#cdbf9f")):
    im = Image.open(src).convert("RGBA"); k = 4
    b = Image.new("RGBA", (im.width * k, 120 * k)); d = ImageDraw.Draw(b)
    for i, c in enumerate(("#ff5f57", "#febc2e", gris)):
        x = (26 + 23 * i) * 2; d.ellipse([(x - 12) * k, 40 * k, (x + 12) * k, 64 * k], fill=c)
    im.alpha_composite(b.resize((im.width, 120), Image.LANCZOS))
    m = Image.new("L", (im.width * 2, im.height * 2)); ImageDraw.Draw(m).rounded_rectangle([0, 0, im.width * 2 - 1, im.height * 2 - 1], 48, fill=255)
    im.putalpha(m.resize(im.size, Image.LANCZOS)); im.save(f"{sys.argv[3]}/{dst}.png", optimize=True)
