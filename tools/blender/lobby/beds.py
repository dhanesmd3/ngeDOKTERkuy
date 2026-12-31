"""Lobby beds: ward bed (throwing target), bouncy bed (trampoline), bassinet. HEAD END is +Y, the player looks from -Y."""
import math
import sys
from pathlib import Path

import bmesh
from mathutils import Vector

sys.path.insert(0, str(Path(__file__).resolve().parent))
from kit import *  # noqa: E402,F403
from kit import _obj, tube as kit_tube  # noqa: E402


# ---------------------------------------------------------------- helpers

def tube(*args, angle=80, **kw):
    """kit.tube, also round with few sides."""
    return soften(kit_tube(*args, **kw), angle)


def arc(cx, cy, r, a0, a1, n):
    """n + 1 points on a circle, degrees."""
    return [(cx + r * math.cos(math.radians(a0 + (a1 - a0) * i / n)), cy + r * math.sin(math.radians(a0 + (a1 - a0) * i / n)))
            for i in range(n + 1)]


def rrect(w, d, r, n=3):
    """Outline of a rounded rectangle, counterclockwise, (n + 1) * 4 points."""
    x, y = w / 2 - r, d / 2 - r
    return arc(x, y, r, 0, 90, n) + arc(-x, y, r, 90, 180, n) + arc(-x, -y, r, 180, 270, n) + arc(x, -y, r, 270, 360, n)


def loft(rings, color, top=False, bottom=False, angle=50):
    """Skin over rings of 3D points (same count, counterclockwise from above, listed from bottom to top or outside to inside)."""
    bm = bmesh.new()
    vs = [[bm.verts.new(p) for p in ring] for ring in rings]
    n = len(vs[0])
    for a, b in zip(vs, vs[1:]):
        for i in range(n):
            bm.faces.new((a[i], a[(i + 1) % n], b[(i + 1) % n], b[i]))
    for ring, use, flip in ((vs[-1], top, False), (vs[0], bottom, True)):
        if use:
            c = bm.verts.new(sum((v.co for v in ring), Vector()) / n)
            for i in range(n):
                f = (ring[i], ring[(i + 1) % n], c)
                bm.faces.new(f[::-1] if flip else f)
    return _obj(bm, color, angle=angle)


def tag(outline, depth, at, color="white", r=.05, rot=(0, 0, 0), puff=0, back=False):
    """Plate facing -Y with a rounded front edge and no back: for things lying on a surface. `at` = middle of its back side."""
    area = sum(a[0] * b[1] - b[0] * a[1] for a, b in zip(outline, outline[1:] + outline[:1]))
    pts = outline if area > 0 else outline[::-1]
    n = len(pts)
    cx, cz = sum(p[0] for p in pts) / n, sum(p[1] for p in pts) / n
    inner = []
    for i, p in enumerate(pts):  # step inwards along the corner's normal
        a, b = Vector(pts[i - 1]), Vector(pts[(i + 1) % n])
        t = (b - a).normalized()
        inner.append((p[0] - t.y * r, p[1] + t.x * r))
    bm = bmesh.new()
    low = [bm.verts.new((x, 0, z)) for x, z in pts]
    high = [bm.verts.new((x, -depth, z)) for x, z in inner]
    for i in range(n):
        j = (i + 1) % n
        bm.faces.new((low[i], low[j], high[j], high[i]))
    if puff:
        c = bm.verts.new((cx, -depth - puff, cz))
        for i in range(n):
            bm.faces.new((high[i], high[(i + 1) % n], c))
    else:
        bm.faces.new(high)
    if back:
        bm.faces.new(low[::-1])
    bmesh.ops.triangulate(bm, faces=[f for f in bm.faces if len(f.verts) > 4])
    return move(_obj(bm, color, angle=75 if puff else 50), at, rot)


def hoop(x, y, z0, z1, r, d, color, crown=.08, n=4, sides=8):
    """Bent tube standing in the XZ plane: up, round corner, over, down."""
    right = arc(x - r, z1 - r, r, 0, 90, n)
    pts = [(x, z0), *right, *([(0, z1 + crown)] if crown else []), *[(-a, b) for a, b in reversed(right)], (-x, z0)]
    return tube([(a, y, b) for a, b in pts], d, color, sides, 1, caps=False)


def board(x, z0, z1, r, low=.3, crown=.08, n=4):
    """Outline (x, z) of a panel that fits into a hoop."""
    right = arc(x - r, z1 - r, r, 0, 90, n)
    foot = arc(x - low, z0 + low, low, -90, 0, 2)
    half = foot + right
    return half + [(0, z1 + crown)] + [(-a, b) for a, b in reversed(half)]


def heart_points(w, n=16):
    """Heart outline with evenly spaced points that always hit the tip and the dip."""
    fine = heart_outline(w, 720)[:361]  # right half, dip to tip
    way = [0]
    for a, b in zip(fine, fine[1:]):
        way.append(way[-1] + math.dist(a, b))
    m = n // 2
    half = [fine[min(range(361), key=lambda k: abs(way[k] - way[-1] * i / m))] for i in range(m + 1)]
    return half + [(-x, z) for x, z in half[-2:0:-1]]


def badge(w, depth, at, color="heart", rot=(0, 0, 0), n=16, r=.16):
    """Pillowy heart without a back. `r` = part of the width that slopes."""
    pts = heart_points(w, n)
    bm = bmesh.new()
    low = [bm.verts.new((x, 0, z)) for x, z in pts]
    high = [bm.verts.new((x * (1 - 2 * r), -depth, (z + .04 * w) * (1 - 2 * r) - .02 * w)) for x, z in pts]
    for i in range(n):
        j = (i + 1) % n
        bm.faces.new((low[j], low[i], high[i], high[j]))
    c = bm.verts.new((0, -depth * 1.25, .03 * w))
    for i in range(n):
        bm.faces.new((high[(i + 1) % n], high[i], c))
    return move(_obj(bm, color, angle=70), at, rot)


def slab(w, d, z0, z1, r, corner, color, at=(0, 0, 0), n=2, bulge=0):
    """Plump block without a bottom: straight sides that may bulge, rounded upper edge, round corners."""
    def ring(inset, z):
        return [(x, y, z) for x, y in rrect(w - 2 * inset, d - 2 * inset, max(.05, corner - inset), n)]
    rings = [ring(bulge, z0), ring(0, (z0 + z1) / 2 + .03), ring(r * .3, z1 - r * .3), ring(r, z1)] if bulge else \
        [ring(0, z0), ring(0, z1 - r), ring(r * .3, z1 - r * .3), ring(r, z1)]
    return move(loft(rings, color, top=True, angle=75), at)


def pillow(size, at, color, tilt, n):
    """Cushion with softly rounded corners."""
    o = cushion(size, color=color, n=n)
    a, b = size[0] / 2, size[1] / 2
    bend(o, lambda p: (p.x * math.sqrt(1 - .24 * min(1, (p.y / b) ** 2)), p.y * math.sqrt(1 - .24 * min(1, (p.x / a) ** 2)), p.z))
    return move(soften(o, 85), at, (tilt, 0, 0))


def castor(x, y, d=.72, pedal=0):
    """Wheel with fork and a brake pedal that points to y * pedal."""
    s = 1 if x > 0 else -1
    r = d / 2
    wheel = lathe([(0, -.15), (r, -.15), (r, .07), (r - .08, .15), (.13, .15), (0, .15)], (x, y, r), "charcoal", 10, (0, 90 * s, 0))
    paint(wheel, lambda c, n: "steel" if (Vector((0, c.y - y, c.z - r))).length < .12 else "charcoal")
    fork = rbox((.42, d * .8, .3), (x, y, d * .84), "steeldark", 0, top=(.8, .6))
    out = [wheel, fork]
    if pedal:
        out.append(rbox((.36, .34, .12), (x, y + pedal * (r + .1), d * .62), "amber", 0, rot=(pedal * -18, 0, 0)))
    return out


# ---------------------------------------------------------------- ward bed

def ward_bed():
    name = "Lobby_WardBed"
    begin(name)
    HX, HY = 2.42, 3.48  # posts
    main, cloth = [], []

    # frame: two bent tubes, white boards inside, soft tinted cushion and a heart on each
    for y, z1, r, zb, n in ((HY, 3.86, .95, 1.35, 4), (-HY, 2.36, .62, .98, 3)):
        main.append(hoop(HX, y, .6, z1, r, .32, "tealmid", n=n, sides=7))
        main.append(tag(board(HX - .04, zb, z1, r, n=n), .13, (0, y + .065, 0), "white", .03, back=True))
        cloth.append(tag(board(HX - .42, zb + .28, z1 - .36, r - .3, .2, .06, 3), .1, (0, y - .06, 0), "white", .09))
    main.append(badge(1.25, .21, (0, HY - .1, 2.94), n=20))
    main.append(badge(.74, .15, (0, -HY - .135, 1.65), n=16))

    # chassis, lift, castors
    main += [rbox((4.0, 6.7, .26), (0, 0, 1.22), "steel", 0)]
    main += both(tube([(2.28, -3.4, .78), (2.28, 3.4, .78)], .22, "steel", 6, 1, caps=False))
    main += both([rbox((.12, 2.3, .18), (2.03, 0, .98), "tealmid", 0, rot=(a, 0, 0)) for a in (11, -11)])
    main += both(lathe([(.2, 0), (.15, .09), (0, .09)], (2.09, 0, .96), "amber", 8, (0, 90, 0)))
    for x in (-1, 1):
        for y in (-1, 1):
            main += castor(x * 2.28, y * 3.18, pedal=y)

    # mattress with piping, pillow
    main.append(slab(4.26, 6.6, 1.32, 2.0, .24, .4, "white"))
    side = arc(1.75, 2.92, .4, 0, 90, 2)
    main.append(tube([(2.15, 1.2, 1.84), *[(x, y, 1.84) for x, y in side], *[(-x, y, 1.84) for x, y in reversed(side)], (-2.15, 1.2, 1.84)],
                     .1, "tealmid", 4, 1, caps=False))
    main.append(pillow((3.7, 1.85, 1.15), (0, 2.4, 2.24), "cream", 9, (6, 5)))

    # blanket: section across the bed (x, z, how much it waves), swept along y
    half = [(2.1, 1.16, 1), (2.23, 1.1, 1), (2.24, 1.32, .85), (2.2, 1.84, .3), (2.0, 2.06, 0)]
    section = [(-x, z, w) for x, z, w in half] + half[::-1]

    def drape(rows, lift=0):
        def at(u, v):
            x, z, w = section[round(u * (len(section) - 1))]
            y, dz = rows[round(v * (len(rows) - 1))]
            s = 1 if x > 0 else -1
            wave = math.sin(y * 3.4 + s * .7) + .5 * math.sin(y * 6.1 + 1.3 * s)
            grow = lift + dz
            return (x + s * (w * wave * .085 + (grow if abs(x) > 2.1 else grow * .5)), y, z + w * wave * .1 + (grow if z > 1.9 else 0))
        return at

    rows = [(-3.27, -.3), (-3.2, -.06)] + [(-2.95 + i * .43, 0) for i in range(10)]
    blanket = sheet(drape(rows), len(section) - 1, len(rows) - 1, 0, "white", angle=80)
    cloth.append(paint(blanket, lambda c, n: (.8,) * 3 if c.z < 1.34 and abs(c.x) > 2.1 else "white"))
    fold = [(.6, 0), (.64, .1), (.8, .14), (1.3, .14), (1.46, .08), (1.52, -.1)]
    turned = sheet(drape(fold), len(section) - 1, len(fold) - 1, 0, "white", angle=80)
    main.append(paint(turned, lambda c, n: "amber" if .64 < c.y < .8 else "white"))

    # side rails next to the head half
    z, y0, y1, r = 2.72, .2, 2.62, .42
    rail = [(y0, 1.2), *arc(y0 + r, z - r, r, 180, 90, 2), *arc(y1 - r, z - r, r, 90, 0, 2), (y1, 1.2)]
    main += both(tube([(2.3, y0, .9), *[(2.56, a, b) for a, b in rail], (2.3, y1, .9)], .18, "white", 6, 1, caps=False))
    main += both(tube([(2.56, y0, 2.2), (2.56, y1, 2.2)], .13, "white", 5, 1, caps=False))

    # target on the blanket
    target = lathe([(1.72, 0), (1.68, .06), (1.18, .07), (.64, .08), (.6, .12), (0, .13)], (0, -1.18, 2.05), "white", 22)
    main.append(paint(target, lambda c, n: ("heart", "white", "amber")[(math.hypot(c.x, c.y + 1.18) > .62) + (math.hypot(c.x, c.y + 1.18) > 1.18)]))

    # chart at the foot end
    main.append(tag(rrect(.8, 1.0, .1, 1), .07, (1.4, -3.61, 1.64), "amber", .03, (0, 4, 0)))
    main.append(tag([(-.27, -.36), (.27, -.36), (.27, .3), (-.27, .3)], .03, (1.4, -3.68, 1.62), "white", .01, (0, 4, 0)))
    main.append(rbox((.4, .1, .16), (1.43, -3.7, 2.04), "steeldark", 0, rot=(0, 4, 0)))

    join(name, main)
    join(name + "_Cloth", cloth, tint="mint")
    finish(name)


# ---------------------------------------------------------------- bouncy bed

def coil(x, y, z0, z1, d, wire=.16, turns=2.3, n=7):
    """Chunky round spring."""
    k = round(turns * n)
    return tube([(x + d / 2 * math.cos(2 * math.pi * i / n + 2.2), y + d / 2 * math.sin(2 * math.pi * i / n + 2.2), z0 + (z1 - z0) * i / k) for i in range(k + 1)],
                wire, mix("steel", "white", .55), 5, 1, caps=False)


def bounce_bed():
    name = "Lobby_BounceBed"
    begin(name)
    HX, HY = 3.2, 4.92
    dark, mid = (.62,) * 3, (.86,) * 3
    frame, mattress, cloth = [], [], []

    # posts with balls and bun feet, arched tubes, boards with a real heart-shaped hole
    for y, zp, top, hz, hw in ((HY, 3.7, 4.35, 3.12, 1.5), (-HY, 2.35, 2.75, 1.85, .95)):
        frame += both(tube([(HX, y, .2), (HX, y, zp)], .42, "white", 8, 1, caps=False))
        frame += both(ball(.84, (HX, y, zp + .26), "white", 10, 6))
        frame += both(lathe([(.24, 0), (.37, .09), (.37, .24), (.2, .37)], (HX, y, 0), dark, 9, angle=80))
        rise = [(HX * math.cos(math.radians(a)), y, zp - .35 + (top - zp + .2) * math.sin(math.radians(a))) for a in (0, 28, 58, 90, 122, 152, 180)]
        frame.append(tube(rise, .36, "white", 7, 1, caps=False))
        out = [(-HX + .1, .8), (HX - .1, .8)] + [(p[0] * .98, p[2]) for p in rise]
        panel = plate(out, .24, (0, y, 0), mid, 0)
        frame.append(cut(panel, plate(heart_points(hw, 16), 1, (0, y, hz), r=0), mid))

    # side beams, deck; the springs stand on the beams and go down with the mattress
    frame += both(tube([(HX, -HY, .26), (HX, HY, .26)], .28, "white", 7, 1, caps=False))
    frame.append(rbox((6.1, 9.6, .14), (0, 0, .13), dark, 0))
    for y in (-.5, 2.9):
        mattress += both(coil(2.86, y, .36, 1.12, .8))

    # quilt squares: seams run across the top and down the sides, where every square swells out like a pillow
    X, Y, D, S = -2.7, -2.34, 1.86, .075
    DX = -X * 2 / 3
    seam = mix("white", "lilac", .75)

    def in_seam(t):
        return min(t % 1, 1 - t % 1) < S

    side = [(2.55, -4.62, 0), (2.98, -4.36, 0), (3.0, -3.0, 0)]
    for i in range(4):
        depth = D if i < 3 else 4.42 - (Y + 3 * D)  # the last one lies under the pillow
        side += [(3.0, Y + i * D + t * depth, k) for t, k in ((0, 0), (S, .11), (.3, .37), (.7, .37), (1 - S, .11))]
    side += [(2.96, 4.42, 0), (2.55, 4.64, 0)]
    outline = side + [(-x, y, k) for x, y, k in reversed(side)]

    def ring(inset, swell, z):
        return [(x + math.copysign(1, x) * (k * swell - inset), y * (1 - inset / 4.7), z) for x, y, k in outline]

    body = loft([ring(.4, .3, .95), ring(.02, .95, 1.17), ring(.02, .95, 1.49), ring(.26, .1, 1.72)], "white", top=True, angle=85)

    def side_color(c, n):
        t = (c.y - Y) / D
        return seam if abs(c.x) > 2.6 and 0 < t + S < 3 + 2 * S and in_seam(t) and n.z < .95 else "white"

    mattress.append(paint(body, side_color))
    steps = [i + t for i in range(3) for t in (0, S, .5, 1 - S)] + [3]

    def quilt(u, v):
        a, b = steps[round(u * 12)], steps[round(v * 12)]
        flat_ = min(a % 1, b % 1) == 0
        dome = (a % 1 == .5) + (b % 1 == .5)
        return (X + a * DX, Y + b * D, 1.725 if flat_ else (1.775, 1.86, 1.93)[dome])

    top = sheet(quilt, 12, 12, 0, "white", angle=85)
    mattress.append(paint(top, lambda c, n: seam if in_seam((c.x - X) / DX) or in_seam((c.y - Y) / D) else "white"))
    join_pivot = (0, 0, 1.37)
    for i in (1, 2):
        for j in (1, 2):
            cloth.append(lathe([(.25, 0), (.2, .1), (0, .15)], (X + i * DX, Y + j * D, 1.72), "white", 8, angle=80))

    # marshmallow pillow, sunk into the mattress so that nothing gapes below it
    def puff(inset, z, sag=0):
        return [(x, y, z - sag * (abs(x) / 2.6) ** 3) for x, y in rrect(5.2 - 2 * inset, 2.1 - 2 * inset, .72 - inset * .4, 3)]

    mattress.append(loft([[Vector(p) + Vector((0, 3.5, 0)) for p in r] for r in
                          (puff(.25, 1.6), puff(0, 2.1, .05), puff(.13, 2.56, .16), puff(.5, 2.86, .26))], "white", top=True, angle=85))

    # blanket over the foot end
    half = [(3.12, .96, 1), (3.3, .92, 1), (3.33, 1.4, .5), (3.12, 1.74, 0), (2.7, 1.88, 0)]
    section = [(-x, z, w) for x, z, w in half] + half[::-1]
    rows = [(-4.68, -.5), (-4.4, 0), (-3.6, .02), (-2.75, .02), (-2.68, .13), (-2.28, .15), (-2.16, -.16)]

    def band(u, v):
        x, z, w = section[round(u * (len(section) - 1))]
        y, dz = rows[round(v * (len(rows) - 1))]
        s = 1 if x > 0 else -1
        wave = math.sin(y * 3.1 + s)
        return (x + s * (.04 * w * wave + max(dz, -.1)), y, z + .05 * w * wave + (dz if z > 1.5 else 0))

    cloth.append(sheet(band, len(section) - 1, len(rows) - 1, 0, "white", angle=80))
    pts = heart_points(1.7, 18)
    rings = [[(x * k, -3.55 + (z + .06) * k - .06, 1.86 + h) for x, z in reversed(pts)] for k, h in ((1, 0), (.93, .13), (.62, .24))]
    mattress.append(loft(rings, "white", top=True, angle=85))

    join(name, frame, tint="purple")
    join(name + "_Mattress", mattress, pivot=join_pivot)
    join(name + "_Cloth", cloth, pivot=join_pivot, tint="lilac")
    finish(name)


# ---------------------------------------------------------------- bassinet

def bassinet():
    name = "Lobby_Bassinet"
    begin(name)
    main, cab = [], []

    def ring(w, d, r, z, tilt=9):
        t = math.radians(tilt)
        return [(x, y * math.cos(t), z + y * math.sin(t)) for x, y in rrect(w, d, r, 4)]

    # tub: outer wall, rolled rim, inner wall
    main.append(loft([ring(2.1, 2.05, .5, 1.16), ring(2.52, 2.46, .6, 1.76)], "glass", bottom=False))
    main.append(loft([ring(2.52, 2.46, .6, 1.76), ring(2.7, 2.62, .66, 1.8), ring(2.62, 2.56, .64, 1.92), ring(2.36, 2.3, .56, 1.9)], "white"))
    main.append(loft([ring(2.36, 2.3, .56, 1.9), ring(2.14, 2.1, .5, 1.38)], mix("glass", "sky", .35)))
    main.append(loft([ring(2.16, 2.12, .5, 1.3), ring(2.1, 2.06, .5, 1.42)], "white", top=True))
    main.append(slab(1.7, .85, 0, .24, .2, .24, "cream", (0, 0, 0), 1))
    move(main[-1], (0, .5, 1.48), (12, 0, 0))

    # cabinet with drawer
    cab.append(slab(2.1, 1.9, .38, 1.24, .2, .34, "white", (0, .05, 0)))
    cab.append(tag(rrect(1.6, .46, .12, 1), .07, (0, -.9, .66), (.86,) * 3, .05))
    main.append(tube([(-.3, -.95, .7), (-.24, -1.1, .7), (.24, -1.1, .7), (.3, -.95, .7)], .11, "white", 4, 1, caps=False))
    for x in (-1, 1):
        for y in (-1, 1):
            main.append(lathe([(0, -.14), (.24, -.14), (.24, .03), (.11, .14), (0, .14)], (x * .82, y * .7 + .05, .24), "charcoal", 8, (0, 90 * x, 0), angle=50))
            paint(main[-1], lambda c, n: "steel" if n.x * x > .95 else "charcoal")

    # card holder with a heart
    main.append(tag(rrect(1.1, .5, .1, 1), .08, (0, -1.12, 1.3), "white", .04, (19, 0, 0)))
    main.append(badge(.4, .06, (0, -1.222, 1.297), "heart", (19, 0, 0), 12))

    join(name, main)
    join(name + "_Cabinet", cab, tint="lilac")
    finish(name)


if __name__ == "__main__":
    only = export_asset.cli_args()
    for key, make in dict(ward=ward_bed, bounce=bounce_bed, bassinet=bassinet).items():
        if not only or key in only:
            make()
