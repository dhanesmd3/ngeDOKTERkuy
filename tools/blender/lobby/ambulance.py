"""The hospital ambulance: a chunky toy van. Lobby_Ambulance (walk-in, open at the back) and Lobby_AmbulanceSmall (closed, far away).

Front = -Y, rear doors at +Y, the vehicle's left = +X. The numbers that players touch come from build/rs/vehicles.mjs and must stay:
floor z 1.4, step z .7 (y 7.1..8.2), side walls x 3.3..3.6, doorway 6.2 wide up to z 7.35, seats at (2.45, .6) and (2.45, 4.6) z 3.1.
"""
import math
import sys
from pathlib import Path

import bmesh
import bpy
from mathutils import Vector
from mathutils.bvhtree import BVHTree

sys.path.insert(0, str(Path(__file__).resolve().parent))
from kit import *  # noqa: E402,F403
from kit import _obj  # noqa: E402

AXLES = (-5.45, 4.4)
R = 1.3  # wheel radius
WELL = 1.5  # radius of the wheel opening
BACK = 7.12  # rear face of the body
BAND = (2.95, 3.55, 4.15)  # checker band: lower edge, middle, upper edge
WALL = 3.6  # outside of the body
HINGE = (3.35, 7.3)
TIRE = "#2B3336"
SMALLEST = [0]  # round edges below this radius stay square; the far-away version sets it to .2
LINE = mix("steeldark", "charcoal", .35)


# ---------------------------------------------------------------- helpers

def tube_skin(loops, angle=40):
    """Closed solid from equal, closed loops of points; ends capped. White, paint it afterwards."""
    bm = bmesh.new()
    rings = [[bm.verts.new(p) for p in loop] for loop in loops]
    n = len(rings[0])
    for a, b in zip(rings, rings[1:]):
        for i in range(n):
            bm.faces.new((a[i], a[(i + 1) % n], b[(i + 1) % n], b[i]))
    bm.faces.new(rings[0][::-1])
    bm.faces.new(rings[-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
    return _obj(bm, "white", angle=angle)


def box(size, at=(0, 0, 0), color="white", r=.1, rot=(0, 0, 0), **more):
    """rbox with one bevel step and smooth shading: looks round for 44 triangles."""
    return soften(rbox(size, at, color, r if r >= SMALLEST[0] else 0, 1, rot, **more), 60)


RIGHT, LEFT, BEHIND = (0, 0, 90), (0, 0, -90), (0, 0, 180)  # turns something that faces -Y


def chip(w, h, d, at=(0, 0, 0), color="white", rot=(0, 0, 0), r=.04):
    """Flat block facing -Y with a round front rim, for doors, handles and lamps on a wall: 18 triangles."""
    r = r if r >= SMALLEST[0] else 0
    return soften(plate([(-w / 2, -h / 2), (w / 2, -h / 2), (w / 2, h / 2), (-w / 2, h / 2)], d, at, color, r, 1, rot), 60)


def eyes(lite):
    """Places a camera can be: rings around the vehicle, and for the walk-in version the aisle inside."""
    out = [Vector((math.sin(a) * d, math.cos(a) * d, z)) for d, z in ((11, 1.6), (15, 5), (22, 11), (16, 22)) for a in (math.radians(18 * i + 5) for i in range(20))]
    out += [Vector((0, 0, 40))]
    if not lite:
        out += [Vector((x, y, z)) for x in (-.4, 1.2) for y in (-.6, 1.5, 3.8, 6) for z in (3.4, 5.6, 7)]
    return out


def cull(groups, cameras, blockers=None):
    """Deletes every face no camera can see. Saves about half: undersides, backs of trims, parts inside other parts."""
    def tree(objs):
        verts, polys = [], []
        for o in objs:
            n = len(verts)
            verts += [v.co.copy() for v in o.data.vertices]
            polys += [[n + i for i in p.vertices] for p in o.data.polygons]
        return BVHTree.FromPolygons(verts, polys)
    objs = flat(groups)
    bvh = tree(objs + flat(blockers or []))
    last = 0
    for o in objs:
        hidden = set()
        for p in o.data.polygons:
            corners = [o.data.vertices[i].co for i in p.vertices]
            edge = [c for a, b in zip(corners, corners[1:] + corners[:1]) for c in (a, a.lerp(b, .25), a.lerp(b, .5), a.lerp(b, .75))]
            spots = [p.center] + [p.center.lerp(c, t) for t in (.97, .6) for c in edge]
            seen = False
            for spot in spots:
                start = spot + p.normal * .012
                for k in range(len(cameras)):
                    k = (k + last) % len(cameras)
                    way = cameras[k] - start
                    if way.dot(p.normal) > .02 * way.length and bvh.ray_cast(start, way.normalized(), way.length)[0] is None:
                        seen, last = True, k
                        break
                if seen:
                    break
            if not seen:
                hidden.add(p.index)
        if hidden:
            bm = bmesh.new()
            bm.from_mesh(o.data)
            bm.faces.ensure_lookup_table()
            bmesh.ops.delete(bm, geom=[bm.faces[i] for i in hidden], context="FACES")
            bm.to_mesh(o.data)
            bm.free()
    for o in [o for o in objs if not o.data.polygons]:
        bpy.data.objects.remove(o)


def alive(objs):
    out = []
    for o in flat(objs):
        try:
            o.name
            out.append(o)
        except ReferenceError:
            pass
    return out


def rounded(points, r, seg=3):
    """2D outline with round corners. r = one radius or one per corner."""
    n = len(points)
    out = []
    for i, p in enumerate(points):
        p = Vector(p)
        a, b = Vector(points[i - 1]) - p, Vector(points[(i + 1) % n]) - p
        k = r[i] if isinstance(r, (list, tuple)) else r
        if k < .01:
            out.append(tuple(p))
            continue
        half = a.angle(b) / 2
        reach = min(k / math.tan(half), a.length * .49, b.length * .49)
        s, e = p + a.normalized() * reach, p + b.normalized() * reach
        for j in range(seg + 1):  # quadratic curve through the corner, close enough to an arc
            t = j / seg
            w = .5 + .5 * math.sin(half)
            q = s * (1 - t) ** 2 + p * 2 * t * (1 - t) * w + e * t * t
            q /= (1 - t) ** 2 + 2 * t * (1 - t) * w + t * t
            out.append(tuple(q))
    return out


def rect(w, h, r, seg=3, at=(0, 0)):
    x, z = at
    return rounded([(x - w / 2, z - h / 2), (x + w / 2, z - h / 2), (x + w / 2, z + h / 2), (x - w / 2, z + h / 2)], r, seg)


def side(o):
    """Turns a plate that faces -Y so that it faces +X (its x becomes y)."""
    return move(o, rot=(0, 0, 90))


def strips(columns, fn, depth, color, b=.05):
    """Curved panel out of upright strips, so it bends around x without dents. columns = [(x, low, high), ...],
    fn(x, z, d) -> point on the body, d outside it. b = round rim."""
    x0, x1 = columns[0][0], columns[-1][0]
    mid = (x0 + x1) / 2
    k = 1 - 2 * b / (x1 - x0)
    small = [(mid + (x - mid) * k, lo + b, hi - b) for x, lo, hi in columns]
    bm = bmesh.new()
    rings = []
    for cols, d in ((columns, -.04), (columns, depth - b), (small, depth)):
        rings.append([bm.verts.new(fn(x, lo, d)) for x, lo, hi in cols] + [bm.verts.new(fn(x, hi, d)) for x, lo, hi in reversed(cols)])
    n = len(rings[0])
    for a, c in zip(rings, rings[1:]):
        for i in range(n):
            bm.faces.new((a[i], a[(i + 1) % n], c[(i + 1) % n], c[i]))
    top = rings[-1]
    for i in range(len(columns) - 1):
        bm.faces.new((top[i], top[i + 1], top[n - 2 - i], top[n - 1 - i]))
    return _obj(bm, color, angle=50)


def round_columns(w, h, z, r, inner=5, seg=3, bow=0, taper=0):
    """Columns of a round rectangle around x=0. bow lifts the ends (a smile), taper narrows the top."""
    xs = [(-w / 2 + r - r * math.cos(a), r - r * math.sin(a)) for a in (math.pi / 2 * i / seg for i in range(seg + 1))]
    xs += [(-w / 2 + r + (w - 2 * r) * i / (inner + 1), 0) for i in range(1, inner + 1)]
    xs += [(-x, c) for x, c in reversed(xs[:seg + 1])]
    return [(x, z - h / 2 + c + bow * (2 * x / w) ** 2, z + h / 2 - c + bow * (2 * x / w) ** 2) for x, c in xs]


# ---------------------------------------------------------------- body

def body(lite):
    """Hollow box body with a high round roof, open at the back. Walls x 3.3..3.6, floor z 1.4."""
    n = 2 if lite else 5

    def shell(y, inset):
        half = [(3.3, 1.08), (WALL, 1.36), (WALL, 7.1)]
        half += [(2.4 + 1.2 * math.cos(a), 7.1 + .95 * math.sin(a)) for a in (math.pi / 2 * i / n for i in range(1, n + 1))] + [(0, 8.14)]
        half = [(x * (1 - inset / WALL), 4.65 + (z - 4.65) * (1 - inset / 3.55)) for x, z in half]
        return [(x, y, z) for x, z in half] + [(-x, y, z) for x, z in reversed(half[:-1])]

    def room(y, w, top):
        half = [(w, 1.4), (w, 4.35), (w, top - .95)]
        half += [(w - .8 + .8 * math.cos(a), top - .95 + .9 * math.sin(a)) for a in (math.pi / 6 * i for i in range(1, 4))]
        return [(x, y, z) for x, z in half] + [(-x, y, z) for x, z in reversed(half)]
    o = tube_skin([shell(*k) for k in ((-2.5, .34), (-2.38, .1), (-2.15, 0), (BACK - .1, 0), (BACK, .09))])
    if not lite:
        cut(o, tube_skin([room(-2.1, 3.3, 7.55), room(6.8, 3.3, 7.55), room(6.9, 3.1, 7.35), room(7.6, 3.1, 7.35)]))
    for s in (-1, 1):
        cut(o, cyl(2 * WELL, 1, (s * (3.32 + .5), AXLES[1], R), "charcoal", 10 if lite else 16, rot=(0, 90, 0)))

    def color(c, n):
        x, y, z = abs(c.x), c.y, c.z
        if not lite and x < 3.305 and -2.12 < y < BACK - .001 and 1.39 < z < 7.56 and (y < 6.95 or abs(n.y) < .7):
            return "tealmid" if y > 6.78 else "#CFE3DF" if n.z > .9 else mix("white", "mint", .75) if z < 4.35 and abs(n.y) < .9 else "white"
        if math.hypot(y - AXLES[1], z - R) < WELL + .02 and 3.3 < x < WALL - .01 and z < 2.85:
            return "charcoal"
        return "tealmid" if y > BACK - .09 else "steel" if z < 1.35 else "white"
    soften(o, 38)
    return paint(o, color)


def checks(y0, y1, n, x0, x1, first=0):
    """Checker band on the +X side from y0 to y1; x0 and x1 = the wall at its lower and upper edge."""
    bm = bmesh.new()
    lift = .06
    rows = [(BAND[0] - .03, x0 - .02), (BAND[0], x0 + lift), (BAND[1], (x0 + x1) / 2 + lift), (BAND[2], x1 + lift), (BAND[2] + .03, x1 - .02)]
    grid = [[bm.verts.new((x, y0 + (y1 - y0) * i / n, z)) for z, x in rows] for i in range(n + 1)]
    for i in range(n):
        for k in range(1, 3):
            bm.faces.new((grid[i][k], grid[i + 1][k], grid[i + 1][k + 1], grid[i][k + 1]))
    bm.faces.new([g[1] for g in grid[::-1]] + [grid[0][0], grid[-1][0]])
    bm.faces.new([g[3] for g in grid] + [grid[-1][4], grid[0][4]])
    bm.faces.new(grid[-1][::-1])
    bm.faces.new(grid[0])
    size = (y1 - y0) / n
    return _obj(bm, lambda c, no: "yellow" if no.x > .8 and (int((c.y - y0) / size) + first + (c.z > BAND[1])) % 2 else "tealmid", angle=30)


# ---------------------------------------------------------------- cab

LEVELS = [  # z, front y, half width: nose, short bonnet, windscreen, roof
    (.95, -7.1, 3.2), (1.14, -7.32, 3.36), (2.95, -7.42, 3.4), (4.12, -7.14, 3.38), (4.4, -6.74, 3.35), (4.55, -6.25, 3.33),
    (4.67, -5.72, 3.31), (4.87, -5.5, 3.29), (6.86, -4.32, 3.12), (7.1, -4.02, 3.0), (7.28, -3.5, 2.74), (7.36, -2.9, 2.3)]
POWER = 4
LEAN = math.degrees(math.atan2(3.29 - 3.12, 6.86 - 4.87))  # the cab leans in above the band


def level(z):
    for a, b in zip(LEVELS, LEVELS[1:]):
        if z <= b[0]:
            t = max(0, (z - a[0]) / (b[0] - a[0]))
            return a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t
    return LEVELS[-1][1:]


def nose_length(front):
    return min(1.6, -2.45 - front)


def front(x, z, d=0):
    """Point on the front of the cab, d outside it (measured along -Y and, on the windscreen, also up)."""
    y, w = level(z)
    n = nose_length(y)
    y = y + n - n * (1 - min(1, abs(x) / w) ** POWER) ** (1 / POWER)
    slope = (level(z + .1)[0] - level(z - .1)[0]) / .2  # how fast the surface leans back
    up = max(0, slope) / math.hypot(1, slope)
    return Vector((x, y - d * math.sqrt(1 - up * up), z + d * up))


def cab(lite):
    angles = [0, 22, 45, 66, 90] if lite else [0, 10, 25, 43, 63, 90]
    loops = []
    for z, y, w in [k for i, k in enumerate(LEVELS) if not (lite and i in (0, 5, 9))]:
        n = nose_length(y)
        half = [(w, -2.2)]
        half += [(w * math.cos(math.radians(a)) ** (2 / POWER) if a < 90 else 0, y + n - n * math.sin(math.radians(a)) ** (2 / POWER)) for a in angles]
        loops.append([(x, y_, z) for x, y_ in half] + [(-x, y_, z) for x, y_ in reversed(half[:-1])])
    o = tube_skin(loops, 45)
    for s in (-1, 1):
        cut(o, cyl(2 * WELL, 1.6, (s * (2.75 + .8), AXLES[0], R), "charcoal", 10 if lite else 16, rot=(0, 90, 0)))

    def color(c, n):
        x, y, z = abs(c.x), c.y, c.z
        if math.hypot(y - AXLES[0], z - R) < WELL + .02 and x > 2.7 and (abs(n.x) < .5 or x < 2.8) and n.z < .5:
            return "charcoal"
        return "steel" if z < 1.14 else "white"
    soften(o, 42)
    return paint(o, color)


def cab_side(lite):
    """Checker band, window, seams, handle and mirror of the +X side."""
    def on(o, z=5.8):
        return move(move(o, (0, 0, -z)), (level(z)[1], 0, z), (0, -LEAN, 0))

    def pane(grow, depth, color, r, rim):
        g = grow
        pts = [(-4.86 - g * 1.6, 4.95 - g), (-2.98 + g, 4.95 - g), (-2.98 + g, 6.6 + g), (-3.9 - g * 1.1, 6.6 + g)]
        return on(side(plate(rounded(pts, r, 1 if lite else 2), depth * 2, (0, 0, 0), color, 0 if lite else rim)))
    out = [checks(-5.5, -2.2, 3, 3.4, 3.38, 1), pane(.15, .07, "tealmid", .34, .03), pane(0, .1, "glass", .2, 0)]
    if lite:
        out += [box((.55, .45, 1.2), (4.02, -4.95, 5.4), "white", .2), tube([(3.2, -4.85, 5.1), (3.8, -4.95, 5.1)], .2, "charcoal", 3, 1)]
        return out
    seam = [(-2.62, 4.2), (-2.62, 6.98), (-4.02, 6.98), (-5.2, 4.98), (-5.2, 4.2)]
    out += [chip(.62, .17, .16, (3.42, -3.1, 4.5), "charcoal", RIGHT), tube([(level(z)[1] + .005, y, z) for y, z in seam], .07, LINE, 3, 1), tube([(3.37, -2.62, 1.35), (3.405, -2.62, 2.9)], .07, LINE, 3, 1)]
    out += [on(side(plate([(-4.28, 5.15), (-4.05, 5.15), (-3.55, 6.4), (-3.78, 6.4)], .23, (0, 0, 0), "white", 0)))]  # reflection
    out += [box((.6, .42, 1.25), (4.1, -5.05, 5.45), "white", .17), chip(.46, 1.04, .12, (4.1, -4.86, 5.45), "glassdark", BEHIND),
            tube([(3.1, -4.75, 5.05), (3.95, -5.02, 5.1)], .16, "charcoal", 4, 1), tube([(3.0, -4.5, 5.8), (3.9, -5, 5.8)], .14, "charcoal", 4, 1)]
    return out


def face(lite):
    """Headlight eyes, smiling grille, bumper, bonnet heart, windscreen."""
    out = []
    n = 10 if lite else 16
    for s in (-1, 1):  # eye: a pod that grows out of the corner, rim, lens, glint, teal lid
        x, z, y = s * 2.28, 2.95, front(2.28, 2.95).y
        out += [lathe([(.92, -.6), (.88, .3)], (x, y - .02, z), "white", n, (90, 0, 0), 60),
                lathe([(.88, -.03), (.82, .17), (.68, .1)], (x, y - .33, z), "steeldark", n, (90, 0, 0), 50),
                lathe([(.71, .06), (.52, .2), (0, .29)], (x, y - .33, z), "#FFF7D6", n, (90, 0, 0), 70)]
        if not lite:
            out += [lathe([(.15, 0), (0, .004)], (x + .24, y - .575, z + .27), "white", 8, (81, 0, 8))]
        out += [lid(x, y, z, lite)]
        if not lite:
            out += [ball((.36, .5, .42), (s * 3.12, front(3.12, 2.2).y + .1, 2.1), "amber", 6, 4)]
    # grille: a wide smile
    smile = lambda w, h, d, c, bow, r, b: strips(round_columns(w, h, 2.13, r, 1 if lite else 3, 1 if lite else 2, bow), front, d, c, b)  # noqa: E731
    if not lite:
        out += [smile(2.95, 1.0, .1, "steel", .32, .42, .05)]
    out += [smile(2.62, .7, .13, "charcoal", .28, .3, .01)]
    for z in ([2.13] if lite else [2.0, 2.27]):
        out += [tube([front(x, z + .24 * (x / 1.3) ** 2, .14) for x in (-1.12, -.65, 0, .65, 1.12)], .1, "steel", 4, 1)]
    # bumper: follows the nose, yellow rubber line, number plate
    curve = lambda x: .62 * abs(x / 3.5) ** 3.2  # noqa: E731
    out += [bend(box((7.1, .86, .92), (0, 0, 1.02), "charcoal", .26, cuts=(3 if lite else 6, 0, 0)), lambda v: (v.x, v.y - 7.62 + curve(v.x), v.z))]
    out += [tube([(x, -8.03 + curve(x), 1.18) for x in ((-3.25, -2, 0, 2, 3.25) if lite else (-3.25, -2.5, -1.6, 0, 1.6, 2.5, 3.25))], .2, "yellow", 4, 1), chip(1.7, .56, .16, (0, -8.12, .98), "white")]

    def pane(w, w2, z0, z1, r, depth, color, rim):
        def fn(x, z, d):
            return front(x * (1 + (w2 / w - 1) * (z - z0) / (z1 - z0)), z, d)
        return strips(round_columns(w, z1 - z0, (z0 + z1) / 2, r, 2 if lite else 4, 1 if lite else 2), fn, depth, color, rim)
    out += [pane(5.5, 4.9, 4.86, 6.82, .42, .08, "tealmid", .03), pane(5.12, 4.56, 5.02, 6.66, .32, .11, "glass", .01)]
    if not lite:
        for x, w in ((1.3, .34), (.82, .16)):  # reflections, wipers, heart on the bonnet, shut line
            out += [strips([(x, 5.12, 6.56), (x + w, 5.12, 6.56)], lambda x_, z, d: front(x_ + (z - 5.2) * .45 - .2, z, d), .125, "white", .01)]
        for s in (-1, 1):
            out += [tube([front(s * .95 - .4, 4.92, .18), front(s * .95 + .1, 5.15, .18), front(s * .95 + .75, 5.75, .17)], .1, "charcoal", 4, 1)]
        out += [heart(1.2, .16, (0, -6.5, 4.53), "heart", (-68, 0, 0), 16, .05)]
        seam = [(2.6, 4.7), (2.72, 4.45), (2.68, 4.12), (2.3, 3.92), (1.2, 3.86)]
        out += [tube([front(x, z, .005) for x, z in seam + [(-x, z) for x, z in reversed(seam)]], .07, LINE, 3, 1)]
    return out


def lid(x, y, z, lite):
    """Small teal hood over a headlight, like a friendly eyelid."""
    bm = bmesh.new()
    rows = []
    n = 3 if lite else 7
    for i in range(n + 1):
        a = math.radians(32 + 116 * i / n)
        reach = .14 + .2 * math.sin(math.pi * i / n)
        rows.append([bm.verts.new((x + math.cos(a) * r, y + d, z + math.sin(a) * r)) for r, d in ((.86, -.12), (.97, -.3), (.93, -.38 - reach), (.8, -.36))])
    for p, q in zip(rows, rows[1:]):
        for k in range(3):
            bm.faces.new((p[k], q[k], q[k + 1], p[k + 1]))
    for r in (rows[0], rows[-1]):
        bm.faces.new(r)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
    return _obj(bm, "tealmid", angle=60)


# ---------------------------------------------------------------- outside details

def flare(y, wall, lite):
    """Round lip over a wheel, +X side."""
    n = 5 if lite else 8
    a0, a1 = math.radians(-9), math.radians(189)
    section = [(WELL - .02, wall - .1), (WELL - .02, wall + .24), (WELL + .15, wall + .3), (WELL + .3, wall - .1)]
    bm = bmesh.new()
    rows = []
    for i in range(n + 1):
        a = a0 + (a1 - a0) * i / n
        rows.append([bm.verts.new((x, y + math.cos(a) * r, R + math.sin(a) * r)) for r, x in section])
    for p, q in zip(rows, rows[1:]):
        for k in range(4):
            bm.faces.new((p[k], p[(k + 1) % 4], q[(k + 1) % 4], q[k]))
    bm.faces.new(rows[0])
    bm.faces.new(rows[-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
    return _obj(bm, "teal", angle=50)


def wheel(lite=False):
    """Fat tire, dished white rim with five nuts, teal cap; the outside faces +X, centered on its axle."""
    n = 12 if lite else 20
    turn = (0, 90, 0)
    if lite:
        return [lathe([(0, -.38), (1.3, -.38), (1.3, .2), (.84, .44)], sides=n, color=TIRE, rot=turn, angle=60),
                lathe([(.86, .43), (0, .3)], sides=n, color="white", rot=turn), lathe([(.38, .3), (.3, .5), (0, .54)], sides=6, color="tealmid", rot=turn, angle=60)]
    rim = lathe([(.86, .37), (.78, .46), (.68, .44), (.36, .3)], sides=n, color="white", rot=turn, angle=40)
    lugs = [lathe([(.09, 0), (0, .07)], (.375, math.sin(a) * .53, math.cos(a) * .53), "steeldark", 5, turn, 80) for a in (math.radians(72 * i) for i in range(5))]
    return [lathe([(0, -.36), (1.2, -.42), (1.3, -.2), (1.3, .2), (1.16, .43), (.84, .42)], sides=n, color=TIRE, rot=turn, angle=60), rim, *lugs,
            lathe([(.38, .28), (.33, .47), (.18, .54), (0, .55)], sides=10, color="tealmid", rot=turn, angle=60)]


def outside(lite):
    """Everything on the box body that is not the body itself."""
    out = [rbox((6.2, 13.85, .8), (0, .225, .8), "charcoal", 0)]
    # checker band, drip rail, wheel lips, running boards
    out += both([checks(-2.12, BACK - .1, 8, WALL, WALL), chip(9.05, .22, .3, (WALL - .04, 2.45, 7.05), "tealmid", RIGHT, .06),
                 flare(AXLES[0], 3.4, lite), flare(AXLES[1], WALL, lite), rbox((.66, 5.3, .26), (3.62, -.5, .98), "charcoal", 0) if lite else box((.66, 5.3, .26), (3.62, -.5, .98), "charcoal", .1), rbox((.36, 4.9, .05), (3.68, -.5, 1.125), "yellow", 0)])
    y, z, k = 5.35, 5.55, 1 if lite else 2
    out += both([side(plate(rect(2.0, 1.9, .42, k), .2, (y, -WALL, z), "tealmid", 0 if lite else .04)), side(plate(rect(1.62, 1.52, .3, k), .28, (y, -WALL, z), "glass", 0))])
    for s in (-1, 1):  # emblem
        at = lambda d, yy, zz: (s * (WALL + d), yy, zz)  # noqa: E731
        out += [heart(2.95, .3, at(.03, .85, 5.5), "heart", (0, 0, 90 * s), 12 if lite else 24, 0 if lite else .1, 0 if lite else .06)]
        beat = [(-.5, 0), (-.32, 0), (-.17, .2), (.13, -.2), (.28, 0), (.5, 0)]
        out += [tube([(x * 2.15, 0, h * 2.15) for x, h in beat], .18, "white", 3 if lite else 4, 1, at=at(.23 if not lite else .18, .85, 5.55), rot=(0, 0, 90 * s))]
    out += both([chip(.5, .2, .4, (WALL + .1, a, 7.05), "amber", RIGHT, .06) for a in (-1.7, 6.5)])  # side markers
    if not lite:
        out += both([side(plate([(-.52, -.42), (-.22, -.42), (.3, .5), (0, .5)], .33, (y, -WALL, z), "white", 0))])
        # locker in the skirt: seam and latch
        out += both([tube([(WALL + .005, a, b) for a, b in rect(2.5, 1.2, .2, 1, (.4, 2.12))], .07, LINE, 3, 1, closed=True),
                     chip(.5, .2, .18, (WALL, .4, 2.48), "steeldark", RIGHT)])
        out += [lathe([(.15, 0), (.18, .9), (.1, .7)], (-2.95, 6.5, .72), "steel", 5, (0, -100, 0))]  # exhaust
    # rear: step, plate, tail lights, hood over the doors
    out += [box((6.6, 1.14, .6), (0, 7.63, .4), "charcoal", .16), rbox((5.7, .72, .05), (0, 7.68, .705), "yellow", 0), chip(1.5, .38, .12, (0, 8.2, .38), "white", BEHIND)]
    out += both([chip(.4, .4, .3, (2.95, BACK, 1.2), "amber", BEHIND) if lite else lathe([(.24, 0), (.2, .19), (0, .22)], (2.95, BACK, 1.2), "amber", 8, (-90, 0, 0), 50), *([] if lite else [chip(.5, .24, .12, (2.7, 8.2, .4), "amber", BEHIND)])])
    out += [chip(5.4, .2, .5, (0, BACK + .05, 7.68), "tealmid", BEHIND, .08), *both(chip(.42, .22, .2, (2.4, BACK + .02, 7.72), "amber", BEHIND, .05))]
    # roof: fairing over the cab, light bar with horn, vent
    out += [fairing(lite), box((5.4, 1.15, .42), (0, -1.5, 8.27), "charcoal", .12), box((.95, .85, .5), (0, -1.5, 8.7), "steel", .12)]
    if not lite:
        out += [lathe([(.12, 0), (.38, .5), (.19, .4), (0, .4)], (0, -1.8, 8.72), lambda c, n: "charcoal" if math.hypot(c.x, c.y) < .18 and c.z > .39 else "yellow", 14, (90, 0, 0)),
                box((2.2, 1.8, .5), (-1.2, 1.55, 8.32), "steel", .18),
                *[rbox((1.4, .16, .06), (-1.2, 1.55 + d, 8.59), "steeldark", 0) for d in (-.36, 0, .36)]]
        # ladder on two carriers
        out += [tube([(x, .1, 8.6), (x, 6.2, 8.6)], .19, "tealmid", 6, 1) for x in (.95, 2.05)]
        out += [tube([(.95, .75 + i * 1.2, 8.6), (2.05, .75 + i * 1.2, 8.6)], .15, "yellow", 4, 1, caps=False) for i in range(5)]
        out += [rbox((1.9, .3, .42), (1.5, y, 8.3), "charcoal", 0) for y in (1.2, 5.1)]
    return out


def fairing(lite):
    """Teal shell that leads from the cab roof up to the body."""
    n = 1 if lite else 2
    loops = []
    for y, w, low, high in ((-3.75, 2.0, 7.1, 7.32), (-3.55, 2.35, 7.1, 7.52), (-2.95, 2.55, 7.1, 7.86), (-2.2, 2.6, 7.1, 8.02)):
        h = high - low
        arc = [(w - .4 + .4 * math.cos(a), high - h * .55 + h * .55 * math.sin(a)) for a in (math.pi / 2 * i / n for i in range(n + 1))]
        half = [(w, low), *arc, (0, high + .05)]
        loops.append([(x, y, z) for x, z in half] + [(-x, y, z) for x, z in reversed(half[:-1])])
    return paint(tube_skin(loops, 50), "tealmid")


def door(lite=False):
    """Rear door of the +X side, closed. Hinge at HINGE."""
    x1, y = HINGE
    pts = rounded([(-x1, 1.5), (-.03, 1.5), (-.03, 7.52), (-x1, 7.52)], [.15, 0, 0, .95], 1 if lite else 3)
    out = [plate(pts, .3, (0, y, 0), "white", 0 if lite else .06, 1, BEHIND)]
    cx = x1 / 2 + .02
    out += [plate(rect(2.1, 1.9, .4, 1 if lite else 2), .4, (cx, y, 5.75), "tealmid", 0, rot=BEHIND), plate(rect(1.74, 1.54, .3, 1 if lite else 2), .48, (cx, y, 5.75), "glass", 0, rot=BEHIND)]
    w = (x1 - .16) / 3
    out += [rbox((w, .06, .6), (.09 + w * (i + .5), y + .165, BAND[0] + .3 + j * .6), "yellow" if (i + j) % 2 else "tealmid", 0) for i in range(3) for j in range(2)]
    out += [chip(.17, 2, .35, (.42, y + .15, 3.6), "charcoal", BEHIND) if lite else tube([(.42, y + .1, 2.5), (.42, y + .34, 2.65), (.42, y + .34, 4.55), (.42, y + .1, 4.7)], .17, "charcoal", 5, 1)]
    if lite:
        return out
    out += [chip(.5, .42, .2, (x1 - .4, y + .12, z), "steeldark", BEHIND) for z in (2.3, 6.95)]
    out += [plate([(-cx - .45, 5.25), (-cx - .15, 5.25), (-cx + .35, 6.25), (-cx + .05, 6.25)], .5, (0, y, 0), "white", 0, rot=BEHIND)]
    # inside face: soft panel, grab bar, reflector
    out += [plate(rect(2.7, 2.6, .3, 1), .14, (cx, y - .16, 3.1), "mint", .05), tube([(.6, y - .15, 4.75), (.6, y - .4, 4.6), (.6, y - .4, 3.2), (.6, y - .15, 3.05)], .16, "yellow", 5, 1),
            rbox((1.9, .06, .22), (cx, y - .24, 2.2), "amber", 0)]
    return out


def light(s, lite=False):
    """One dome of the light bar, white."""
    loops = [(.95, .52, .28, 8.42), (.95, .52, .28, 8.75), (.88, .45, .26, 9.0), (.7, .28, .18, 9.17)]
    if lite:
        loops = [loops[0], (.95, .52, .28, 8.85), loops[3]]
    ring = lambda w, d, r, z: [(s * 1.6 + x * w - math.copysign(k, x) * r, -1.5 + y * d - math.copysign(j, y) * r, z)  # noqa: E731
                            for x, y, k, j in ((1, 1, 0, 1), (1, 1, .3, .3), (1, 1, 1, 0), (-1, 1, 1, 0), (-1, 1, .3, .3), (-1, 1, 0, 1),
                                               (-1, -1, 0, 1), (-1, -1, .3, .3), (-1, -1, 1, 0), (1, -1, 1, 0), (1, -1, .3, .3), (1, -1, 0, 1))]
    return [tube_skin([ring(*k) for k in loops], 60)]


# ---------------------------------------------------------------- inside

def stretcher():
    """Head end toward the cab. Stands on z=0 around x=y=0."""
    out = []
    for x in (-1, 1):
        out += [cyl(.62, .26, (x * .8, y, .31), lambda c, n: "yellow" if abs(n.x) > .9 else TIRE, 7, rot=(0, 90, 0)) for y in (-1.9, 1.9)]
        out += [tube([(x * .74, -2.1, .62), (x * .74, 2.1, .62)], .18, "steeldark", 4, 1),
                tube([(x * .72, -1.8, .62), (x * .72, 1.6, 1.72)], .16, "steel", 4, 1), tube([(x * .72, 1.8, .62), (x * .72, -1.4, 1.72)], .16, "steel", 4, 1)]
        out += [tube([(x * 1.08, -.9, 1.85), (x * 1.12, -.9, 2.85), (x * 1.12, 1.1, 2.85), (x * 1.08, 1.1, 1.85)], .14, "steel", 4, 1),
                tube([(x * 1.11, -.88, 2.4), (x * 1.11, 1.08, 2.4)], .1, "steel", 4, 1)]
    out += [box((2.12, 5.7, .22), (0, 0, 1.78), "steeldark", .08), box((1.92, 3.9, .42), (0, .85, 2.08), "white", .16),
            box((1.92, 2.0, .42), (0, -1.86, 2.36), "white", .16, (-20, 0, 0)), cushion((1.55, 1.0, .5), (0, -2.12, 2.78), "gown", (-20, 0, 0), (5, 4)),
            tube([(-.78, 2.8, 1.85), (-.78, 3.12, 2.35), (.78, 3.12, 2.35), (.78, 2.8, 1.85)], .19, "tealmid", 5, 1)]

    def cloth(u, v):  # blanket with hanging sides and a turned-down edge
        x, low = ((-1.07, 1), (-1.03, .5), (-.82, 0), (0, -.06), (.82, 0), (1.03, .5), (1.07, 1))[round(u * 6)]
        y, down = ((-.05, 0), (.9, -.03), (1.9, -.01), (2.86, .04), (2.92, .42))[round(v * 4)]
        return x, y, 2.36 - max(.46 * low + .05 * low * math.sin(y * 4), down)
    out += [sheet(cloth, 6, 4, 0, "yellow", angle=70), box((2.14, .55, .14), (0, .05, 2.41), "white", .05), heart(.75, .08, (0, 1.35, 2.42), "white", (-90, 0, 180), 14, 0)]
    return out


def bench(y):
    """Padded seat for one player: cushion, back rest with seams, belt. Seat surface z 3.1."""
    return [box((1.62, 3.5, .42), (2.44, y, 2.9), "tealmid", .15), box((.36, 3.4, 1.6), (3.1, y, 4.15), "tealmid", .15),
            *[rbox((.05, .06, 1.2), (2.91, y + d, 4.15), "teal", 0) for d in (-.6, .6)], rbox((1.66, .22, .1), (2.42, y + .95, 3.08), "yellow", 0),
            rbox((.3, .34, .16), (2.0, y + .95, 3.1), "steel", 0)]


def interior():
    aqua = "#7CCFC2"
    out = [rbox((1.7, 8.1, .06), (.45, 2.75, 1.43), "tealmid", 0), rbox((1.46, 7.86, .06), (.45, 2.75, 1.45), aqua, 0),
           rbox((6.1, .32, .05), (0, 6.95, 1.42), "yellow", 0)]
    # bench box with drawers
    out += [rbox((1.52, 8.7, 1.32), (2.52, 2.55, 2.04), "mint", 0), *bench(.6), *bench(4.6)]
    for y in (.6, 4.6):
        out += [chip(3.3, .82, .1, (1.74, y, 2.02), "white", LEFT), rbox((.1, .7, .14), (1.68, y, 2.25), "steeldark", 0)]
    # low lockers along the other wall
    out += [rbox((.56, 8.7, 1.5), (-3.02, 2.4, 2.15), "mint", 0), box((.66, 8.8, .14), (-2.99, 2.4, 2.95), "tealmid", .05)]
    out += [chip(2.6, 1.1, .1, (-2.74, y, 2.12), "white", RIGHT) for y in (-.45, 2.4, 5.25)]
    # cabinet wall at the front, shelf with boxes
    out += [rbox((3.5, 1.06, 2.72), (-1.5, -1.57, 2.76), "white", 0), box((3.62, 1.22, .2), (-1.48, -1.5, 4.18), "tealmid", .07)]
    for x in (-2.35, -.65):
        out += [chip(1.5, 2.2, .12, (x, -1.03, 2.75), "mint", BEHIND, .05), rbox((.14, .14, .55), (x + (.52 if x < -1 else -.52), -.95, 3.0), "tealmid", 0)]
    out += [box((3.6, 1.05, .18), (-1.48, -1.55, 5.46), "tealmid", .06)]
    for x, w, h, c, l in ((-2.65, .95, .72, "yellow", "amber"), (-1.5, .85, .56, "rose", "heart"), (-.4, .8, .84, "sky", "glassdark")):
        out += [rbox((w, .78, h), (x, -1.58, 5.56 + h / 2), c, 0), box((w + .1, .88, .15), (x, -1.58, 5.58 + h), l, .05)]
    # window to the cab, overhead lockers
    out += [plate(rect(1.9, 1.6, .3, 2), .1, (1.75, -2.07, 5.65), "tealmid", 0, rot=BEHIND), plate(rect(1.6, 1.3, .22, 1), .14, (1.75, -2.06, 5.65), "glass", 0, rot=BEHIND)]
    out += [box((.85, 5.6, .85), (-2.86, 2.4, 6.75), "white", .14)] + [chip(1.7, .6, .12, (-2.42, 2.4 + d, 6.72), aqua, RIGHT) for d in (-1.85, 0, 1.85)]
    # monitor with a heartbeat
    out += [box((.36, 2.2, 1.55), (-3.08, .55, 5.2), "charcoal", .14), rbox((.08, 1.8, 1.12), (-2.89, .55, 5.24), "ink", 0)]
    beat = [(-.5, 0), (-.32, 0), (-.17, .2), (.13, -.2), (.28, 0), (.5, 0)]
    out += [tube([(-2.84, .55 + a * 1.6, 5.24 + h * 1.6) for a, h in beat], .11, "greenlight", 4, 1)]
    # side windows seen from inside, ceiling lamp, grab rail
    for s, turn in ((1, LEFT), (-1, RIGHT)):
        out += [plate(rect(1.9, 1.75, .35, 2), .1, (s * 3.28, 5.35, 5.55), "tealmid", 0, rot=turn), plate(rect(1.56, 1.42, .28, 1), .14, (s * 3.28, 5.35, 5.55), "glass", 0, rot=turn)]
    out += [rbox((1.7, 7.4, .16), (-.55, 2.3, 7.5), "steel", 0), chip(1.36, 7.0, .1, (-.55, 2.3, 7.4), "#FFF7D6", (90, 0, 0))]
    out += [tube([(1.15, -1.6, 7.5), (1.15, -1.5, 7.1), (1.15, 6.2, 7.1), (1.15, 6.3, 7.5)], .17, "yellow", 5, 1)]
    return out + [move(o, (-1.6, 2.75, 1.4), (0, 0, 0), .95) for o in stretcher()]


# ---------------------------------------------------------------- assets

def ambulance():
    name = "Lobby_Ambulance"
    begin(name)
    hull, inner, left = [body(False), cab(False), both(cab_side(False)), face(False), outside(False)], interior(), door()
    lights = [light(-1), light(1)]
    look = eyes(False)
    cull([hull, inner, lights], look)
    cull(left, look + [Vector((1.6, 0, 5))])
    left = alive(left)
    right = [copy(o, scale=(-1, 1, 1)) for o in left]
    join(name, alive(hull))
    join(name + "_Interior", alive(inner), pivot=(0, AXLES[0], 0))  # far in front, so the open mesh passes the volume check of export_asset
    join(name + "_DoorL", left, pivot=(*HINGE, 0))
    join(name + "_DoorR", right, pivot=(-HINGE[0], HINGE[1], 0))
    at = (3.58, AXLES[0], R)
    join(name + "_Wheel", [move(o, at) for o in wheel()], pivot=at)
    join(name + "_LightA", alive(lights[0]), pivot=(-1.6, -1.5, 8.82), tint="sky")
    join(name + "_LightB", alive(lights[1]), pivot=(1.6, -1.5, 8.82), tint="amber")
    finish(name)


def small():
    name = "Lobby_AmbulanceSmall"
    begin(name)
    SMALLEST[0] = .2
    wheels = [move(o, (3.58, y, R)) for y in AXLES for o in wheel(True)]
    parts = flat([body(True), cab(True), both(cab_side(True)), face(True), outside(True), both(door(True)), both(wheels),
                  [paint(o, "sky") for o in light(-1, True)], [paint(o, "amber") for o in light(1, True)]])
    cull(parts, eyes(True))
    join(name, alive(parts))
    finish(name)


if __name__ == "__main__":
    ambulance()
    small()
