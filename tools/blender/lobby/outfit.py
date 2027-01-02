"""The doctor's outfit: scrubs worn over the player's own avatar, and three hats.

Wear_DoctorSuit has one mesh per body part, drawn around the middle of that part with the sizes of BODY_SIZE in
src/sharedClient/Outfits.luau, so the game welds each mesh to its part and stretches it. Sleeve, Thigh, Shin, Shoe and
Toe are symmetric in x and used left and right. In the file they stand where a 5 stud R15 body has its left side.
Hats: zero point = top of a head 1.2 wide. White meshes are tinted: white = the player's color, GRAY = its dark shade.
"""
import math
import sys
from pathlib import Path

import bmesh
import bpy
from mathutils import Vector
from mathutils.bvhtree import BVHTree

sys.path.insert(0, str(Path(__file__).resolve().parent))
from kit import ball, begin, both, copy, cyl, finish, heart_outline, join, lathe, mix, move, rbox, rgb, tube, _obj  # noqa: E402

GRAY = (.68, .68, .68)
SOFT = (.86, .86, .86)
WHITE = (1, 1, 1)
# Middle of each body part, seen from the middle of the chest (R15, 5 studs tall). The legs really sit at -1.62, -2.40 and
# -3.05; here they stand up to .29 higher, because export_asset.py allows 4 studs of height for Wear_. Pictures only.
PLACE = dict(Waist=(0, 0, -1), Sleeve=(1.5, 0, .169), Thigh=(.5, 0, -1.52), Shin=(.5, 0, -2.17), Shoe=(.5, 0, -2.76))


# ---------------------------------------------------------------- helpers

def faces(bm, colors, angle=50):
    """Mesh with one color per face, in the order the faces were made."""
    o = _obj(bm, "white", angle=angle)
    layer = o.data.color_attributes["Col"]
    for p, c in zip(o.data.polygons, colors):
        for i in p.loop_indices:
            layer.data[i].color_srgb = (*rgb(c), 1)
    return o


def section(hx, hy, r, front=(), side=(), back=None, k=2):
    """Rounded rectangle as [(x, y)], counterclockwise, starting left on the front. front, side, back: extra points on the
    straight stretches as a share -1..1 of their half length. k = steps per corner."""
    back = front if back is None else back
    a, b = hx - r, hy - r

    def corner(sx, sy, start):
        return [(sx * a + r * math.cos(t), sy * b + r * math.sin(t))
                for t in (math.radians(start + 90 * i / k) for i in range(k + 1))]
    return [*[(f * a, -hy) for f in front], *corner(1, -1, -90), *[(hx, f * b) for f in side], *corner(1, 1, 0),
            *[(f * a, hy) for f in reversed(back)], *corner(-1, 1, 90), *[(-hx, f * b) for f in reversed(side)],
            *corner(-1, -1, 180)]


def loft(rings, color=WHITE, low=None, high=None, angle=50, split=None):
    """Skin over rings of points listed from bottom to top. color(ring, column) or one color. low, high = height of the
    middle of a closed end. split = the ring from which the columns stand half a step further: triangles that end in a tip."""
    bm = bmesh.new()
    rows = [[bm.verts.new(p) for p in ring] for ring in rings]
    n, colors = len(rows[0]), []
    pick = color if callable(color) else (lambda i, j: color)
    for i, (a, b) in enumerate(zip(rows, rows[1:])):
        for j in range(n):
            q = (j + 1) % n
            if i == split:
                bm.faces.new((a[j], a[q], b[j]))
                bm.faces.new((a[q], b[q], b[j]))
                colors += [pick(i, j), WHITE]
            else:
                bm.faces.new((a[j], a[q], b[q], b[j]))
                colors.append(pick(i, j))
    for z, row, turn, i in ((low, rows[0], True, 0), (high, rows[-1], False, len(rows) - 2)):
        if z is not None:
            c = sum((v.co for v in row), Vector()) / n
            c = bm.verts.new((c.x, c.y, z))
            for j in range(n):
                q = (j + 1) % n
                bm.faces.new((row[q], row[j], c) if turn else (row[j], row[q], c))
                colors.append(pick(i, j))
    return faces(bm, colors, angle)


class Skin:
    """Finds points on the surface of a finished shape, to lay seams, folds and patterns on it."""

    def __init__(self, o):
        me = o.data
        self.tree = BVHTree.FromPolygons([v.co for v in me.vertices], [p.vertices[:] for p in me.polygons])

    def ray(self, start, way):
        hit, normal, _, _ = self.tree.ray_cast(Vector(start), Vector(way).normalized())
        assert hit, f"no surface from {start} to {way}"
        return hit, normal

    def front(self, x, z):
        return self.ray((x, -9, z), (0, 1, 0))

    def back(self, x, z):
        return self.ray((x, 9, z), (0, -1, 0))


def ribbon(hits, w, t, color=WHITE, sink=.03, closed=False, edge=.3, widths=None):
    """Raised band laid on [(point, normal), ...]: `w` wide, `t` high, soft edges, open underneath. widths: factor per point."""
    p = [Vector(h[0]) for h in hits]
    m = len(p)
    normals = [Vector(h[1]) for h in hits]
    bm, rows = bmesh.new(), []
    for i in range(m):
        before, after = p[i - 1] if i or closed else p[i], p[(i + 1) % m] if i < m - 1 or closed else p[i]
        near = [normals[k % m] for k in (i - 1, i, i, i + 1) if closed or 0 <= k < m]
        up = sum(near, Vector()).normalized()
        side = up.cross((after - before).normalized()).normalized()
        half = w * (widths[i] if widths else 1) / 2
        row = [(-half, -sink), (-half * (1 - edge), t), (half * (1 - edge), t), (half, -sink)]
        rows.append([bm.verts.new(p[i] + side * x + up * y) for x, y in row])
    for a, b in list(zip(rows, rows[1:])) + ([(rows[-1], rows[0])] if closed else []):
        for k in range(len(a) - 1):
            bm.faces.new((a[k], a[k + 1], b[k + 1], b[k])[::-1])
    if not closed:
        bm.faces.new(rows[0])
        bm.faces.new(rows[-1][::-1])
    return _obj(bm, color, angle=50)


def slab(outline, back, front, color, r=.03, at=(0, 0, 0), rot=(0, 0, 0), puff=0):
    """Flat piece with a soft front rim and no hidden back. outline [(x, z)]; `back` and `front` are its y."""
    area = sum(a[0] * b[1] - b[0] * a[1] for a, b in zip(outline, outline[1:] + outline[:1]))
    pts = [Vector((x, 0, z)) for x, z in (outline if area > 0 else outline[::-1])]
    n = len(pts)
    inner = []
    for i, p in enumerate(pts):
        a, b = (p - pts[i - 1]).normalized(), (pts[(i + 1) % n] - p).normalized()
        na, nb = Vector((-a.z, 0, a.x)), Vector((-b.z, 0, b.x))
        s = na + nb
        inner.append(p + s * (r / max(.35, 1 + na.dot(nb))))
    bm = bmesh.new()
    rows = [[bm.verts.new((p.x, y, p.z)) for p in ring] for ring, y in ((pts, back), (pts, front + r), (inner, front))]
    for a, b in zip(rows, rows[1:]):
        for i in range(n):
            j = (i + 1) % n
            bm.faces.new((a[i], a[j], b[j], b[i]))
    if puff:
        c = bm.verts.new(sum((v.co for v in rows[2]), Vector()) / n + Vector((0, -puff, 0)))
        for i in range(n):
            bm.faces.new((rows[2][i], rows[2][(i + 1) % n], c))
    else:
        bmesh.ops.triangulate(bm, faces=[bm.faces.new(rows[2])])
    return move(_obj(bm, color, angle=70 if puff else 50), at, rot)


def pocket(x, top, w, h, front, back=-.55):
    """Patch pocket with cut-off lower corners and a dark hem."""
    a, c = w / 2, .1
    bag = [(-a, 0), (-a, -h + c), (-a + c, -h), (a - c, -h), (a, -h + c), (a, 0)]
    hem = [(-a - .025, -.1), (a + .025, -.1), (a + .025, .02), (-a - .025, .02)]
    return [slab(bag, back, front, SOFT, .04, (x, 0, top)), slab(hem, back, front - .035, GRAY, .03, (x, 0, top))]


# ---------------------------------------------------------------- scrubs

def chest():
    front, back, side = (-.74, -.38, 0, .38, .74), (-.6, 0, .6), (-.2, .2)
    table = [(-1.0, 1.11, .62, .2), (-.97, 1.16, .665, .22), (-.86, 1.15, .655, .22), (-.36, 1.09, .60, .22),
             (.56, 1.09, .605, .26), (.79, 1.055, .57, .26), (.91, .84, .45, .22)]
    rings = []
    for i, (z, hx, hy, r) in enumerate(table):
        ring = []
        for j, (x, y) in enumerate(section(hx, hy, r, front, side, back)):
            zz = z
            if i < 4:  # the hem falls in waves
                wave = (.045, .045, .04, .012)[i]
                if j < 5:
                    y -= wave * (1, -.9, .8, -.9, 1)[j]
                elif 13 <= j < 16:
                    y += wave * (.9, -1, .9)[j - 13]
            if j in (8, 9, 19, 20) and i < 3:  # side vent
                zz += (.16, .13, .02)[i]
                x *= .965
                y *= 1.7 if i < 2 else 1.3
            ring.append((x, y, zz))
        rings.append(ring)
    shell = loft(rings, lambda i, j: GRAY if j in (8, 19) and i < 5 or i in (0, 1) else WHITE, high=.94)
    skin = Skin(shell)

    # V-neck: one thick band around the neck with a mitred point in front
    tip = .10
    half = [(*skin.front(.155, .33),), (*skin.front(.31, .56),), (*skin.front(.46, .77),),
            (Vector((.62, -.30, .87)), Vector((.5, -.5, .7))), (Vector((.68, .02, .89)), Vector((.8, 0, .6))),
            (Vector((.60, .34, .88)), Vector((.7, .6, .45))), (Vector((.33, .53, .85)), Vector((.25, 1, .3)))]
    other = [(Vector((-p.x, p.y, p.z)), Vector((-n.x, n.y, n.z))) for p, n in reversed(half)]
    path = [skin.front(0, tip), *half, (Vector((0, .56, .84)), Vector((0, 1, .25))), *other]
    collar = ribbon(path, .2, .095, GRAY, closed=True, sink=.06, widths=[1.75] + [1] * (len(path) - 1))

    seam = ribbon([skin.back(x, .40 - .10 * (1 - (x / .95) ** 2)) for x in (.95, .78, .4, 0, -.4, -.78, -.95)], .075, .03, GRAY)
    strings = []
    for s in (1, -1):
        strings.append(ribbon([skin.back(s * x, z) for x, z in ((.98, -.30), (.78, -.35), (.4, -.42), (.05, -.45))][::s], .10, .04, GRAY))
        strings.append(tube([(s * .03, .66, -.45), (s * .20, .73, -.36), (s * .27, .71, -.49), (s * .03, .66, -.47)], .085, GRAY, 4, 1, flat_=.8, caps=False))
        strings.append(tube([(s * .02, .67, -.46), (s * .09, .70, -.64), (s * .17, .71, -.80)], .09, GRAY, 4, 1, d2=.11))
    strings.append(ball((.15, .12, .14), (0, .68, -.45), GRAY, 6, 3))
    pockets = [pocket(.56, .02, .50, .44, -.70), pocket(.60, -.47, .62, .38, -.735), pocket(-.60, -.47, .62, .38, -.735)]
    join("Wear_DoctorSuit", shell, collar, seam, strings, pockets, tint="blue")
    return skin


def chest_details(skin):
    # undershirt in the V
    rows = [(.10, .02), (.45, .25), (.72, .45), (.84, .52), (.91, .52)]
    bm = bmesh.new()
    grid = [[bm.verts.new(skin.front(x, z)[0] + Vector((0, -.025, 0))) for x in (-w, 0, w)] for z, w in rows]
    for a, b in zip(grid, grid[1:]):
        for k in (0, 1):
            bm.faces.new((a[k], a[k + 1], b[k + 1], b[k]))
    shirt = _obj(bm, "white")

    # stethoscope: tube around the neck, chest piece on one side, ear tubes on the other
    hose = tube([(-.57, -.71, .03), (-.62, -.70, .40), (-.67, -.55, .86), (-.76, .05, 1.0), (-.56, .56, .90),
                 (.56, .56, .90), (.76, .05, 1.0), (.67, -.55, .86), (.53, -.70, .48)], .13, "ink", 5, 2, caps=False)
    disc = lathe([(.19, 0), (.225, .07), (.175, .125), (.155, .10), (0, .10)], (-.56, -.66, -.17), "steel", 14, (90, 0, 0))
    face = [p for p in disc.data.polygons if p.center.y < -.75 and (p.center - Vector((-.56, p.center.y, -.17))).length < .15]
    layer = disc.data.color_attributes["Col"]
    for p in face:
        for i in p.loop_indices:
            layer.data[i].color_srgb = (*rgb("glass"), 1)
    fork = ball((.17, .15, .17), (.53, -.70, .47), "ink", 6, 3)
    ears = []
    for s in (1, -1):
        ears.append(tube([(.53, -.71, .46), (.53 + s * .13, -.73, .33), (.53 + s * .09, -.72, .15)], .08, "steel", 4, 1, caps=False))
        ears.append(ball((.13, .12, .13), (.53 + s * .085, -.72, .13), "ink", 6, 3))

    # badge hanging from the point of the V
    strap = slab([(-.055, -.13), (.055, -.13), (.055, .0), (-.055, .0)], -.6, -.765, "yellow", .02)
    clip = rbox((.17, .10, .07), (0, -.725, -.12), "steeldark", 0)
    w, h, c = .20, .25, .05
    card = slab([(-w + c, -h), (w - c, -h), (w, -h + c), (w, h - c), (w - c, h), (-w + c, h), (-w, h - c), (-w, -h + c)],
                -.62, -.72, "white", .025, (0, 0, -.38))
    love = slab(heart_outline(.25, 12), -.70, -.74, "heart", .015, (0, 0, -.32), puff=.012)
    line = slab([(-.12, -.02), (.12, -.02), (.12, .025), (-.12, .025)], -.70, -.735, "teal", .008, (0, 0, -.535))

    pen = [cyl(.085, .30, (.72, -.67, .08), "yellow", 6), cyl(.095, .07, (.72, -.67, .235), "white", 5)]
    p, n = skin.back(0, -.02)
    back = slab(heart_outline(.50, 14), .03, -.05, "white", .03, (0, p.y, .0), (0, 0, 180), puff=.02)
    join("Wear_DoctorSuit_Details", shirt, hose, disc, fork, ears, strap, clip, card, love, line, pen, back)


def waist():
    table = [(-.31, 1.0, .52, .2), (-.25, 1.09, .615, .2), (-.13, 1.10, .625, .2), (-.105, 1.088, .61, .2), (-.01, 1.082, .605, .2), (.23, 1.04, .555, .2)]
    rings = [[(x, y, z) for x, y in section(hx, hy, r)] for z, hx, hy, r in table]
    shell = loft(rings, lambda i, j: GRAY if i > 2 else WHITE, low=-.33)
    at = PLACE["Waist"]
    o = [move(x, at) for x in [shell]]
    join("Wear_DoctorSuit_Waist", o, pivot=at, tint="blue")

    loops = [tube([(0, -.67, -.05), (s * .16, -.71, .045), (s * .29, -.71, .0), (s * .25, -.70, -.10), (s * .12, -.69, -.10)], .085, "cream", 4, 1, closed=True) for s in (1, -1)]
    tails = [tube([(0, -.68, -.07), (s * .07, -.71, -.22), (s * .13, -.69, -.40)], .085, "cream", 4, 1, d2=.11) for s in (1, -1)]
    knot = ball((.16, .14, .15), (0, -.70, -.06), "cream", 6, 3)
    join("Wear_DoctorSuit_Bow", [move(x, at) for x in (*loops, *tails, knot)], pivot=at)


def sleeve():
    # cuff, a soft roll above it, round shoulder
    table = [(-.53, .49, .49, .16), (-.665, .60, .61, .24), (-.50, .625, .635, .26), (-.47, .575, .585, .24), (-.33, .625, .635, .27),
             (-.12, .585, .595, .26), (.38, .61, .62, .28), (.61, .56, .57, .27), (.73, .38, .39, .2)]
    shell = loft([[(x, y, z) for x, y in section(hx, hy, r)] for z, hx, hy, r in table],
                 lambda i, j: GRAY if i in (0, 1, 2) else WHITE, high=.77, angle=70)
    at = PLACE["Sleeve"]
    join("Wear_DoctorSuit_Sleeve", move(shell, at), pivot=at, tint="blue")


def legs():
    side = (-.28, .28)

    def leg(table, gray, low, high):
        """table: height, half width, half depth, corner, how much higher the front lies than the back."""
        rings = [[(x, y, z - tilt * y) for x, y in section(hx, hy, r, (), side)] for z, hx, hy, r, tilt in table]
        return loft(rings, lambda i, j: GRAY if i in gray or j in (3, 11) else SOFT if j in (2, 4, 10, 12) else WHITE, low, high, angle=70)

    # a roll of cloth over the knee
    thigh = leg([(-.67, .50, .52, .2, 0), (-.60, .575, .625, .28, .04), (-.44, .575, .635, .28, .10), (-.30, .56, .585, .23, .12),
                 (.56, .575, .60, .23, 0), (.68, .49, .51, .15, 0)], (), -.68, .69)
    at = PLACE["Thigh"]
    join("Wear_DoctorSuit_Thigh", move(thigh, at), pivot=at, tint="blue")

    # the hem bunches up on the shoe: gathered cuff, a fat roll and a small one
    shin = leg([(-.62, .575, .625, .26, 0), (-.45, .58, .635, .26, 0), (-.42, .55, .58, .25, 0), (-.30, .59, .68, .29, .05), (-.15, .56, .60, .23, .08),
                (.55, .548, .56, .18, 0), (.65, .50, .51, .15, 0)], (0, 1), None, .65)
    at = PLACE["Shin"]
    join("Wear_DoctorSuit_Shin", move(shin, at), pivot=at, tint="blue")


def shoe():
    def outline(grow=0, z=0, lift=0, nose=1.0):
        a, y0, y1 = .575 + grow, -.34, .56 + grow
        front = [(-a * math.cos(t), y0 - (.44 * nose + grow) * math.sin(t)) for t in (math.pi * i / 8 for i in range(9))]
        ring = [*front, (a, y1 - .2), (a - .17, y1), (-a + .17, y1), (-a, y1 - .2)]
        return [(x, y, z + lift * max(0, min(1, (.1 - y) / .5))) for x, y in ring]

    upper = loft([outline(0, -.05), outline(.015, .05), outline(-.05, .14), outline(-.2, .19)], WHITE, high=.22, angle=70)
    sole = loft([outline(.035, -.165), outline(.045, -.04), outline(-.01, -.03)], "white", low=-.165)
    bm = bmesh.new()
    # the toe cap runs out into the shoe at both ends
    ends = [outline(-.03, z) for z in (-.04, -.02, .0, .02)]
    rows = [[bm.verts.new(p) for p in (end[0], *ring[1:8], end[8])] for end, ring in
            zip(ends, (outline(.03, -.04), outline(.045, .03), outline(.02, .095), outline(-.04, .105)))]
    for a, b in zip(rows, rows[1:]):
        for i in range(8):
            bm.faces.new((a[i], a[i + 1], b[i + 1], b[i]))
    cap = _obj(bm, "white", angle=70)
    at = PLACE["Shoe"]
    join("Wear_DoctorSuit_Shoe", move(upper, at), pivot=at, tint="blue")
    join("Wear_DoctorSuit_Toe", move(sole, at), move(cap, at), pivot=at)


def doctor_suit():
    begin("Wear_DoctorSuit")
    chest_details(chest())
    waist()
    sleeve()
    legs()
    shoe()
    finish("Wear_DoctorSuit")


# ---------------------------------------------------------------- hats

def patch(skin, grid, lift=.045, color="cream", middle=(0, 0, -.2)):
    """Cloth on a dome. grid = rows of directions (seen from `middle`); the outer rim goes into the dome, the rest lies on it."""
    bm = bmesh.new()
    n, m = len(grid), len(grid[0])
    rows = []
    for i, row in enumerate(grid):
        line = []
        for j, way in enumerate(row):
            way = Vector(way).normalized()
            p, _ = skin.ray(Vector(middle) + way * 9, -way)
            rim = i in (0, n - 1) or j in (0, m - 1)
            line.append(bm.verts.new(p + way * (-.03 if rim else lift)))
        rows.append(line)
    for a, b in zip(rows, rows[1:]):
        for j in range(m - 1):
            bm.faces.new((a[j], a[j + 1], b[j + 1], b[j]))
    bm.normal_update()
    if sum((f.normal.z for f in bm.faces)) < 0:
        bmesh.ops.reverse_faces(bm, faces=bm.faces[:])
    return _obj(bm, color, angle=60)


def way(turn, tilt):
    """Direction: `tilt` degrees away from straight up towards `turn` (0 = front, 90 = right)."""
    a, b = math.radians(turn), math.radians(tilt)
    return Vector((math.sin(a) * math.sin(b), -math.cos(a) * math.sin(b), math.cos(b)))


def band(skin, table, turn, reach, w, middle):
    """Strip over the top, from one side to the other, with a row on every ring of the dome so that it lies flat on it."""
    a = math.radians(turn)
    across = Vector((math.cos(a), math.sin(a), 0))
    columns = (-w, -w * .84, w * .84, w)
    tilts = [-reach, reach, 0]
    for s in (1, -1):
        for z, r, back in table:
            p = Vector((s * r * math.sin(a), back - s * r * math.cos(a), z)) - Vector(middle)
            t = math.degrees(math.atan2(math.hypot(p.x, p.y), p.z))
            if t < reach - 4:
                tilts.append(s * t)
    grid = [[way(turn, t) + across * x for x in columns] for t in sorted(tilts)]
    # a short sunk row closes both ends
    first, last = way(turn, -reach - 1.5), way(turn, reach + 1.5)
    grid = [[first + across * x for x in columns], *grid, [last + across * x for x in columns]]
    return patch(skin, grid, middle=middle)


def patterns(name, shell, table, middle, reach=62, w=.22, tilt=36, dot=.24):
    skin = Skin(shell)
    join(f"{name}_Stripe", band(skin, table, 0, reach, w, middle))
    dots = []
    for turn in (0, 120, 240):
        c = way(turn, tilt)
        a = c.cross(Vector((0, 0, 1))).normalized()
        b = a.cross(c)
        bm = bmesh.new()
        rows = []
        for r, lift in ((dot, -.03), (dot * .88, .035)):
            ring = []
            for k in range(10):
                t = 2 * math.pi * k / 10
                d = (c + (a * math.cos(t) + b * math.sin(t)) * r).normalized()
                ring.append(bm.verts.new(skin.ray(Vector(middle) + d * 9, -d)[0] + d * lift))
            rows.append(ring)
        top = bm.verts.new(skin.ray(Vector(middle) + c * 9, -c)[0] + c * .05)
        for k in range(10):
            q = (k + 1) % 10
            bm.faces.new((rows[0][k], rows[0][q], rows[1][q], rows[1][k]))
            bm.faces.new((rows[1][k], rows[1][q], top))
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
        bm.normal_update()
        if top.normal.dot(c) < 0:
            bmesh.ops.reverse_faces(bm, faces=bm.faces[:])
        dots.append(_obj(bm, "cream", angle=60))
    join(f"{name}_Dots", dots)
    # a ring around the crown: looks the same from every side
    crown, back = max(r for _, r, _ in table), table[-1][2]
    middle_r, n = crown * .6 - .08, 20
    bm = bmesh.new()
    rows = []
    for r, lift in ((-.08, -.03), (-.06, .045), (.06, .045), (.08, -.03)):
        spots = [skin.ray((x * (middle_r + r), back + y * (middle_r + r), 9), (0, 0, -1))
                 for x, y in ((math.cos(2 * math.pi * k / n), math.sin(2 * math.pi * k / n)) for k in range(n))]
        rows.append([bm.verts.new(p + Vector((0, 0, lift))) for p, _ in spots])
    for a, b in zip(rows, rows[1:]):
        for k in range(n):
            q = (k + 1) % n
            bm.faces.new((a[k], b[k], b[q], a[q]))
    join(f"{name}_Ring", _obj(bm, "white", angle=60))


def round_rings(table, n, wave=None, turn=None):
    """[(z, radius, shift back)] -> rings. wave(ring, column) = factor on the radius, turn(ring, column) = steps sideways."""
    rings = []
    for i, (z, r, back) in enumerate(table):
        ring = []
        for j in range(n):
            t = 2 * math.pi * (j + (turn(i, j) if turn else 0)) / n - math.pi / 2
            k = r * (wave(i, j) if wave else 1)
            ring.append((k * math.cos(t), back + k * math.sin(t), z))
        rings.append(ring)
    return rings


def scrub_cap():
    name = "Wear_ScrubCap"
    begin(name)
    n = 26
    table = [(-.32, .72, 0), (-.29, .785, 0), (-.10, .80, 0), (-.07, .745, .0), (-.01, .81, .02), (.17, .875, .04), (.34, .77, .06), (.46, .49, .07)]
    wave = {3: .01, 4: .02}

    def narrow(i, j):
        """The dark side of a gather is narrow and ends in a tip on the dome."""
        return .5 if i > 4 else (.2 if j % 2 else -.2) if i > 2 else 0
    shell = loft(round_rings(table, n, lambda i, j: 1 + wave.get(i, 0) * (1 if j % 2 else -1), narrow), split=4, color=lambda i, j: GRAY if i < 3 else SOFT if i in (3, 4) and j % 2 else WHITE, high=.54, angle=80)
    dome = copy(shell)
    knot = ball((.24, .18, .2), (0, .86, -.21), GRAY, 6, 4)
    tie = [tube([(s * .04, .87, -.2), (s * .20, .95, -.10), (s * .30, .93, -.22), (s * .06, .87, -.24)], .11, GRAY, 4, 1, flat_=.7) for s in (1, -1)]
    tie += [tube([(s * .03, .87, -.24), (s * .12, .93, -.45), (s * .17, .90, -.70)], .10, GRAY, 4, 1, d2=.17, flat_=.5) for s in (1, -1)]
    join(name, shell, knot, tie, tint="blue")
    patterns(name, dome, table, (0, .04, -.25))
    bpy.data.objects.remove(dome)
    finish(name)


def head_mirror():
    name = "Wear_HeadMirror"
    begin(name)
    n = 22
    table = [(-.13, .79, 0), (.10, .79, .01), (.29, .63, .02), (.41, .34, .02)]
    shell = loft(round_rings(table, n), WHITE, high=.44, angle=70)
    dome = copy(shell)
    join(name, shell, tint="orange")
    pad = loft(round_rings([(-.33, .72, 0), (-.28, .825, 0), (-.15, .825, 0), (-.10, .77, 0)], n), "white", angle=70)
    # mirror: a shallow bowl with a rim and a hole, on a ball joint
    bowl = lathe([(0, -.06), (.41, .0), (.44, .06), (.39, .09), (.23, .015), (.075, -.015), (0, -.017)], (0, 0, 0), "steel", 18)
    layer = bowl.data.color_attributes["Col"]
    for p in bowl.data.polygons:
        r, up = math.hypot(p.center.x, p.center.y), p.normal.z > .3
        c = "ink" if r < .055 and up else "glass" if up and r < .33 else mix("steel", "steeldark", .45) if r > .38 else None
        if c:
            for i in p.loop_indices:
                layer.data[i].color_srgb = (*rgb(c), 1)
    move(bowl, (0, -.99, .17), (72, 0, 0))
    mount = [rbox((.30, .10, .2), (0, -.835, -.20), "steeldark", 0), ball(.17, (0, -.92, -.06), "ink", 6, 4)]
    join(f"{name}_Details", pad, bowl, mount)
    patterns(name, dome, table, (0, 0, -.3), reach=58)
    bpy.data.objects.remove(dome)
    finish(name)


def tall_cap():
    name = "Wear_TallCap"
    begin(name)
    n = 28
    table = [(-.03, .73, 0), (.58, .80, .02), (.82, .95, .03), (1.03, 1.0, .04), (1.25, .82, .05), (1.40, .44, .05)]
    wave = {1: .065, 2: .04, 3: .015}
    shell = loft(round_rings(table, n, lambda i, j: 1 + wave.get(i, 0) * (1 if j % 2 else -1)), lambda i, j: SOFT if i < 2 and j % 2 else WHITE, high=1.44, angle=80)
    dome = copy(shell)
    ring = loft(round_rings([(-.32, .79, 0), (-.05, .81, 0), (-.01, .73, 0)], n), GRAY, angle=70)
    join(name, shell, ring, tint="pink")
    love = slab(heart_outline(.26, 12), -.78, -.85, "white", .02, (0, 0, -.17), puff=.015)
    join(f"{name}_Details", love)
    patterns(name, dome, table, (0, .03, .6), reach=57)
    bpy.data.objects.remove(dome)
    finish(name)


if __name__ == "__main__":
    doctor_suit()
    scrub_cap()
    head_mirror()
    tall_cap()
