"""Four props of the Lobby: the heart mascot of the fountain, the tinted teddy, the wheelchair and the rescue helicopter.

Run with names behind "--" to build only those: ... --python tools/blender/lobby/props.py -- Lobby_Teddy
"""
import math
import sys
from pathlib import Path

import bmesh
import bpy
from mathutils import Matrix, Vector
from mathutils.bvhtree import BVHTree

sys.path.insert(0, str(Path(__file__).resolve().parent))
from kit import (_obj, ball, begin, bend, both, copy, cushion, cyl, finish, flat, fuse, heart, heart_outline, join, lathe,  # noqa: E402,F401
                 mix, move, paint, plate, rbox, rgb, soften, spline, tris, tube)
from dolls import MOUTH, Skin, aim, by_face, crescent, horn, line, oval, patch  # noqa: E402

rad, sin, cos = math.radians, math.sin, math.cos
TIRE = "#2B3336"


# ---------------------------------------------------------------- helpers

def cull(objs, floor=0.0, rays=140, blockers=(), keep=.03):
    """Takes away the faces nobody can see: inside other pieces or against the floor."""
    objs = flat(objs)
    verts, faces = [], []
    for o in objs + flat(blockers):
        n = len(verts)
        verts += [v.co.copy() for v in o.data.vertices]
        faces += [[i + n for i in p.vertices] for p in o.data.polygons]
    if floor is not None:
        n = len(verts)
        verts += [Vector((x, y, floor - .02)) for x, y in ((-60, -60), (60, -60), (60, 60), (-60, 60))]
        faces.append([n, n + 1, n + 2, n + 3])
    tree = BVHTree.FromPolygons(verts, faces)
    gold = math.pi * (3 - math.sqrt(5))
    dirs = [Vector((cos(i * gold) * math.sqrt(1 - z * z), sin(i * gold) * math.sqrt(1 - z * z), z))
            for i, z in ((i, 1 - 2 * (i + .5) / rays) for i in range(rays))]
    for o in objs:
        bm = bmesh.new()
        bm.from_mesh(o.data)
        bm.normal_update()
        gone = []
        for f in bm.faces:
            c = f.calc_center_median()
            spots = [c, *[c.lerp(v.co, .9) for v in f.verts], *[c.lerp((e.verts[0].co + e.verts[1].co) / 2, .9) for e in f.edges]]
            out = [d for d in dirs if d.dot(f.normal) > .02]
            if all(sum(tree.ray_cast(p + f.normal * .006, d)[0] is None for d in out) < len(out) * keep for p in spots):
                gone.append(f)
        bmesh.ops.delete(bm, geom=gone, context="FACES")
        bm.to_mesh(o.data)
        bm.free()
    return objs


def report(**groups):
    print("  - " + ", ".join(f"{k} {tris(v)}" for k, v in groups.items()))


def mirror(pts):
    return [(-x, y, z) for x, y, z in pts]


def frame_on(skin, x, z, y0=0):
    """Frame on the front of a shape, seen from the front at (x, z)."""
    return skin.spot((x, y0, z), (0, -1, 0))


# ---------------------------------------------------------------- mascot

def puffy_heart(w, h, depth, color, at, n=44, phis=(-90, -64, -41, -20, 0, 22, 46, 68, 90), soft=.05, melt=650):
    """Balloon heart: rings around the Y axis, heart shaped at the rim and round near the middle of front and back."""
    raw = [Vector((x, z)) for x, z in heart_outline(1, 240)]
    for _ in range(melt):  # a blunt, plump tip; the notch stays
        raw = [p.lerp((raw[i - 1] + raw[(i + 1) % 240]) / 2, .5 if p.y < .1 else .12) for i, p in enumerate(raw)]
    half = raw[:121]  # notch -> tip along the right side
    run = [0]
    for a, b in zip(half, half[1:]):
        run.append(run[-1] + (b - a).length)
    pts = []
    for i in range(n // 2 + 1):
        s = run[-1] * i / (n // 2)
        k = max(1, next(j for j, r in enumerate(run) if r >= s - 1e-9))
        pts.append(half[k - 1].lerp(half[k], (s - run[k - 1]) / (run[k] - run[k - 1])))
    pts += [Vector((-p.x, p.y)) for p in pts[-2:0:-1]]
    zs = [p.y for p in pts]
    mid = (max(zs) + min(zs)) / 2
    pts = [Vector((p.x, (p.y - mid) / (max(zs) - min(zs)))) for p in pts]
    egg = [p.normalized() * .43 if p.length else p for p in pts]
    egg = [Vector((p.x, p.y + .06)) for p in egg]
    bm = bmesh.new()
    rings = []
    for phi in phis:
        s = cos(rad(phi)) ** .82
        y = sin(rad(phi)) * depth / 2
        if s < 1e-3:
            rings.append([bm.verts.new((0, y, .06 * h))])
            continue
        t = s ** 3.4 * (1 - soft)
        rings.append([bm.verts.new((q.x * w, y, .06 * h * (1 - s) + q.y * h * s)) for q in (Vector((e.lerp(p, t).x * s, e.lerp(p, t).y)) for e, p in zip(egg, pts))])
    for a, b in zip(rings, rings[1:]):
        for i in range(n):
            j = (i + 1) % n
            q = [a[i % len(a)], a[j % len(a)], b[j % len(b)], b[i % len(b)]]
            bm.faces.new([v for k, v in enumerate(q) if v not in q[:k]])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
    return move(_obj(bm, color, angle=100), at)


def strap(skin, points, w, color, thick=.05, closed=True):
    """Flat band lying on a skin: points = [(position, outward)]. Three faces wide with sloping rims."""
    bm = bmesh.new()
    rows = []
    for p, d in points:
        rows.append([bm.verts.new(p + Vector((0, 0, z)) + d * t) for z, t in ((-w / 2, -.03), (-w * .36, thick), (w * .36, thick), (w / 2, -.03))])
    for a, b in list(zip(rows, rows[1:])) + ([(rows[-1], rows[0])] if closed else []):
        for i in range(3):
            bm.faces.new((a[i], b[i], b[i + 1], a[i + 1]))
    return _obj(bm, color, angle=85)


def ribbon(points, outs, w, color, thick):
    """Flat bar along a path, `thick` over it, sides only."""
    bm = bmesh.new()
    rows = []
    for i, (p, d) in enumerate(zip(points, outs)):
        way = (points[min(i + 1, len(points) - 1)] - points[max(i - 1, 0)]).normalized()
        out = (d - way * d.dot(way)).normalized()
        s = way.cross(out)
        rows.append([bm.verts.new(p + s * a * w / 2 + out * t) for a, t in ((-1, 0), (-.75, thick), (.75, thick), (1, 0))])
    for a, b in zip(rows, rows[1:]):
        for i in range(3):
            bm.faces.new((a[i], b[i], b[i + 1], a[i + 1]))
    o = _obj(bm, color, angle=50)
    if o.data.polygons[1].normal.dot(outs[0]) < 0:
        o.data.flip_normals()
    return o


def finger(d, h, color="white", sides=7):
    return lathe([(d * .42, 0), (d * .52, h * .6), (d * .36, h * .89), (0, h)], color=color, sides=sides, angle=100)


def toon_eye(skin, x, z, w, h, iris, s, look=(0, 0)):
    f = frame_on(skin, x, z)
    return [patch(skin, f, oval(w * 1.2, h * 1.14, 24), "white", .06, .01, ((.84, .9),)),
            patch(skin, f, oval(w, h, 24, at=look), "ink", .11, .068, ((.62, .85),)),
            patch(skin, f, crescent(w * .8, h * .82, look), iris, .125, .1, ()),
            patch(skin, f, oval(w * .42, h * .36, 14, at=(look[0] + w * .15, look[1] + h * .22)), "white", .15, .105, ()),
            patch(skin, f, oval(w * .19, h * .16, 10, at=(look[0] - w * .2, look[1] - h * .16)), "white", .15, .11, ())]


def mascot():
    n = "Lobby_HeartMascot"
    begin(n)
    pink = "heart"
    body = puffy_heart(3.72, 3.7, 2.4, pink, (0, 0, 2.74))
    skin = Skin(body)
    face = [toon_eye(skin, s * .58, 2.93, .6, .82, "#B0406F", s, (-s * .02, 0)) for s in (-1, 1)]
    f = frame_on(skin, 0, 2.09)
    jaw = lambda k: [(cos(t) * .44 * k, .17 - sin(t) ** .85 * .49 * k) for t in (math.pi * i / 14 for i in range(15))]  # noqa: E731
    smile = jaw(1) + [(x, .13 + .06 * (abs(x) / .4) ** 2) for x in (-.4, -.27, -.13, 0, .13, .27, .4)]
    tongue = [p for p in jaw(.84) if p[1] < -.09] + [(x, -.06 + .055 * cos(x / .3 * math.pi / 2)) for x in (-.24, -.12, 0, .12, .24)]
    face += [patch(skin, f, smile, MOUTH, .055, .015, ((.8, .9),)), patch(skin, f, tongue, "blush", .09, .06, ())]
    face += [patch(skin, frame_on(skin, s * .88, 2.31), oval(.4, .25, 16), "#FFB7D0", .095, .02, ()) for s in (-1, 1)]
    face += [line(skin, frame_on(skin, s * .58, 3.49), [(-.17 * s - .02, -.02), (0, .06), (.17 * s, -.02)], .09, "#8A2A58", .05, 3) for s in (-1, 1)]
    # limbs
    limbs = [horn([(-.95, .2, 2.4, .6), (-1.76, -.08, 2.42, .43), (-2.06, -.25, 2.86, .39), (-2.12, -.27, 3.3, .37)], 9, pink, 3),
             horn([(.9, .2, 2.45, .6), (1.74, .0, 2.2, .43), (1.8, -.32, 1.78, .39), (1.68, -.66, 1.58, .37)], 9, pink, 3)]
    limbs += [horn([(s * .4, .05, 1.75, .8), (s * .54, .02, 1.05, .64), (s * .58, 0, .6, .52)], 12, pink, 1) for s in (-1, 1)]
    shoes = []
    for s in (-1, 1):
        o = lathe([(.46, 0), (.45, .17), (.41, .36), (.28, .59), (0, .68)], color="white", sides=15, angle=60)
        by_face(o, lambda p: "tealmid" if p.center.z < .165 else "white")
        shoes.append(move(o, (s * .62, -.16, 0), (0, 0, s * 10), (1, 1.32, 1)))
    shoes += [move(cyl(.66, .2, (0, 0, 0), "tealmid", 14), (s * .59, .02, .68)) for s in (-1, 1)]
    # mittens
    wave = [ball((.62, .44, .62), (0, 0, .3), "white", 11, 7), move(finger(.25, .46), (-.17, 0, .42), (0, -20, 0)), move(finger(.26, .5), (0, 0, .46)),
            move(finger(.25, .46), (.17, 0, .42), (0, 20, 0)), move(finger(.24, .38), (.17, -.04, .24), (12, 52, 0))]
    rest = [ball((.6, .48, .7), (0, 0, .34), "white", 11, 7), move(finger(.24, .46), (-.1, .14, .3), (-28, -20, 0))]
    cuffs = [cyl(.5, .19, color="tealmid", sides=15) for _ in range(2)]
    for o in wave:
        move(o, (-2.14, -.27, 3.33), (0, -14, 0))
    move(cuffs[0], (-2.12, -.27, 3.32))
    for o in rest:
        move(o, (1.67, -.7, 1.56), (122, 0, 8))
    move(cuffs[1], (1.67, -.68, 1.57), (118, 0, 18))

    def ring(z_front, z_back, lift, k, turn=(0, 360), closed=True):
        """Points around the body on a tilted plane. turn: part of the way around, 0 = front, 90 = the mascot's left."""
        out = []
        for i in range(k if closed else k + 1):
            a = rad(turn[0] + (turn[1] - turn[0]) * i / k)
            a += .28 * sin(2 * a)  # closer together at the narrow sides
            z = z_front + (z_back - z_front) * (1 - cos(a)) / 2
            d = Vector((sin(a), -cos(a), 0))
            p = skin.tree.ray_cast(Vector((0, 0, z)) + d * 4, -d)[0]
            out.append((p, d) if lift is None else p + d * lift)
        return out
    # stethoscope around the neck: two tubes from the knot, steel ear tubes with dark tips behind, the chest piece in his hand
    neck = [tube(ring(1.42, 2.75, .06, 14, (-104, 104), False), .18, "teal", 5, 1)]
    for s in (-1, 1):
        ear = ring(1.42, 2.75, .07, 4, (s * 100, s * 158), False)
        neck += [tube(ear, .13, "steeldark", 5, 1), ball((.24, .24, .24), ear[-1], "charcoal", 7, 5)]
    knot = skin.put(frame_on(skin, 0, 1.4), 0, 0, .08)
    chest = Vector((1.6, -1.3, 1.24))
    piece = [tube([knot, Vector((.06, -1.14, 1.12)), Vector((.42, -1.24, .84)), Vector((.98, -1.28, .74)), Vector((1.42, -1.27, .84)), chest + Vector((-.06, .02, -.28))], .16, "teal", 6, 2),
             aim(lathe([(.1, -.2), (.17, -.12), (.12, .2)], color="steel", sides=8), knot, (0, -.3, -1))]
    disc = lathe([(0, -.08), (.3, -.08), (.37, 0), (.35, .1), (.27, .13), (.25, .1), (0, .12)], color="steeldark", sides=16, angle=40)
    by_face(disc, lambda p: "#EAF7FC" if math.hypot(p.center.x, p.center.y) < .255 and p.center.z > .09 else mix("steel", "steeldark", .45))
    piece.append(aim(disc, chest, (-.12, -1, .14)))
    # head mirror
    band = strap(skin, ring(3.7, 3.6, None, 23), .25, "white", .06)
    m = lathe([(0, 0), (.36, 0), (.41, .06), (.37, .13), (.29, .08), (.1, .06), (0, .07)], color="steel", sides=20, angle=40)
    by_face(m, lambda p: "charcoal" if Vector((p.center.x, p.center.y)).length < .09 and p.center.z > .05 else ("steel" if Vector((p.center.x, p.center.y)).length > .27 else "#E9F6FB"))
    top = skin.tree.ray_cast(Vector((0, -4, 3.7)), Vector((0, 1, 0)))[0]
    mirror_ = [aim(m, top + Vector((0, -.16, .14)), (0, -1, .28))]
    parts = cull([body, face, limbs, shoes, wave, rest, cuffs, neck, piece, band, mirror_])
    report(body=body, face=face, limbs=limbs, shoes=shoes, hands=[*wave, *rest], cuffs=cuffs, neck=neck, piece=piece, band=band, mirror=mirror_, total=parts)
    join(n, parts)
    return finish(n)


# ---------------------------------------------------------------- wheelchair

SEAT_TOP, SEAT = 1.9, (2.2, 2.0)  # an invisible Roblox seat stays here: 2.2 x 2.0, centered on x 0, y 0, top at 1.9
AXLE = (1.55, .3, 1.35)
STEEL, DARKSTEEL = "steel", "steeldark"


def turned(profile, sides, colors, angle=75):
    """Lathe around X with a color per band of the profile."""
    o = lathe(profile, color="white", sides=sides, angle=angle)
    mids = [((a[0] + b[0]) / 2, (a[1] + b[1]) / 2) for a, b in zip(profile, profile[1:])]
    by_face(o, lambda p: colors[min(range(len(mids)), key=lambda i: abs(mids[i][1] - p.center.z) * 3 + abs(mids[i][0] - math.hypot(p.center.x, p.center.y)))])
    return move(o, rot=(0, 90, 0))


def spokes(r0, r1, w, d, n, color, turn=0):
    """Flat star of bars around X."""
    out = []
    for i in range(n):
        a = 2 * math.pi * i / n + turn
        out.append(move(tube([(0, 0, r0), (0, 0, r1)], w, color, 3, 1, caps=False, flat_=d / w), rot=(math.degrees(a), 0, 0)))
    return out


def sheet_strip(w, h, color):
    """One upright face looking to -Y: a printed line or stitch."""
    bm = bmesh.new()
    bm.faces.new([bm.verts.new((x * w / 2, 0, z * h / 2)) for x, z in ((-1, -1), (1, -1), (1, 1), (-1, 1))])
    return _obj(bm, color)


def wheelchair():
    n = "Lobby_Wheelchair"
    begin(n)
    ax, ay, az = AXLE
    big = [turned([(.97, -.1), (1.12, -.13), (1.35, -.09), (1.35, .09), (1.12, .13), (.97, .1), (.97, -.1)], 26, ["white", TIRE, TIRE, TIRE, "white", "white"]),
           *spokes(.15, 1.0, .13, .1, 7, DARKSTEEL), turned([(.24, -.14), (.32, .06), (.2, .19), (0, .23)], 10, [STEEL, STEEL, "yellow"])]
    ring = tube([(0, sin(a) * 1.03, cos(a) * 1.03) for a in (2 * math.pi * i / 26 for i in range(26))], .13, STEEL, 4, 1, closed=True)
    big += [move(ring, (.23, 0, 0))]
    big += [tube([(.08, sin(a) * 1.05, cos(a) * 1.05), (.23, sin(a) * 1.03, cos(a) * 1.03)], .1, STEEL, 3, 1, caps=False) for a in (rad(20 + 180 * i) for i in range(2))]
    for o in big:
        move(o, (ax, ay, az))
    x = 1.05
    small = [move(turned([(0, -.16), (.17, -.16), (.35, -.12), (.35, .12), (.17, .16), (0, .16)], 14, ["yellow", TIRE, TIRE, TIRE, "yellow"]), (x, -1.5, .35))]
    fork = tube([(x + .24, -1.52, .3), (x + .24, -1.4, .78), (x - .24, -1.4, .78), (x - .24, -1.52, .3)], .15, STEEL, 4, 1)
    small += [fork, cyl(.24, .5, (x, -1.36, 1.02), DARKSTEEL, 8)]
    side = [tube([(1.2, 1.6, 4.24), (1.2, 1.32, 4.2), (1.2, 1.17, 3.95), (1.2, .92, 1.45)], .2, STEEL, 8, 1),
            lathe([(0, -.42), (.11, -.4), (.17, -.33), (.15, -.1), (.17, .1), (.16, .36), (.12, .4), (0, .4)], (1.2, 1.74, 4.24), "charcoal", 12, (90, 0, 0), 60),
            tube([(1.2, .98, 1.42), (1.2, -1.0, 1.42), (1.1, -1.32, 1.22), (.68, -1.85, .5)], .2, STEEL, 8, 1),
            tube([(1.25, -.95, 1.42), (1.25, -.9, 2.6), (1.25, -.7, 2.82), (1.25, 1.0, 2.82)], .18, STEEL, 8, 1)]
    plates = [soften(rbox((.98, .92, .16), (.6, -2.03, .47), "charcoal", .05, 1, (8, 0, 0)), 60), plate([(-.36, -.05), (.36, -.05), (.36, .05), (-.36, .05)], .06, (.6, -2.2, .53), "yellow", 0, rot=(-82, 0, 0))]
    main = both([big, small, side, plates])
    main += [tube([(-1.45, .3, 1.35), (1.45, .3, 1.35)], .2, DARKSTEEL, 8, 1), tube([(-1.15, -.6, 1.4), (1.15, .5, 1.15)], .15, DARKSTEEL, 3, 1), tube([(1.15, -.6, 1.4), (-1.15, .5, 1.15)], .15, DARKSTEEL, 3, 1)]
    pads = [rbox((2.2, 2.0, .42), (0, 0, 1.69), "white", .15, 2), rbox((2.2, .36, 1.9), (0, 1.0, 3.05), "white", .16, 2, (-5, 0, 0))]
    pads += both(soften(rbox((.42, 1.75, .28), (1.27, .02, 2.95), "white", .09, 1), 70))
    pocket = rbox((1.5, .22, 1.0), (0, 1.25, 2.72), mix("white", "#000000", .14), .09, 1, (-5, 0, 0))
    pads.append(soften(pocket, 60))
    main += [heart(.92, .1, (0, 1.4, 2.72), "heart", (5, 0, 180), 18, .04, .03)]
    seam = mix("white", "#000000", .22)
    for k in (-.37, .37):  # stitched channels: flat strips just above the cloth
        pads.append(move(sheet_strip(.055, 1.55, seam), (k, .82 - .012, 3.02), (-5, 0, 0)))
        pads.append(move(sheet_strip(.055, 1.55, seam), (k, 0, SEAT_TOP + .012), (-90, 0, 0)))
    cull([main, pads], keep=.07)
    report(big=big, small=small, side=side, plates=plates, main=main, pads=pads)
    join(n, main)
    join(n + "_Pads", pads, tint="blue")
    return finish(n)


# ---------------------------------------------------------------- helicopter

ROTOR = (0, 0, 7.7)  # rotorCenter of build/rs/vehicles.mjs
TAIL = (0, 8.35, 5.35)  # middle of the ring around the tail rotor
#      y     z    half width, up, down
HULL = [(-4.3, 3.15, 0, 0, 0), (-4.18, 3.17, .75, .68, .56), (-3.86, 3.21, 1.35, 1.25, 1.02), (-3.36, 3.3, 1.86, 1.84, 1.45), (-2.7, 3.42, 2.25, 2.35, 1.8), (-1.4, 3.6, 2.56, 2.72, 2.15),
        (.2, 3.7, 2.66, 2.72, 2.28), (1.8, 3.82, 2.45, 2.42, 2.15), (3.1, 4.05, 1.9, 1.95, 1.75), (4.2, 4.35, 1.28, 1.38, 1.25), (4.95, 4.58, .97, 1.06, .97), (5.4, 4.7, .84, .92, .85),
        (6.6, 5.0, .62, .68, .64), (7.4, 5.18, .54, .6, .56)]
LOW = 14  # degrees below the middle where the green belly starts


def hull(steps=1, sides=20):
    """Egg that flows out into the tail boom. Two vertices per side lie on the color line."""
    rows = [Vector(k) for k in HULL] if steps == 1 else spline(HULL, steps)
    up = [-LOW + (180 + 2 * LOW) * i / (sides * 6 // 10) for i in range(sides * 6 // 10 + 1)]
    n = sides - len(up)
    ang = up + [180 + LOW + (180 - 2 * LOW) * (i + 1) / (n + 1) for i in range(n)]
    rings = []
    bm = bmesh.new()
    for y, z, w, hi, lo in rows:
        if w <= 1e-6:
            rings.append([bm.verts.new((0, y, z))])
        else:
            rings.append([bm.verts.new((w * cos(rad(a)), y, z + (hi if sin(rad(a)) > 0 else lo) * sin(rad(a)))) for a in ang])
    for a, b in zip(rings, rings[1:]):
        ring_yellow = 100 if abs(rows[rings.index(b)][0] - 5.4) < 1e-4 else 0
        for i in range(sides):
            j = (i + 1) % sides
            q = [a[i % len(a)], a[j % len(a)], b[j], b[i]]
            f = bm.faces.new([v for k, v in enumerate(q) if v not in q[:k]])
            f.material_index = i + ring_yellow
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
    o = _obj(bm, "white", angle=100)
    by_face(o, lambda p: "yellow" if p.material_index >= 100 else "white" if p.material_index < len(up) - 1 else "tealmid")
    for p in o.data.polygons:
        p.material_index = 0
    return o


def panel(put, nu, nv, lift, color, rim=-.03):
    """Grid laid on a surface: put(u, v) -> (position, normal), with sloping edges all around."""
    us = [0] + [i / nu for i in range(nu + 1)] + [1]
    vs = [0] + [i / nv for i in range(nv + 1)] + [1]
    bm = bmesh.new()
    grid = []
    for i, u in enumerate(us):
        row = []
        for j, v in enumerate(vs):
            edge = i in (0, nu + 2) or j in (0, nv + 2)
            d = .012
            p, n = put(u if edge else min(max(u, d), 1 - d), v if edge else min(max(v, d), 1 - d))
            row.append(bm.verts.new(p + n * (rim if edge else lift)))
        grid.append(row)
    for i in range(nu + 2):
        for j in range(nv + 2):
            if (i in (0, nu + 1)) and (j in (0, nv + 1)):
                continue
            bm.faces.new((grid[i][j], grid[i + 1][j], grid[i + 1][j + 1], grid[i][j + 1]))
    for i, j, a, b in ((0, 0, 1, 1), (nu + 2, 0, nu + 1, 1), (0, nv + 2, 1, nv + 1), (nu + 2, nv + 2, nu + 1, nv + 1)):  # cut corners
        bm.faces.new((grid[a][b], grid[a][j], grid[i][b]))
    bmesh.ops.delete(bm, geom=[v for v in bm.verts if not v.link_faces], context="VERTS")
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
    o = _obj(bm, color, angle=60)
    mid = o.data.polygons[len(o.data.polygons) // 2]
    if mid.normal.dot(put(.5, .5)[1]) < 0:
        o.data.flip_normals()
    return soften(o, 60)


def helicopter():
    n = "Lobby_Helicopter"
    begin(n)
    body = hull()
    fine = hull(5, 60)
    skin = Skin(fine)
    bpy.data.objects.remove(fine)

    def around(az, el, c=Vector((0, -1.0, 3.35))):
        d = Vector((sin(rad(az)) * cos(rad(el)), -cos(rad(az)) * cos(rad(el)), sin(rad(el))))
        return skin.tree.ray_cast(c + d * 9, -d)[0], d

    def side(y, z, s):
        p = skin.tree.ray_cast(Vector((s * 6, y, z)), Vector((-s, 0, 0)))[0]
        return (p or Vector((0, y, z))), Vector((s, 0, 0))

    def low(az):
        return 8 + 5 * cos(rad(az * 2.2))

    def high(az):
        return 63 - 14 * (az / 78) ** 2
    parts = [body]
    frame = panel(lambda u, v: around((u * 2 - 1) * 82, low((u * 2 - 1) * 82) - 3.5 + (high((u * 2 - 1) * 82) + 7 - low((u * 2 - 1) * 82)) * v), 12, 4, .07, "tealmid", -.14)
    glass = panel(lambda u, v: around((u * 2 - 1) * 77, low((u * 2 - 1) * 77) + (high((u * 2 - 1) * 77) - low((u * 2 - 1) * 77)) * v), 12, 4, .13, "glass", .05)
    ribs = []
    for az in (-38, 0, 38):
        pts = [around(az, low(az) - 1 + (high(az) + 2 - low(az)) * i / 5) for i in range(6)]
        ribs.append(ribbon([p + d * .07 for p, d in pts], [d for _, d in pts], .24, "white", .14))
    parts += [frame, glass, ribs]
    # shine on the glass
    for az, w in ((13, 5), (21, 2.5)):
        bm = bmesh.new()
        a = [bm.verts.new((lambda q: q[0] + q[1] * .15)(around(az + t * 9 + k * w, 24 + t * 24))) for k, t in ((0, 0), (1, 0), (1, .5), (1, 1), (0, 1), (0, .5))]
        bm.faces.new((a[0], a[1], a[2], a[5]))
        bm.faces.new((a[5], a[2], a[3], a[4]))
        parts.append(_obj(bm, "white"))
    # friendly nose: two landing lights as eyes, a smile below
    for s in (-1, 1):
        f = skin.spot((s * 1.02, -2, 2.95), (0, -1, 0))
        lamp = by_face(lathe([(.46, -.25), (.46, .1), (.36, .17), (.34, .1), (.2, .2), (0, .23)], color="cream", sides=12, angle=50), lambda p: "steeldark" if math.hypot(p.center.x, p.center.y) > .33 else "cream")
        parts += [aim(lamp, f[0], f[1] * .5 + Vector((0, -.6, 0))), ball((.13, .08, .13), f[0] + Vector((-.1, -.27, .12)), "white", 6, 4)]
    f = skin.spot((0, -2, 2.72), (0, -1, 0))
    parts += [line(skin, f, [(-.5, .18), (-.3, .0), (0, -.08), (.3, .0), (.5, .18)], .17, "white", .07, 2, .6)]
    # sliding doors
    for s in (-1, 1):
        box = lambda y0, y1, z0, z1: (lambda u, v: side(y0 + (y1 - y0) * u, z0 + (z1 - z0) * v, s))  # noqa: E731
        parts += [panel(box(-.55, 2.05, 2.05, 5.42), 4, 6, .08, "mint", -.14), panel(box(-.25, 1.75, 3.95, 5.2), 3, 2, .13, "tealmid", .05),
                  panel(box(-.13, 1.63, 4.05, 5.1), 3, 2, .18, "glass", .1)]
        p, _ = side(.75, 3.05, s)
        parts.append(heart(1.25, .24, p + Vector((s * .1, 0, 0)), "heart", (15, 0, 90 * s), 18, .06, .05))
        p, _ = side(-.2, 3.55, s)
        parts.append(tube([p + Vector((s * .02, -.05, 0)), p + Vector((s * .24, .02, 0)), p + Vector((s * .24, .5, 0)), p + Vector((s * .02, .57, 0))], .15, "yellow", 4, 1, caps=False))
        rail = [side(y, 5.55, s)[0] + Vector((s * .05, 0, .02)) for y in (-.5, .8, 2.1, 3.0)]
        parts.append(tube(rail, .14, "steeldark", 4, 1))
        # skid, step, legs
        parts += [tube([(s * 2.4, -3.75, .95), (s * 2.4, -3.45, .45), (s * 2.4, -3.0, .22), (s * 2.4, 3.1, .22), (s * 2.4, 3.3, .3)], .4, "steeldark", 7, 1),
                  soften(rbox((.8, 3.2, .18), (s * 2.35, .3, .98), "yellow", .06, 1), 60)]
        parts += [tube([(s * 2.4, y, .2), (s * 2.25, y * .97, 1.0), (s * 1.2, y * .9, 1.95)], .3, "steel", 6, 1, caps=False) for y in (-1.7, 1.9)]
    # stripe along the color line
    # engine house
    top = ball((2.9, 5.6, 2.0), (0, .75, 6.05), "tealmid", 14, 8)
    parts += [top, soften(rbox((1.9, 1.6, .74), (0, -1.05, 6.42), "tealmid", .2, 1), 60), soften(rbox((1.5, .1, .46), (0, -1.86, 6.42), "charcoal", .03, 0), 60)]
    parts += [tube([(-.66, -1.92, z), (.66, -1.92, z)], .09, "steel", 4, 1) for z in (6.34, 6.51)]
    for s in (-1, 1):
        ex = by_face(lathe([(.36, -.8), (.42, .55), (.42, .75), (.3, .75), (.26, .4), (0, .4)], color="steeldark", sides=9, angle=50), lambda p: "charcoal" if p.center.z > .3 and math.hypot(p.center.x, p.center.y) < .33 else "steeldark")
        parts.append(aim(ex, Vector((s * .75, 2.9, 6.35)), (s * .45, 1, .35)))
    parts += [lathe([(.75, 6.75), (.42, 7.05), (.3, 7.45), (0, 7.45)], (0, 0, 0), "steeldark", 10)]
    # tail: ring, fin, stabilizer
    tx, ty, tz = TAIL
    duct = move(lathe([(1.02, -.24), (1.3, -.28), (1.46, -.14), (1.46, .14), (1.3, .28), (1.02, .24), (1.02, -.24)], color="tealmid", sides=18, angle=60), TAIL, (0, 90, 0))
    fin = plate([(-.78, .95), (.7, .95), (1.55, 2.5), (.75, 2.5)], .32, color="tealmid", r=.1, rot=(0, 0, 90))
    move(fin, TAIL)
    parts += [duct, fin]
    parts += [move(heart(.72, .06, color="white", rot=(0, 0, 90 * s), n=14, r=.02), (s * .18, ty + .72, tz + 1.86)) for s in (-1, 1)]
    parts += [tube([(0, ty + a, tz), (0, ty + b, tz)], .16, "steeldark", 4, 1, caps=False, rot=(0, 0, 0)) for a, b in ((-1.05, -.2), (.2, 1.05))]
    parts += [soften(rbox((4.4, 1.0, .2), (0, 6.35, 5.02), "tealmid", .08, 1), 60)]
    parts += both(soften(rbox((.2, 1.35, 1.25), (2.2, 6.45, 5.12), "yellow", .08, 1), 60))
    parts += [ball(.42, (0, ty + 1.05, tz + 2.6), "amber", 8, 6)]
    cull(parts, keep=.05)
    report(body=body, frame=frame, glass=glass, ribs=ribs, engine=top, total=parts)
    # main rotor: five blades (never four)
    rot = [lathe([(.5, -.3), (.62, -.12), (.62, .06), (.34, .16), (.3, .42), (0, .52)], color="yellow", sides=10, angle=50)]
    by_face(rot[0], lambda p: "yellow" if p.center.z < .1 else "white")
    for i in range(5):
        a = 72 * i
        blade = []
        for r0, r1, col in ((.4, 5.2, "charcoal"), (5.2, 5.75, "yellow"), (5.75, 6.1, "charcoal"), (6.1, 6.65, "yellow")):
            bm = bmesh.new()
            z = lambda r: -.32 * (r / 6.65) ** 2  # noqa: E731
            w = lambda r: .26 if r < .5 else .42  # noqa: E731
            vs = [[bm.verts.new((x, -r, z(r) + h + x * .12)) for x, h in ((-w(r), -.07), (w(r), -.07), (w(r), .07), (-w(r), .07))] for r in ([r0, 1.2, 3.2, r1] if r0 < 1 else [r0, r1])]
            for p, q in zip(vs, vs[1:]):
                for k in range(4):
                    bm.faces.new((p[k], p[(k + 1) % 4], q[(k + 1) % 4], q[k]))
            if r1 > 6.5:
                bm.faces.new(vs[-1])
            bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
            o = _obj(bm, col, angle=30)
            o.data.update()
            blade.append(o)
        rot += [move(o, rot=(0, 0, a)) for o in blade]
    tail = [turned([(.24, -.2), (.3, -.05), (.26, .16), (0, .22)], 8, ["yellow"] * 3), turned([(0, -.2), (.24, -.2)], 8, ["yellow"])]
    for i in range(7):
        tail.append(move(soften(plate([(-.1, .15), (.1, .15), (.17, .95), (-.17, .95)], .06, color="white" if i % 7 == 0 else "charcoal", r=0, rot=(0, 0, 90)), 30), rot=(360 * i / 7, 0, 0)))
    for o in rot:
        move(o, ROTOR)
    for o in tail:
        move(o, TAIL)
    report(rotor=rot, tail=tail)
    join(n, parts)
    join(n + "_Rotor", rot, pivot=ROTOR)
    join(n + "_TailRotor", tail, pivot=TAIL)
    return finish(n)


# ---------------------------------------------------------------- teddy

def limb(points, sides, color="white"):
    """Plush arm or leg: a soft pipe with a round end."""
    o = horn(points, sides, color, 1, tip=False)
    return soften(o, 100)


def teddy():
    n = "Lobby_Teddy"
    begin(n)
    shade = mix("white", "#000000", .2)
    head = ball((1.8, 1.55, 1.52), (0, 0, 0), "white", 20, 12)
    bend(head, lambda v: (v.x * (1 + .1 * math.exp(-((v.z + .22) / .3) ** 2)), v.y, v.z * (.94 if v.z < 0 else 1)))
    move(head, (0, -.02, 2.02))
    body = ball((1.62, 1.4, 1.62), (0, 0, 0), "white", 14, 8)
    bend(body, lambda v: (v.x * (1 - .16 * v.z), v.y * (1 - .16 * v.z), v.z))
    move(body, (0, .12, .74))
    for v in body.data.vertices:
        v.co.z = max(v.co.z, .01)
    arms, legs = [], []
    for s in (-1, 1):
        arms.append(limb([(s * .34, .1, 1.36, .4), (s * .84, -.1, 1.08, .5), (s * .98, -.4, .8, .47), (s * .94, -.62, .66, .4), (s * .91, -.72, .6, .2), (s * .905, -.735, .59, .02)], 9))
        legs.append(limb([(s * .38, -.1, .36, .62), (s * .58, -.62, .36, .6), (s * .66, -.92, .4, .7), (s * .68, -1.06, .425, .5), (s * .692, -1.095, .43, .02)], 9))
        for v in legs[-1].data.vertices:
            v.co.z = max(v.co.z, .01)
    ears, inner = [], []
    for s in (-1, 1):
        e = lathe([(0, -.14), (.3, -.1), (.36, .02), (.3, .12), (.21, .1), (0, .05)], color="white", sides=16, angle=100)
        by_face(e, lambda p: "bearlight" if p.center.z > .04 and math.hypot(p.center.x, p.center.y) < .22 else "white")
        way = Vector((s * .22, -1, .16))
        aim(e, Vector((s * .7, .02, 2.62)), way)
        ears.append(e)
    # inner ears belong to the fixed colors: cut them out of the ear
    for e in ears:
        i = copy(e)
        for o, want in ((e, False), (i, True)):
            bm = bmesh.new()
            bm.from_mesh(o.data)
            col = bm.loops.layers.color["Col"]
            goal = rgb("bearlight")
            gone = [f for f in bm.faces if (abs(f.loops[0][col][2] - 1) > .02) != want]
            bmesh.ops.delete(bm, geom=gone, context="FACES")
            bm.to_mesh(o.data)
            bm.free()
        inner.append(i)
    hs, bs = Skin(head), Skin(body)
    mid = Vector((0, -.02, 2.02))  # the middle seam follows the edges of the head
    ring = [(math.degrees(math.atan2(-(v.co.y - mid.y), v.co.z - mid.z)), v.co.copy()) for v in head.data.vertices if abs(v.co.x) < 1e-4]
    crown = [p for a, p in sorted(ring, key=lambda q: -q[0]) if -130 < a < 62]
    seams = [ribbon(crown, [(p - mid).normalized() for p in crown], .07, shade, .022), ball((.42, .36, .4), (0, .8, .42), "white", 7, 5)]
    # fixed colors
    muzzle = ball((.98, .62, .7), (0, -.7, 1.8), "bearlight", 12, 7)
    ms = Skin(muzzle)
    nose = ball((.36, .2, .24), (0, -1.0, 1.98), "line", 8, 5)
    f = ms.spot((0, -.4, 1.72), (0, -1, 0))
    mouth = [line(ms, f, [(0, .1), (0, -.04)], .055, lift=.025, steps=1, taper=1),
             line(ms, f, [(-.2, .02), (-.11, -.075), (0, -.03), (.11, -.075), (.2, .02)], .06, lift=.03, steps=2, taper=.6)]
    eyes = []
    for s in (-1, 1):
        f = hs.spot((s * .4, 0, 2.2), (0, -1, 0))
        eyes += [patch(hs, f, oval(.25, .3, 12), "line", .09, .0, ((.75, .8),)), patch(hs, f, oval(.095, .11, 6, at=(.04, .065)), "white", .115, .08, ()),
                 patch(hs, f, oval(.22, .13, 9, at=(s * .19, -.25)), "blush", .03, .008, ())]
    f = bs.spot((0, 0, .78), (0, -1, .1))
    belly = [patch(bs, f, oval(.92, .98, 14), "bearlight", .05, .0, ((.88, .9),))]
    stitch = []
    for i in range(10):
        a = 2 * math.pi * i / 10
        stitch.append(line(bs, f, [(cos(a) * r, sin(a) * r * 1.06) for r in (.4, .53)], .035, "wood", .066, 1, 1, rim=.05))
    pads = []
    for s, leg in zip((-1, 1), legs):
        ls = Skin(leg)
        f = ls.spot((s * .66, -.7, .41), (s * .05, -1, .03))
        pads.append(patch(ls, f, oval(.32, .26, 10, at=(0, -.07)), "blush", .045, .01, ()))
        pads += [patch(ls, f, oval(.11, .12, 6, at=(x, y)), "blush", .045, .01, ()) for x, y in ((-.15, .11), (0, .17), (.15, .11))]
    bow = [move(ball((.5, .2, .36), (0, 0, 0), "tealmid", 7, 5), (s * .25, -.6, 1.31), (0, s * -14, 0)) for s in (-1, 1)]
    for o, s in zip(bow, (-1, 1)):
        bend(o, lambda v: (v.x, v.y, 1.33 + (v.z - 1.33) * (.35 + 1.6 * min(1, abs(v.x) / .42))))
    bow.append(ball((.2, .24, .22), (0, -.66, 1.3), "yellow", 6, 4))
    # sticking plaster on the forehead
    f = hs.spot((-.36, 0, 2.3), (-.1, -1, .42))
    t = [(x * cos(rad(24)) - y * sin(rad(24)), x * sin(rad(24)) + y * cos(rad(24))) for x, y in oval(.46, .19, 12, 5)]
    q = [(x * cos(rad(24)) - y * sin(rad(24)), x * sin(rad(24)) + y * cos(rad(24))) for x, y in oval(.16, .13, 8, 5)]
    plaster = [patch(hs, f, t, "cream", .065, .02, ()), patch(hs, f, q, "heart", .085, .055, ())]
    fur = [head, body, arms, legs, ears, seams]
    extra = [muzzle, inner, nose, mouth, eyes, belly, stitch, pads, bow, plaster]
    cull([fur, extra], keep=.05)
    report(head=head, body=body, arms=arms, legs=legs, ears=ears, muzzle=muzzle, face=[nose, mouth, eyes], belly=belly, stitch=stitch, pads=pads, bow=bow, plaster=plaster, fur=fur, extra=extra)
    join(n, fur, tint="wood")
    join(n + "_Details", extra)
    return finish(n)


BUILD = dict(Lobby_HeartMascot=mascot, Lobby_Wheelchair=wheelchair, Lobby_Helicopter=helicopter, Lobby_Teddy=teddy)

if __name__ == "__main__":
    want = (sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []) or list(BUILD)
    for key in want:
        BUILD[key]()
