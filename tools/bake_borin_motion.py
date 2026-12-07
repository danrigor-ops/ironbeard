"""Foot-align the approved green-screen action sheets before Godot import.
Usage: python tools/bake_borin_motion.py idle-strip.png locomotion.png combat.png out.png
Each source sheet has three pose rows and the facings South, West, North.
"""
import sys
from collections import deque
from PIL import Image, ImageOps

CELL = 72


def silhouettes(source):
    image = Image.open(source).convert("RGBA")
    width, height = image.size
    mask = bytearray(width * height)
    pixels = image.load()
    for y in range(height):
        for x in range(width):
            r, g, b, a = pixels[x, y]
            if g > 35 and g > max(r,b) + 12:
                pixels[x, y] = (0, 0, 0, 0)
            elif a:
                mask[y*width + x] = 1
    components = []
    for seed in range(len(mask)):
        if not mask[seed]:
            continue
        pending = deque((seed,))
        mask[seed] = 0
        left, top = width, height
        right = bottom = count = 0
        while pending:
            point = pending.popleft()
            x, y = point % width, point // width
            left, top = min(left,x), min(top,y)
            right, bottom = max(right,x), max(bottom,y)
            count += 1
            for next_point, legal in ((point-1,x>0),(point+1,x+1<width),
                                      (point-width,y>0),(point+width,y+1<height)):
                if legal and mask[next_point]:
                    mask[next_point] = 0
                    pending.append(next_point)
        if count > width*height/150:
            components.append((left,top,right+1,bottom+1))
    if len(components) != 9:
        raise ValueError(f"Expected 9 separated silhouettes, found {len(components)} in {source}: {components}")
    components.sort(key=lambda r: (r[1]+r[3])/2)
    for row in range(3):
        for col, box in enumerate(sorted(components[row*3:row*3+3], key=lambda r:(r[0]+r[2])/2)):
            yield row,col,image.crop(box)


def align(tile):
    scale = min(67 / tile.width, 63 / tile.height)
    tile = tile.resize((round(tile.width*scale),round(tile.height*scale)),Image.Resampling.NEAREST)
    feet = [x for y in range(max(0,tile.height-5),tile.height) for x in range(tile.width) if tile.getpixel((x,y))[3]]
    foot_x = round((min(feet) + max(feet))/2)
    left = min(CELL - tile.width,max(0,CELL//2-foot_x))
    output = Image.new("RGBA",(CELL,CELL))
    output.alpha_composite(tile,(left,65-tile.height))
    return output


def main():
    source_idle = Image.open(sys.argv[1]).convert("RGBA")
    assert source_idle.size == (360,72)
    atlas = Image.new("RGBA",(4*CELL,7*CELL))
    for col, src in enumerate([0,1,2,4]):
        atlas.alpha_composite(source_idle.crop((src*CELL,0,(src+1)*CELL,CELL)),(col*CELL,0))
    for sheet, first_row in [(sys.argv[2],1),(sys.argv[3],4)]:
        for row,col,tile in silhouettes(sheet):
            pose = align(ImageOps.mirror(tile) if first_row == 1 and row == 2 and col == 0 else tile)
            atlas.alpha_composite(pose,(col*CELL,(row+first_row)*CELL))
            if col == 1:
                atlas.alpha_composite(ImageOps.mirror(pose),(3*CELL,(row+first_row)*CELL))
    atlas.quantize(colors=80,method=Image.Quantize.FASTOCTREE,dither=Image.Dither.NONE).save(sys.argv[4],optimize=True)


if __name__ == "__main__":
    main()
