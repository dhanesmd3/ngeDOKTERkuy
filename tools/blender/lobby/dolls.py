"""The six throwing dolls of the Lobby: soft suits, vinyl heads, faces that lie on the skin like printed vinyl.

Pivot = middle of the body, seat at z -.95, head center near z +.84, feet and face to -Y.
Run with names behind "--" to build only those: ... --python tools/blender/lobby/dolls.py -- Item_DollCool
"""
import math
import sys
from pathlib import Path

import bmesh
import bpy
from mathutils import Matrix, Vector, noise
from mathutils.bvhtree import BVHTree

sys.path.insert(0, str(Path(__file__).resolve().parent))
from kit import (_obj, ball, begin, bend, finish, flat, fuse, heart_outline, join, lathe, mix,  # noqa: E402
                 modifier, move, paint, rgb, soften, spline, tris, tube)

HEAD = Vector((0, 0, .83))
UP, FRONT = Matrix.Identity(3), Matrix.Rotation(math.radians(90), 3, "X")  # where the pole of a shell points: +Z, -Y
DARK, MOUTH = "line", "#6E2A45"
rad, sin, cos = math.radians, math.sin, math.cos


# ---------------------------------------------------------------- surfaces

def skull(d):
    """Point of the head in direction d: wide, low heavy cheeks, high round forehead."""
    d = d.normalized()
    cheek = Vector((abs(d.x), d.y, d.z)).angle(Vector((.66, -.62, -.42)))
    chin = d.angle(Vector((0, -.8, -.75)))
    k = 1 + .085 * math.exp(-(cheek / .5) ** 2) + .02 * math.exp(-(chin / .3) ** 2)
    if d.z < 0:  # fuller jaw than an egg
        k *= (math.hypot(d.x, d.y) ** 2.5 + abs(d.z) ** 2.5) ** -.4
    return Vector((d.x * .68, d.y * (.6 if d.y < 0 else .62), d.z * (.62 if d.z > 0 else .57))) * k


def shell(thetas, off=0, color="white", sides=20, pole=UP, angle=80, base=skull):
    """Rings on the skull around `pole`. thetas: angle from the pole per ring (degrees), a number or a function of the
    azimuth (0 = front, 90 = the doll's left). off: thickness over the skull, number or fn(azimuth, ring index)."""
    bm = bmesh.new()
    rings = []
    for k, th in enumerate(thetas):
        ring = []
        for i in range(sides):
            az = 360 * i / sides
            t = rad(th(az) if callable(th) else th)
            d = pole @ Vector((sin(rad(az)) * sin(t), -cos(rad(az)) * sin(t), cos(t)))
            o = off(az, k) if callable(off) else off
            ring.append(HEAD + base(d) + d * o)
            if t < 1e-4:
                break
        rings.append([bm.verts.new(p) for p in ring])
    for k, (a, b) in enumerate(zip(rings, rings[1:])):
        for i in range(sides):
            j = (i + 1) % sides
            q = [a[i % len(a)], b[i % len(b)], b[j % len(b)], a[j % len(a)]]
            f = bm.faces.new([v for n, v in enumerate(q) if v not in q[:n]])
            f.material_index = k
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
    f = max(bm.faces, key=lambda f: (f.calc_center_median() - HEAD).length)
    if f.normal.dot(f.calc_center_median() - HEAD) < 0:
        bmesh.ops.reverse_faces(bm, faces=bm.faces[:])
    o = _obj(bm, "white", angle=angle)
    if isinstance(color, (list, tuple)) and not isinstance(color[0], (int, float)):
        by_face(o, lambda p: color[min(p.material_index, len(color) - 1)])
    else:
        paint(o, color)
    for p in o.data.polygons:
        p.material_index = 0
    return o


def by_face(o, pick):
    layer = o.data.color_attributes["Col"]
    for p in o.data.polygons:
        c = (*rgb(pick(p)), 1)
        for i in p.loop_indices:
            layer.data[i].color_srgb = c
    return o


class Skin:
    """A finished surface on which patches and lines are laid."""

    def __init__(self, *objs):
        verts, faces = [], []
        for o in flat(objs):
            n = len(verts)
            verts += [v.co.copy() for v in o.data.vertices]
            faces += [[i + n for i in p.vertices] for p in o.data.polygons]
        self.tree = BVHTree.FromPolygons(verts, faces)

    def spot(self, center, direction):
        """Frame where a ray from outside towards `center` hits: position, normal, right, up (seen from outside)."""
        d = Vector(direction).normalized()
        p, n = self.tree.ray_cast(Vector(center) + d * 4, -d)[:2]
        n = (n + d).normalized()  # a coarse surface: average with the ray
        right = Vector((0, 0, 1)).cross(n).normalized() if abs(n.z) < .95 else Vector((1, 0, 0))
        return p, n, right, n.cross(right)

    def put(self, frame, u, v, lift):
        p, n, r, up = frame
        q = p + r * u + up * v
        hit = self.tree.ray_cast(q + n * .6, -n, 1.3)[0]
        return (hit or q) + n * lift


def face_at(az, el):
    a, e = rad(az), rad(el)
    return HEAD, (sin(a) * cos(e), -cos(a) * cos(e), sin(e))


def turn(pts, deg):
    c, s = cos(rad(deg)), sin(rad(deg))
    return [(x * c - y * s, x * s + y * c) for x, y in pts]


def oval(w, h, n=12, power=2.0, at=(0, 0), roll=0):
    """Oval; power > 2 = squarer."""
    e = 2 / power
    pts = [(math.copysign(abs(cos(t)) ** e, cos(t)) * w / 2, math.copysign(abs(sin(t)) ** e, sin(t)) * h / 2)
           for t in (2 * math.pi * (i + .5) / n for i in range(n))]
    return [(x + at[0], y + at[1]) for x, y in turn(pts, roll)]


def patch(skin, frame, outline, color, lift=.035, rim=.006, rings=((.72, 1),), at=(0, 0), colors=None):
    """A soft raised shape lying on the skin. rings: (scale of the outline, share of the lift). colors: per band, outside first."""
    cx = sum(p[0] for p in outline) / len(outline)
    cy = sum(p[1] for p in outline) / len(outline)
    bm = bmesh.new()
    n = len(outline)
    area = sum(outline[i][0] * outline[(i + 1) % n][1] - outline[(i + 1) % n][0] * outline[i][1] for i in range(n))
    if area < 0:
        outline = outline[::-1]
    levels = [(1, rim)] + [(s, rim + (lift - rim) * k) for s, k in rings]
    grid = [[bm.verts.new(skin.put(frame, at[0] + cx + (x - cx) * s, at[1] + cy + (y - cy) * s, h)) for x, y in outline] for s, h in levels]
    for k, (a, b) in enumerate(zip(grid, grid[1:])):
        for i in range(n):
            bm.faces.new((a[i], a[(i + 1) % n], b[(i + 1) % n], b[i])).material_index = k
    mid = bm.verts.new(skin.put(frame, at[0] + cx, at[1] + cy, lift))
    for i in range(n):
        bm.faces.new((grid[-1][i], grid[-1][(i + 1) % n], mid)).material_index = len(grid) - 1
    o = _obj(bm, color, angle=85)
    if colors:
        by_face(o, lambda p: colors[p.material_index])
    for p in o.data.polygons:
        p.material_index = 0
    return o


def line(skin, frame, pts, w, color=DARK, lift=.03, steps=3, taper=.45, closed=False, rim=.004):
    """A drawn line with a soft ridge. taper: width at both ends compared with the middle."""
    path = [(p.x, p.y) for p in spline([(x, y, 0) for x, y in pts], steps, closed)] if steps > 1 and len(pts) > 2 else pts
    n = len(path)
    bm = bmesh.new()
    rows = []
    for i, (x, y) in enumerate(path):
        a, b = path[i - 1] if i or closed else path[i], path[(i + 1) % n] if i < n - 1 or closed else path[i]
        dx, dy = b[0] - a[0], b[1] - a[1]
        k = math.hypot(dx, dy) or 1
        t = 1 if closed else 1 - (1 - taper) * abs(2 * i / (n - 1) - 1) ** 2.5
        ox, oy = -dy / k * w / 2 * t, dx / k * w / 2 * t
        rows.append([bm.verts.new(skin.put(frame, x + ox * s, y + oy * s, lift if s == 0 else rim)) for s in (-1, 0, 1)])
    for a, b in list(zip(rows, rows[1:])) + ([(rows[-1], rows[0])] if closed else []):
        for s in (0, 1):
            bm.faces.new((a[s], b[s], b[s + 1], a[s + 1]))
    return _obj(bm, color, angle=85)


def aim(o, at, direction, roll=0):
    """Puts a lathe that grows along +Z at `at`, growing towards `direction`."""
    q = Vector(direction).normalized().to_track_quat("Z", "Y")
    o.data.transform(Matrix.Translation(at) @ q.to_matrix().to_4x4() @ Matrix.Rotation(rad(roll), 4, "Z"))
    return o


def bands(profile, colors, sides, squash=1.0):
    """Open lathe with one color per band."""
    o = lathe(profile, color="white", sides=sides, angle=80)
    zs = [z for _, z in profile]

    def pick(p):
        z = p.center.z
        for k in range(len(zs) - 1):
            if z < max(zs[k], zs[k + 1]) + 1e-4:
                return colors[k]
        return colors[-1]
    by_face(o, pick)
    return move(o, scale=(squash, 1, 1))


# ---------------------------------------------------------------- body

ARM = .33


class Body:
    """Suit with arms and legs melted together, plus hands and booties. arms/legs: points for the right and left side."""

    def __init__(self, suit, skin, cuff, shoe, arms, count=258, belly=1.0, legs=None, plump=1.0, melt=True, hand=1.0, neck=.03):
        self.suit = suit
        legs = legs or [[(s * .2, .02, -.6), (s * .31, -.36, -.68)] for s in (-1, 1)]
        core = [ball((.84 * plump, .72, .95), (0, .03, -.15), suit), ball((1.08 * plump, .98, .76), (0, .07, -.55), suit),
                ball((1.04 * plump, .92 * belly, .84), (0, -.1, -.4), suit), ball((.72, .6, .5), (0, neck, .24), suit)]
        for leg in legs:
            core += [tube(leg, .4, suit, 12, 1, d2=.3), ball((.5, .3, .5), Vector(leg[0]).lerp(Vector(leg[1]), .62), suit)]  # a fold above the ankle
        for arm in arms if melt else []:
            core += [tube(arm, ARM + .03, suit, 12, 4, d2=ARM - .1), ball(ARM, arm[0], suit, 12, 8), ball(ARM + .07, Vector(arm[-2]).lerp(Vector(arm[-1]), .5), suit, 12, 8)]
        soft = fuse(core, 10 ** 6, suit, voxel=.04, smooth=6)
        bm = bmesh.new()
        bm.from_mesh(soft.data)
        bmesh.ops.bisect_plane(bm, geom=bm.verts[:] + bm.edges[:] + bm.faces[:], plane_co=(0, 0, .44), plane_no=(0, 0, 1), clear_outer=True)  # inside the head
        bm.to_mesh(soft.data)
        bm.free()
        self.tree = BVHTree.FromPolygons([v.co.copy() for v in soft.data.vertices], [p.vertices[:] for p in soft.data.polygons])
        self.normals = [p.normal.copy() for p in soft.data.polygons]
        self.vert_normals = [v.normal.copy() for v in soft.data.vertices]
        self.poly_verts = [p.vertices[:] for p in soft.data.polygons]
        self.points = [v.co.copy() for v in soft.data.vertices]
        modifier(soft, "DECIMATE", decimate_type="COLLAPSE", ratio=count / tris(soft))
        self.mesh = soften(soft, 90)
        paint(self.mesh, suit)
        self.skin = Skin(self.mesh)
        self.parts = [self.mesh]
        for arm in arms:
            a, b = Vector(arm[-2]), Vector(arm[-1])
            way = (b - a).normalized()
            if not melt:
                self.parts.append(horn([(*arm[0], .34), (*arm[1], .34), (*arm[2], .29), (*arm[3], .22)], 7, suit, 3, tip=False, up=(0, 0, 1)))
            pr = [(.13, -.04), (.19, .03), (.13, .1), (.165, .2), (.13, .31), (0, .36)]
            self.parts.append(aim(move(bands(pr, [cuff, cuff, skin, skin, skin], 9), scale=hand), b - way * .03, way, 22))
        for leg in legs:
            a, b = Vector(leg[-2]), Vector(leg[-1])
            s = 1 if b.x > 0 else -1
            way = Vector((s * .16, -1, .16))
            pr = [(.13, -.14), (.24, .01), (.175, .09), (.24, .16), (.25, .26), (.19, .35), (0, .385)]
            self.parts.append(aim(bands(pr, [shoe] * 6, 11, .9), b, way))
        self.legs = legs

    def at(self, az, z):
        """Spot on the belly or back at height z."""
        a = rad(az)
        return self.skin.spot((0, 0, z), (sin(a), -cos(a), 0))

    def sole(self, side):
        """Skin and frame of a bootie's sole."""
        o = self.parts[-1 if side > 0 else -2]
        b = Vector(self.legs[1 if side > 0 else 0][-1])
        way = Vector((side * .16, -1, .16)).normalized()
        s = Skin(o)
        return s, s.spot(b + way * .2, way)

    def button(self, az, z, color, d=.13):
        return patch(self.skin, self.at(az, z), oval(d, d, 6), color, .06, rings=((.8, .85),))

    def seam(self, az, z0, z1, color, w=.055, n=6, lift=.055):
        f = self.at(az, (z0 + z1) / 2)
        return line(self.skin, f, [(0, (z0 - z1) / 2 + (z1 - z0) * i / n) for i in range(n + 1)], w, color, lift, 1, 1, rim=.032)

    def smooth(self, name):
        """The melted shape gets the normals of the fine version, so few triangles still look soft."""
        o = bpy.data.objects[name]
        mesh, want = o.data, rgb(self.suit)
        layer = mesh.color_attributes["Col"]
        normals = [Vector(n.vector) for n in mesh.corner_normals]
        for p in mesh.polygons:
            if max(abs(a - b) for a, b in zip(layer.data[p.loop_start].color_srgb, want)) > .01:
                continue
            hits = [self.tree.find_nearest(mesh.vertices[v].co) for v in p.vertices]
            if any(h[0] is None or h[3] > .05 for h in hits):
                continue
            for li, h in zip(p.loop_indices, hits):
                vs = self.poly_verts[h[2]]
                w = [1 / (.002 + (self.points[v] - h[0]).length) for v in vs]
                n = sum((self.vert_normals[v] * k for v, k in zip(vs, w)), Vector()).normalized()
                if n.dot(p.normal) > .3:
                    normals[li] = n
        mesh.normals_split_custom_set([n[:] for n in normals])


# ---------------------------------------------------------------- faces

def both_sides(fn):
    return [fn(-1), fn(1)]


def flip(pts, s):
    return [(x * s, y) for x, y in pts]


def ears(skin, tone, z=-.06):
    inner = mix(tone, "#A85A48", .28)
    out = []
    for s in (-1, 1):
        e = lathe([(.13, -.2), (.165, .02), (.1, .06), (0, .0)], color=tone, sides=8, angle=80)
        by_face(e, lambda p: inner if p.center.z > .015 and Vector((p.center.x, p.center.y)).length < .08 else tone)
        out.append(aim(move(e, scale=(1, 1.15, 1)), HEAD + Vector((s * .7, .02, z)), (s, -.55, .05)))
    return out


def cheeks(skin, az=43, el=-22, w=.25, h=.17, color="blush"):
    return both_sides(lambda s: patch(skin, skin.spot(*face_at(s * az, el)), oval(w, h, 12), color, .042, .026, ()))


def crescent(w, h, at, n=8):
    """The warm lower part of an iris."""
    low = [(cos(t) * w / 2 + at[0], sin(t) * h / 2 + at[1]) for t in (rad(200 + 140 * i / n) for i in range(n + 1))]
    return low + [(at[0] + w * .2, at[1] - h * .27), (at[0] - w * .2, at[1] - h * .27)]


def nose(skin, tone, el=-11, w=.13):
    return patch(skin, skin.spot(*face_at(0, el)), oval(w, w * .78, 8), mix(tone, "#C4705A", .3), .06, rings=((.7, .8),))


def big_eyes(skin, az=25, el=-4, w=.3, h=.38, iris="#7A4A2A", white=True, look=(0, 0), top=1.0, slant=0):
    """Sclera, dark pupil, warm lower half and two lights. top < 1 lowers the lid, slant tips it inwards (degrees)."""
    out = []
    for s in (-1, 1):
        f = skin.spot(*face_at(s * az, el))

        def lid(pts):
            return [(x, min(y, h * (top - .5) + math.tan(rad(slant)) * x * s)) for x, y in pts]
        if white:
            out.append(patch(skin, f, lid(oval(w * 1.24, h * 1.16, 18)), "white", .036, .016, rings=()))
        out.append(patch(skin, f, lid(oval(w, h, 18, at=look)), "ink", .062, .03, ()))
        out.append(patch(skin, f, lid(crescent(w * .8, h * .8, look)), iris, .068, .054, ()))
        out.append(patch(skin, f, oval(w * .4, h * .36, 11, at=(look[0] + w * .14, look[1] + min(h * .22, h * (top - .74)))), "white", .084, .066, ()))
        out.append(patch(skin, f, oval(w * .18, h * .15, 7, at=(look[0] - w * .2, look[1] - h * .14)), "white", .08, .066, ()))
    return out


def hair_edge(front, side, back, dip=0, part=0):
    """Hairline as angle from the crown: front, over the ears, neck. dip = little point at the parting."""
    def fn(az):
        a = abs((az + 180) % 360 - 180)
        base = front + (side - front) * min(1, a / 80) ** 1.6 if a < 80 else side + (back - side) * (1 - cos(math.pi * (a - 80) / 100)) / 2
        return base + dip * math.exp(-((az - part + 180) % 360 - 180) ** 2 / 300)
    return fn


def skullcap(edge, thick=.05, color="line", sides=18, puff=None):
    """Hair or hat body that ends in a round edge along `edge`."""
    steps = (0, .4, .72, .93, 1.0)
    share = (1, 1, 1, .85, -.2)
    return shell([0] + [(lambda az, t=t: edge(az) * t) for t in steps[1:]],
                 lambda az, k: thick * share[k] + (puff(az, steps[k]) if puff and 0 < k < 4 else 0), color, sides)


def face_shell(edge, tone, sides=18):
    """Visible part of the head below the hairline."""
    ts = (0, .17, .34, .52, .7, .86)
    low = [(lambda az, t=t: edge(az) - 9 + (180 - edge(az) + 9) * t) for t in ts]
    o = shell(low + [180], 0, tone, sides)
    return o


def tilt(objs, roll=0, nod=0, yaw=0):
    """Tips the finished head on its neck."""
    m = Matrix.Translation((0, 0, .35)) @ (Matrix.Rotation(rad(yaw), 4, "Z") @ Matrix.Rotation(rad(roll), 4, "Y") @ Matrix.Rotation(rad(nod), 4, "X")) @ Matrix.Translation((0, 0, -.35))
    for o in flat(objs):
        o.data.transform(m)
    return objs


def unseen(objs, rays=120):
    """Takes away the faces nobody can see: under hats, inside sleeves, below the pupils."""
    objs = flat(objs)
    tree = Skin(objs).tree
    gold = math.pi * (3 - math.sqrt(5))
    dirs = [Vector((cos(i * gold) * math.sqrt(1 - z * z), sin(i * gold) * math.sqrt(1 - z * z), z)) for i, z in ((i, 1 - 2 * (i + .5) / rays) for i in range(rays))]
    for o in objs:
        bm = bmesh.new()
        bm.from_mesh(o.data)
        bm.normal_update()
        gone = []
        for f in bm.faces:
            c = f.calc_center_median()
            spots = [c, *[c.lerp(v.co, .88) for v in f.verts], *[c.lerp((e.verts[0].co + e.verts[1].co) / 2, .88) for e in f.edges]]
            out = [d for d in dirs if d.dot(f.normal) > .02]
            if all(sum(tree.ray_cast(p + f.normal * .004, d)[0] is None for d in out) < len(out) * .035 for p in spots):  # a crack does not count
                gone.append(f)
        bmesh.ops.delete(bm, geom=gone, context="FACES")
        bm.to_mesh(o.data)
        bm.free()


def done(name, body, *parts):
    unseen([body.parts, parts])
    join(name, body.parts, *parts)
    body.smooth(name)
    return finish(name)


def pompom(d, at, color, sides=9, rings=6, seed=1, rough=.16):
    o = ball(d, (0, 0, 0), color, sides, rings)
    bend(o, lambda v: v * (1 + rough * noise.noise(v * 9 / d * .6 + Vector((seed, 0, 0)))))
    return move(o, at)


def horn(points, sides=8, color="white", steps=2, squash=1.0, tip=True, up=(0, 1, 0), phase=.5, base=(), closed=False):
    """Soft pipe with its own width at every point (x, y, z, width): curls, ears, cap tips.
    base: functions azimuth -> point for rings below the pipe, which must start upright."""
    path = spline(points, steps) if steps > 1 else [Vector(p) for p in points]
    pos = [Vector(p[:3]) for p in path]
    bm = bmesh.new()
    rings = []
    for i, p in enumerate(pos):
        way = (pos[min(i + 1, len(pos) - 1)] - pos[max(i - 1, 0)]).normalized()
        u = (Vector(up) - way * way.dot(Vector(up))).normalized()
        side = way.cross(u)
        w = path[i][3] / 2
        rings.append([bm.verts.new(p + side * cos(t) * w + u * sin(t) * w * squash) for t in (2 * math.pi * (k + phase) / sides for k in range(sides))])
    for fn in reversed(base):  # vertex angle t looks to azimuth -t - 90
        rings.insert(0, [bm.verts.new(fn(-360 * (k + phase) / sides - 90)) for k in range(sides)])
    if closed:
        bm.faces.new(rings[0])
    for n, (a, b) in enumerate(zip(rings, rings[1:])):  # face index = ring * 100 + side, for by_face
        for i in range(sides):
            bm.faces.new((a[i], a[(i + 1) % sides], b[(i + 1) % sides], b[i])).material_index = n * 100 + i
    if tip:
        way = (pos[-1] - pos[-2]).normalized()
        v = bm.verts.new(pos[-1] + way * path[-1][3] * .3)
        for i in range(sides):
            bm.faces.new((rings[-1][i], rings[-1][(i + 1) % sides], v)).material_index = len(rings) * 100 + i
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
    return _obj(bm, color, angle=80)


def collar(body, low, color, sides=13, lift=.05, top=.42):
    """Flat collar on the shoulders. low: height of its lower edge for an azimuth (0 = front, 180 = back)."""
    bm = bmesh.new()
    rows = []
    for i in range(sides):
        az = 360 * i / sides
        z = low(((az + 180) % 360) - 180)
        row = []
        for h, off in ((top, lift), (z + .035, lift + .03), (z, .01)):
            p, n, *_ = body.at(az, h)
            q = p + Vector((n.x, n.y, 0)).normalized() * off
            k = min(1, (.5 + off) / math.hypot(q.x, q.y))
            row.append(bm.verts.new((q.x * k, q.y * k, h)))
        rows.append(row)
    for a, b in zip(rows, rows[1:] + rows[:1]):
        for k in (0, 1):
            bm.faces.new((a[k], a[k + 1], b[k + 1], b[k]))
    return _obj(bm, color, angle=85)


def flaps(front=.12, back=.2, notch=.14, wide=16):
    """Lower edge of a round collar with an opening in front."""
    return lambda a: front + (back - front) * min(1, abs(a) / 90) + notch * math.exp(-(a / wide) ** 2)


def brim(edge, w=9, thick=.1, color="yellow", sides=20):
    """Rolled rim of a hat along `edge`, w degrees wide to both sides."""
    return shell([lambda az: edge(az) - w, lambda az: edge(az) - w * .7, edge, lambda az: edge(az) + w * .7, lambda az: edge(az) + w],
                 lambda az, k: (.02, thick * .75, thick, thick * .75, -.02)[k], color, sides)


def flap(body, color, dot):
    """The buttoned seat of a sleepsuit."""
    f = body.at(180, -.42)
    return [line(body.skin, f, [(-.3, -.15), (-.31, -.04), (-.27, .07), (-.13, .12), (.13, .12), (.27, .07), (.31, -.04), (.3, -.15)], .055, color, .04, 1, 1, rim=.015),
            *[body.button(180 + a, -.36, dot, .12) for a in (-22, 22)]]


def soles(body, color, paw=False):
    """Hearts or paw pads under both feet."""
    out = []
    for k in (-1, 1):
        s, f = body.sole(k)
        if paw:
            out += [patch(s, f, oval(.2, .16, 7, at=(0, -.05)), color, .03, .012, ()), *[patch(s, f, oval(.08, .09, 5, at=(x, y)), color, .03, .012, ()) for x, y in ((-.1, .08), (0, .12), (.1, .08))]]
        else:
            out.append(patch(s, f, heart_outline(.24, 12), color, .035, .015, ()))
    return out


def heart_patch(body, az, z, w, color, lift=.05):
    return patch(body.skin, body.at(az, z), heart_outline(w, 12), color, lift, rings=((.8, .9),))


def arms_of(right, left, x=.34, z=.08):
    return [[(-x, .02, z), *right], [(x, .02, z), *left]]


# ---------------------------------------------------------------- the six

def sleepy():
    n, tone = "Item_DollSleepy", "skin1"
    begin(n)
    b = Body("lilac", tone, "white", "purple", arms_of([(-.55, -.12, -.12), (-.6, -.32, -.3)], [(.54, -.16, -.1), (.46, -.44, -.24)]), count=186)
    edge = hair_edge(52, 70, 84)
    head = face_shell(edge, tone)
    s = Skin(head)
    eyes = []
    for k in (-1, 1):
        f = s.spot(*face_at(k * 25, -6))
        eyes += [line(s, f, flip([(-.15, .05), (-.08, -.035), (.02, -.055), (.11, -.02), (.17, .06)], k), .08, lift=.04, steps=2),
                 line(s, f, flip([(.13, 0), (.21, -.03)], k), .05, steps=1), line(s, f, flip([(.06, -.035), (.12, -.1)], k), .05, steps=1),
                 line(s, f, flip([(-.1, .2), (-.03, .235), (.04, .235), (.11, .195)], k), .05, mix(DARK, tone, .35), steps=1)]
    f = s.spot(*face_at(0, -30))
    dummy = [patch(s, f, oval(.4, .27, 12, 2.4), "blue", .1, .03, rings=((.85, .8),)), patch(s, f, oval(.17, .17, 8), "yellow", .16, .08, ((.8, .9),))]
    p, nn, r, u = f
    dummy.append(tube([p + nn * .13 + r * x + u * y + nn * z for x, y, z in ((-.08, 0, 0), (-.14, -.08, .02), (-.08, -.18, .03), (.08, -.18, .03), (.14, -.08, .02), (.08, 0, 0))], .055, "yellow", 4, 1, caps=False))
    on = lambda t, o: lambda az: HEAD + (d := skull(Vector((sin(rad(az)) * sin(rad(edge(az) * t)), -cos(rad(az)) * sin(rad(edge(az) * t)), cos(rad(edge(az) * t)))))) + d.normalized() * o  # noqa: E731
    cap = horn([(0, .04, 1.4, .92), (.04, .05, 1.58, .68), (.24, .07, 1.7, .48), (.5, .06, 1.66, .36), (.72, .04, 1.46, .25), (.8, .02, 1.2, .15)], 9, "purple", 2, tip=False, base=(on(1, .04), on(.8, .07)))
    by_face(cap, lambda p: mix("purple", "lilac", .4) if p.material_index // 100 in (3, 6, 9) else "purple")
    parts = [head, ears(s, tone), cheeks(s, 45, -24), nose(s, tone, -13), eyes, dummy, cap, brim(edge, 9, .1, "white", 14), pompom(.29, (.81, 0, 1.1), "yellow", 9, 5)]
    done(n, b, tilt(parts, 6), b.button(0, -.05, "yellow"), b.button(0, -.3, "yellow"), collar(b, flaps(), "white"), flap(b, "purple", "yellow"))


def laugh():
    n, tone, hair = "Item_DollLaugh", "skin4", "#4A2C1E"
    begin(n)
    b = Body("yellow", tone, "white", "orange", arms_of([(-.58, -.1, .1), (-.74, -.3, .3)], [(.58, -.1, .1), (.74, -.28, .33)]), belly=1.08, count=300)
    edge = hair_edge(36, 66, 100, 8)
    head = face_shell(edge, tone)
    s = Skin(head)
    face = []
    for k in (-1, 1):
        f = s.spot(*face_at(k * 27, 0))
        face += [line(s, f, flip([(-.15, .13), (.13, 0), (-.15, -.11)], -k), .085, lift=.045, steps=1, taper=.6),
                 line(s, f, flip([(-.1, .25), (.0, .28), (.1, .24)], k), .06, hair, steps=2)]
    f = s.spot(*face_at(0, -24))
    lips = [(-.26, .11), (-.13, .125), (0, .13), (.13, .125), (.26, .11), (.255, 0), (.2, -.11), (.11, -.18), (0, -.2), (-.11, -.18), (-.2, -.11), (-.255, 0)]
    face += [patch(s, f, lips, MOUTH, .026, .034, ((.86, 1),), colors=[DARK, MOUTH, MOUTH]), patch(s, f, oval(.28, .13, 8, at=(0, -.105)), "#F28BA6", .045, .03, rings=()),
             patch(s, f, [(-.02, .1), (.11, .1), (.105, .03), (.08, .01), (.01, .01), (-.015, .03)], "white", .06, .035)]
    curl = horn([(.0, .02, 1.4, .3), (.02, -.02, 1.6, .22), (.14, -.04, 1.72, .19), (.26, -.05, 1.62, .15), (.2, -.06, 1.52, .1)], 9, hair, 2)
    parts = [head, ears(s, tone), cheeks(s, 47, -18), nose(s, tone, -9), face, skullcap(edge, .05, hair), curl]
    done(n, b, tilt(parts, -4, -3), heart_patch(b, 0, -.3, .38, "heart"), flap(b, "orange", "white"), soles(b, "yellow"), collar(b, flaps(notch=0), "white"))


def brave():
    n, tone, hair = "Item_DollBrave", "skin5", "#33201A"
    begin(n)
    b = Body("gown", tone, "white", "blue", arms_of([(-.62, -.04, -.1), (-.5, -.3, -.26)], [(.6, -.12, .02), (.72, -.32, .22)]), count=190, neck=.08)
    edge = hair_edge(47, 74, 102, -6)
    head = face_shell(edge, tone)
    s = Skin(head)
    face = big_eyes(s, 25, -5)
    for k in (-1, 1):
        f = s.spot(*face_at(k * 25, 17))
        face.append(line(s, f, flip([(-.12, -.04), (.02, .03), (.13, .01)], k), .07, "#22120E", steps=2))
    f = s.spot(*face_at(0, -30))
    face.append(line(s, f, [(-.16, .035), (-.06, -.035), (.06, -.035), (.18, .06)], .075, "#22120E", steps=2))
    nub = nose(s, tone, -14)
    cap = skullcap(edge, .055, hair, puff=lambda az, t: -.045 if az == 0 else 0)
    s = Skin(head, cap)
    f = s.spot(*face_at(-15, 38))
    face += [patch(s, f, oval(.5, .2, 12, 4, roll=14), "amber", .05, .02), patch(s, f, oval(.2, .2, 8, 6, roll=14), "cream", .075, .045)]
    buns = []
    for k in (-1, 1):
        at = HEAD + Vector((k * .46, .1, .5))
        buns += [aim(lathe([(.17, -.03), (.27, .01), (.285, .07), (.2, .115)], color="yellow", sides=10, angle=80), at, (k * .7, 0, .7)),
                 aim(ball(.55, (0, 0, .26), hair, 10, 6), at, (k * .7, 0, .7))]
    parts = [head, ears(s, tone), cheeks(s, 47, -24, color=mix("blush", tone, .25)), nub, face, cap, buns]
    done(n, b, tilt(parts, -3, -3), heart_patch(b, 20, -.24, .24, "heart"), b.seam(180, -.56, .2, "white", .05, 2), collar(b, flaps(.1), "white"))


def cool():
    n, tone, hair = "Item_DollCool", "skin2", "amber"
    begin(n)
    b = Body("blue", tone, "white", "bluedark", arms_of([(-.62, -.04, -.12), (-.48, -.32, -.3)], [(.58, -.14, -.02), (.68, -.4, .06)]), plump=.97, count=240, neck=.08)
    edge = hair_edge(38, 68, 98)
    head = face_shell(edge, tone)
    s = Skin(head)
    face = []
    for k in (-1, 1):
        f = s.spot(*face_at(k * 27, -1))
        face += [patch(s, f, flip(oval(.46, .37, 12, 2.7, at=(0, 0), roll=-4), k), "ink", .115, .01, ((.98, .95), (.84, 1)), colors=["orange", "orange", "ink", "ink"]),
                 line(s, f, [(-.12, -.02), (-.02, .1)], .06, "glass", .135, 1, 1, rim=.118),
                 tube([HEAD + Vector((k * .5, -.5, .0)), HEAD + Vector((k * .73, .0, .03))], .08, "orange", 5, 1, caps=False)]
    f = s.spot(*face_at(0, 1))
    face.append(line(s, f, [(-.09, 0), (0, .02), (.09, 0)], .09, "orange", .12, 1, 1, rim=.05))
    f = s.spot(*face_at(2, -32))
    face += [line(s, f, [(-.14, -.03), (-.01, -.05), (.11, .005), (.21, .125)], .08, steps=3)]
    quiff = [horn([(-.42, -.22, 1.24, .2), (-.3, -.42, 1.42, .4), (.02, -.44, 1.62, .46), (.38, -.3, 1.72, .3), (.6, -.2, 1.86, .06)], 8, hair, 2, closed=True),
             horn([(-.44, .0, 1.3, .24), (-.26, -.1, 1.52, .44), (.08, -.1, 1.68, .44), (.42, -.02, 1.66, .22), (.58, .04, 1.72, .05)], 8, hair, 2, closed=True)]
    parts = [head, ears(s, tone), cheeks(s, 47, -27), nose(s, tone, -13), face, skullcap(edge, .05, hair), quiff]
    thumb = horn([(.71, -.52, .12, .15), (.71, -.54, .33, .13)], 6, tone, 1)
    done(n, b, tilt(parts, 5, -4), thumb, b.seam(0, -.68, .1, "yellow", .06), heart_patch(b, 180, -.2, .42, "yellow"), heart_patch(b, -21, -.2, .23, "yellow"), collar(b, flaps(.16), "orange"))


def bunny():
    n, tone, suit = "Item_DollBunny", "skin1", "#FFA9C6"
    begin(n)
    b = Body(suit, tone, "white", "white", arms_of([(-.56, -.2, -.02), (-.3, -.52, .0)], [(.56, -.2, -.02), (.3, -.52, .0)]), neck=.16)
    look = Matrix.Rotation(rad(95), 3, "X")
    head = shell([0, 16, 32, 48, 63], 0, tone, 18, look)
    s = Skin(head)
    hood = shell([180, 150, 122, 98, 78, 60], lambda az, k: .1, suit, 18, look)
    rim = shell([67, 63, 56, 52], lambda az, k: (.09, .15, .13, -.02)[k], "white", 18, look)
    face = big_eyes(s, 24, -6)
    f = s.spot(*face_at(0, -26))
    face += [line(s, f, [(-.15, .035), (-.08, -.03), (0, .03), (.08, -.03), (.15, .035)], .065, steps=2), patch(s, f, oval(.12, .11, 8, 4, at=(0, -.055)), "white", .06, .02),
             patch(s, s.spot(*face_at(0, -14)), [(-.08, .04), (0, .05), (.08, .04), (.04, -.03), (0, -.05), (-.04, -.03)], "heart", .06)]
    ear = lambda pts: by_face(o := horn(pts, 8, suit, 2, .4, phase=0), lambda p: "white" if p.material_index % 100 in (5, 6) else suit)  # noqa: E731
    long = [ear([(-.26, .1, 1.4, .2), (-.32, .1, 1.62, .32), (-.38, .1, 1.86, .34), (-.42, .1, 2.04, .16)]),
            ear([(.26, .1, 1.4, .2), (.36, .1, 1.66, .32), (.58, .06, 1.78, .33), (.82, .0, 1.62, .18)])]
    done(n, b, tilt([head, hood, rim, face, cheeks(s, 38, -25), long], -4), patch(b.skin, b.at(0, -.42), oval(.6, .6, 14), "white", .05), soles(b, "heart", True),
         pompom(.4, (0, .58, -.52), "white", 9, 6))


def grumpy():
    n, tone = "Item_DollGrumpy", "skin3"
    begin(n)
    b = Body("green", tone, "greenlight", "wood", [[(-.24, .0, .1), (-.58, -.2, -.06), (-.34, -.56, -.13), (.14, -.66, -.06)], [(.24, .0, .1), (.58, -.2, -.1), (.34, -.58, -.24), (-.1, -.68, -.24)]], melt=False, count=164)
    edge = hair_edge(54, 72, 84)
    head = face_shell(edge, tone)
    s = Skin(head)
    face = big_eyes(s, 25, -8, .3, .37, top=.74, slant=14)
    for k in (-1, 1):
        f = s.spot(*face_at(k * 25, 6))
        face.append(line(s, f, flip([(-.18, -.05), (0, .03), (.17, .06)], k), .12, lift=.07, steps=2, taper=.7))
    f = s.spot(*face_at(0, -32))
    face.append(line(s, f, [(-.15, -.06), (-.06, .025), (.06, .025), (.15, -.06)], .085, steps=2))
    hat = skullcap(edge, .09, "orange", 20, lambda az, t: .02 * (-1) ** round(az / 18) + .1 * (1 - t))
    by_face(hat, lambda p: "orange" if round(math.degrees(math.atan2(p.center.x, -p.center.y)) / 18 - .5) % 2 else mix("orange", "orangedark", .3))
    parts = [head, ears(s, tone), cheeks(s, 46, -22), nose(s, tone, -14), face, hat, brim(edge, 10, .13, "yellow", 18), pompom(.42, (0, .05, 1.68), "cream", 9, 6)]
    done(n, b, tilt(parts, 0, 5), collar(b, flaps(.17, .2, 0), "greenlight"))


BUILD = dict(Item_DollSleepy=sleepy, Item_DollLaugh=laugh, Item_DollBrave=brave, Item_DollCool=cool, Item_DollBunny=bunny, Item_DollGrumpy=grumpy)

if __name__ == "__main__":
    want = [a for a in (sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else [])] or list(BUILD)
    for key in want:
        BUILD[key]()
