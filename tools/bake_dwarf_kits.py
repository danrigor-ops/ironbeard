"""Bake original Durgan / Thrain sprites directly on the 72 px actor grid.

Requires Pillow. Run from project root: python tools/bake_dwarf_kits.py
West frames are the pixel mirrors of the authored east view. Other views are distinct.
All colours are flat RGBA with intentional stepped highlights; no generated source or paid assets.
"""
from math import cos, radians, sin
from pathlib import Path
from PIL import Image, ImageDraw, ImageOps

CELL = 72
ART = Path("art/fallen")
INK, SHADOW, LINEN = "#191622", "#30262a", "#d5c5aa"
KITS = {
    "durgan": dict(metal=("#39313a","#59505a","#8c7980","#c3a5a0"),
                   trim=("#653138","#a7553c","#e0885a"), skin=("#7c4139","#ba704f","#e59c68"),
                   beard=("#441f23","#78392c","#bb6343","#e59058"), boots=("#30202a","#65404a"),
                   core="#efb16a"),
    "thrain": dict(metal=("#273944","#415c62","#6c8f8a","#a9c8b6"),
                   trim=("#6b4d32","#aa824e","#dfb779"), skin=("#725042","#ab8062","#d4a284"),
                   beard=("#35494f","#717e77","#aeb4a5","#d9d8bd"), boots=("#222631","#424e50"),
                   core="#baf1ca"),
}

def frame(hero, face, pose):
    img = Image.new("RGBA", (CELL,CELL))
    pen = ImageDraw.Draw(img)
    kit = KITS[hero]
    m0,m1,m2,m3 = kit["metal"]
    t0,t1,t2 = kit["trim"]
    sk0,sk1,sk2 = kit["skin"]
    b0,b1,b2,b3 = kit["beard"]
    boot0,boot1 = kit["boots"]
    is_thrain = hero == "thrain"
    side = face == "east"
    back = face == "north"
    crouch = 2 if pose in (3,6) else -2 if pose == 4 else 0
    lean = 3 if pose == 5 and side else -2 if pose == 4 and side else 0

    def poly(points, fill, outline=None):
        pen.polygon(points, fill=fill, outline=outline)

    def path(points, fill, width=1):
        pen.line(points, fill=fill, width=width)

    def pixel(x,y,color):
        pen.point((x,y),fill=color)

    def body(points):
        return [(x+lean,y+crouch) for x,y in points]

    # Purposeful weapon posing. Angle measures from the hand to the head.
    angles = {
        "south": [-35,-41,-28,-42,-76,18,32],
        "north": [-52,-45,-58,-49,-73,-17,23],
        "east":  [-39,-43,-36,-35,-81,-5,27],
    }
    hx, hy = ((42+lean,45+crouch) if side else (46,45+crouch))
    if pose == 3:
        hx,hy = (39+lean,42+crouch) if side else (35,43+crouch)
    if pose == 4:
        hx,hy = (51,35+crouch)
    if pose == 5:
        hx,hy = (38+lean,43+crouch) if side else (39,44+crouch)

    angle = radians(angles[face][pose])
    u,v = cos(angle),sin(angle)
    extents = [(-17,-2),(-17,2),(28,-11),(28,11)]
    x_bounds = [round(hx+a*u-b*v) for a,b in extents]
    y_bounds = [round(hy+a*v+b*u) for a,b in extents]
    hx += max(0,2-min(x_bounds))-max(0,max(x_bounds)-69)
    hy += max(0,2-min(y_bounds))-max(0,max(y_bounds)-69)

    def weapon():
        def coords(along, across):
            return round(hx+along*u-across*v), round(hy+along*v+across*u)
        def segment(points,color,edge=None):
            poly([coords(*p) for p in points],color,edge)
        length = 17 if is_thrain else 16
        segment([(-17,-2),(length,-2),(length,2),(-17,2)],t0,INK)
        path([coords(-16,-1),coords(length-1,-1)],t1)
        for k in range(-14,6,4):
            path([coords(k,-2),coords(k+1,1)],"#392930")
        if is_thrain:
            segment([(13,-6),(15,-8),(25,-8),(27,-5),(27,5),(25,8),(15,8),(13,6)],m1,INK)
            segment([(15,-6),(24,-6),(25,-4),(25,4),(23,6),(15,6)],m0)
            segment([(16,-5),(21,-5),(21,5),(16,5)],m2)
            segment([(21,-5),(24,-5),(24,5),(21,5)],m1)
            path([coords(16,-4),coords(19,0),coords(16,4)],kit["core"])
            path([coords(19,0),coords(23,0)],t2)
            pixel(*coords(24,-5),m3)
        else:
            segment([(10,-8),(14,-11),(24,-11),(28,-8),(28,8),(24,11),(14,11),(10,8)],m0,INK)
            segment([(12,-7),(16,-9),(24,-9),(26,-7),(26,7),(22,9),(13,8)],m1)
            path([coords(14,-9),coords(23,-9),coords(26,-6),coords(26,6)],m2)
            path([coords(16,-7),coords(16,7)],t1,2)
            path([coords(22,-6),coords(22,5)],m3)
            for a,b in [(18,-5),(19,5),(23,0)]:
                pixel(*coords(a,b),m0)

    if back:
        weapon()

    # Boots deliberately shift fore/aft without shifting the runtime ground anchor.
    for x, flip in ((22,-1),(38,1)):
        foot = (2*flip if pose == 1 else -2*flip if pose == 2 else 0)
        x += (2 if side else 0)+lean
        y = 54+foot
        poly([(x-2,y),(x+9,y-2),(x+12,y+4),(x+12,y+9),(x-4,y+9),(x-5,y+6)],boot0,INK)
        path([(x-4,y+7),(x+10,y+7)],boot1,2)
        path([(x,y+2),(x+7,y+1)],t0)
        pixel(x+6,y+2,t1)
        if is_thrain:
            path([(x+2,y+4),(x+9,y+3)],m2)

    # Apron / coat flaps, shaped differently from the axes and shields on Borin.
    poly(body([(22,38),(47,38),(53,49),(49,58),(40,57),(36,54),(30,58),(20,56),(18,47)]),m0,INK)
    poly(body([(24,42),(44,42),(46,53),(39,55),(35,51),(31,56),(23,54)]),t0)
    path(body([(23,51),(26,54),(31,53)]),t1)
    path(body([(40,53),(46,52),(47,48)]),m1)

    # Upper torso: Durgan has open forearms and a horned plate; Thrain has sealed pauldrons.
    poly(body([(23,24),(43,23),(49,27),(52,34),(49,44),(43,49),(26,49),(19,44),(17,35),(18,29)]),m0,INK)
    poly(body([(25,26),(42,26),(47,30),(46,39),(43,45),(26,46),(23,40),(23,32)]),m1)
    if is_thrain:
        for y in [32,37,42]:
            path(body([(25,y-1),(30,y+1),(40,y+1),(46,y-1)]),m2,2)
            path(body([(25,y),(30,y+2),(40,y+2),(45,y)]),m0)
        if not back:
            path(body([(32,33),(36,30),(40,34),(36,39),(32,33)]),t1)
            pixel(36+lean,34+crouch,kit["core"])
    else:
        poly(body([(24,30),(41,26),(44,35),(37,40),(27,40)]),SHADOW)
        path(body([(24,30),(39,43),(43,46)]),t0,5)
        path(body([(24,29),(38,41),(43,44)]),t1,2)
        path(body([(27,31),(32,36)]),t2)
    path(body([(20,43),(26,47),(45,46),(50,42)]),INK,3)
    path(body([(25,45),(45,45)]),t1)
    poly(body([(34,43),(40,43),(41,46),(37,49),(33,46)]),t0,INK)
    path(body([(35,44),(39,44),(38,46)]),t2)

    for x,sgn in ((20,-1),(48,1)):
        if side and sgn < 0:
            x = 24
        lift = -4 if pose == 4 and sgn > 0 else 1 if pose == 3 else 0
        if is_thrain:
            poly(body([(x-7,30+lift),(x-6,24+lift),(x+2,22+lift),(x+7,27+lift),
                       (x+7,35+lift),(x+3,43+lift),(x-5,44+lift),(x-8,40+lift)]),m0,INK)
            poly(body([(x-6,30+lift),(x-4,25+lift),(x+1,24+lift),(x+5,28+lift),
                       (x+4,33+lift),(x-3,35+lift)]),m2)
            path(body([(x-5,27+lift),(x+1,24+lift),(x+4,26+lift)]),m3)
        else:
            poly(body([(x-6,30+lift),(x-5,26+lift),(x+2,25+lift),(x+7,30+lift),
                       (x+7,39+lift),(x+3,44+lift),(x-4,44+lift),(x-8,40+lift)]),sk0,INK)
            poly(body([(x-6,33+lift),(x-3,28+lift),(x+2,28+lift),(x+5,31+lift),
                       (x+4,36+lift),(x,40+lift),(x-5,39+lift)]),sk1)
            path(body([(x-5,34+lift),(x-3,30+lift),(x+1,29+lift)]),sk2)
            path(body([(x-5,40+lift),(x+4,38+lift)]),m0,3)
            path(body([(x-4,39+lift),(x+3,38+lift)]),t1)
        for dx,dy in [(-3,36),(3,32)]:
            if is_thrain:
                pixel(x+dx+lean,dy+crouch+lift,t2)

    # Head and beard are distinct per face. Top-left highlighting is deliberate.
    nx = 3 if side else 0
    def head(points):
        return body([(x+nx,y) for x,y in points])

    if is_thrain:
        if not back:
            poly(head([(24,21),(43,20),(47,26),(43,34),(39,40),(35,37),(31,41),(27,36),(22,28)]),b0,INK)
            poly(head([(25,23),(42,22),(44,27),(39,34),(38,37),(34,32),(31,38),(28,34),(25,29)]),b1)
            for x,y in [(28,25),(31,27),(34,24),(37,24),(40,25)]:
                path(head([(x,y),(x+1,y+4),(x,y+8)]),b2)
            pixel(34+lean+nx,31+crouch,b3)
    else:
        if not back:
            poly(head([(23,20),(42,20),(47,26),(44,36),(38,39),(32,38),(27,40),(23,34),(20,28)]),b0,INK)
            poly(head([(24,22),(42,22),(44,28),(41,34),(35,36),(31,35),(28,37),(25,33),(23,29)]),b1)
            for x,y in [(25,26),(29,27),(32,25),(36,26),(40,24)]:
                path(head([(x,y),(x+1,y+3),(x-1,y+7)]),b2)
                pixel(x+lean+nx,y+crouch,b3)

    if is_thrain:
        poly(head([(22,24),(23,16),(26,11),(33,8),(40,9),(45,13),(48,22),(45,27),
                   (40,25),(36,28),(31,25),(25,27)]),m0,INK)
        poly(head([(24,22),(26,15),(30,11),(36,10),(42,12),(45,18),(44,23),(36,25),(29,23)]),m1)
        path(head([(24,19),(27,14),(32,11),(38,11)]),m3)
        path(head([(26,22),(30,22),(36,25),(43,22),(46,20)]),t2,2)
        path(head([(34,12),(37,14),(34,17),(37,20)]),kit["core"])
        if not back:
            path(head([(27,24),(31,26),(35,26),(41,24)]),INK,2)
            pixel(39+lean+nx,25+crouch,kit["core"])
            if not side:
                pixel(31+lean,25+crouch,kit["core"])
        else:
            path(head([(29,16),(29,20),(40,20),(42,16)]),m2,2)
    else:
        # The broken left horn and riveted dual cheek guard read as asymmetry, even at 1x.
        poly(head([(23,18),(19,14),(16,15),(16,20),(21,24),(26,24)]),LINEN,INK)
        poly(head([(40,16),(45,13),(49,12),(49,18),(45,23),(41,24)]),LINEN,INK)
        path(head([(18,17),(20,21),(23,22)]),"#7d5d55")
        path(head([(47,15),(46,19),(44,21)]),"#7d5d55")
        poly(head([(22,23),(24,14),(29,11),(39,11),(44,15),(47,22),(44,27),(40,24),(27,25),(24,26)]),m0,INK)
        poly(head([(24,21),(26,16),(31,13),(37,13),(42,16),(44,22),(39,23),(28,23)]),m1)
        path(head([(26,18),(29,14),(34,13),(39,14)]),m2,2)
        path(head([(25,22),(30,21),(39,21),(44,22)]),t1)
        if not back:
            path(head([(28,23),(33,24),(36,23),(41,23)]),INK,2)
            path(head([(34,24),(35,27),(37,27)]),sk2)
            pixel(40+lean+nx,23+crouch,LINEN)
            if not side:
                pixel(30+lean,23+crouch,LINEN)
        else:
            path(head([(32,13),(32,21),(38,23)]),m2)

    if not back:
        if pose == 4:
            path(body([(46,39),(51,35),(52,32)]),m0 if is_thrain else sk0,6)
        weapon()
    if not back:
        poly([(hx-4,hy-3),(hx+3,hy-4),(hx+5,hy),(hx+2,hy+4),(hx-3,hy+4),(hx-5,hy+1)],
             m1 if is_thrain else sk1,INK)
        path([(hx-3,hy-2),(hx+2,hy-3)],m2 if is_thrain else sk2)

    return img


if __name__ == "__main__":
    for hero in KITS:
        atlas = Image.new("RGBA",(CELL*4,CELL*7))
        for row in range(7):
            for col,face in enumerate(("south","east","north","east")):
                pix = frame(hero,face,row)
                atlas.alpha_composite(ImageOps.mirror(pix) if col == 1 else pix,(col*CELL,row*CELL))
        atlas.save(ART/f"{hero}_motion.png",optimize=True)
