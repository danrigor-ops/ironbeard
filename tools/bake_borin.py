"""Convert the Borin 2x2 design sheet to four nearest-sampled, foot-aligned cells.
Requires Pillow. Usage: python tools/bake_borin.py <source.png> <output.png>.
"""
import sys
from PIL import Image, ImageOps

src = Image.open(sys.argv[1]).convert("RGBA")
dst = Image.new("RGBA", (5 * 72, 72))
for index in range(4):
    w, h = src.width // 2, src.height // 2
    x, y = (index % 2) * w, (index // 2) * h
    part = src.crop((x, y, x+w, y+h))
    px = part.load()
    for yy in range(h):
        for xx in range(w):
            r, g, b, a = px[xx, yy]
            if r > 145 and b > 142 and r > 1.45*g and b > 1.53*g:
                px[xx, yy] = (0, 0, 0, 0)
    # Silhouettes are independently keyed and trimmed; their footwear is the origin.
    part = part.crop(part.getbbox())
    scale = min(65 / part.width, 63 / part.height)
    part = part.resize((round(part.width*scale), round(part.height*scale)), Image.Resampling.NEAREST)
    occupied = [xx for yy in range(max(0, part.height-5), part.height) for xx in range(part.width) if part.getpixel((xx,yy))[3]]
    foot_x = round((min(occupied) + max(occupied))/2)
    left = max(0, min(72 - part.width, 36 - foot_x))
    dst.alpha_composite(part, (index*72 + left, 65-part.height))
dst.alpha_composite(ImageOps.mirror(dst.crop((72,0,144,72))), (288,0))
dst.save(sys.argv[2])
