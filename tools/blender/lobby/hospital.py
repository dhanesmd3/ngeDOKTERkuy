"""Front of the toy hospital: Lobby_Entrance (canopy, tree columns, door, reception) and Lobby_Tower (emblem, roof, fins, lift).

The flat walls and window bands stay Roblox parts (build/rs/hospital.mjs), so all measures here follow that file.
Lobby_Entrance: pivot = Roblox (0, 0, -45), so Blender y = -(Z + 45). Nothing above z 7 in front of y -1 (the level board hangs there).
Lobby_Tower:    pivot = Roblox (0, 29.5, -51); built in Roblox heights, y = -(Z + 51), and lowered by BASE at the end.
"""
import math
import sys
from pathlib import Path

import bmesh
from mathutils import Vector

sys.path.insert(0, str(Path(__file__).resolve().parent))
from kit import *  # noqa: E402,F403
from kit import _obj  # noqa: E402

BASE = 29.5
BED = "#7CCFC2"  # the soft teal of the walls that stay
LEAF, LEAF2 = "#5CB96B", "#7FD07F"
TILE = "#E3EFEC"
PINK = mix("heart", "pink", .45)
LITE = "#FFF3C4"
PANE = "#8CC6EA"
ORANGE = "#FF8A1C"
STAND = (90, 0, 0)  # drawn flat on the floor, then set upright facing -Y: (x, y, z) -> (x, -z, y)


# ---------------------------------------------------------------- helpers

def arc(cx, cy, r, a0, a1, seg):
    return [(cx + r * math.cos(math.radians(a0 + (a1 - a0) * i / seg)), cy + r * math.sin(math.radians(a0 + (a1 - a0) * i / seg)))
            for i in range(seg + 1)]


def rr(x0, x1, y0, y1, r, seg=3):
    """Rectangle with round corners, counterclockwise from the lower left. r: one number or (ll, lr, ur, ul)."""
    r = (r,) * 4 if isinstance(r, (int, float)) else r
    out = []
    for (cx, cy, a), q in zip(((x0, y0, 180), (x1, y0, 270), (x1, y1, 0), (x0, y1, 90)), r):
        if q:
            out += arc(cx + (q if cx == x0 else -q), cy + (q if cy == y0 else -q), q, a, a + 90, seg)
        else:
            out.append((cx, cy))
    return out


def outset(path, closed):
    """Outward direction (with miter) at every point of a counterclockwise path."""
    n, res = len(path), []
    for i in range(n):
        dirs = []
        for a, b in ((i - 1, i), (i, i + 1)):
            if closed or (a >= 0 and b < n):
                d = Vector(path[b % n]) - Vector(path[a % n])
                if d.length > 1e-6:
                    d.normalize()
                    dirs.append(Vector((d.y, -d.x)))
        m = dirs[0] if len(dirs) < 2 else (dirs[0] + dirs[1]) / max(.2, 1 + dirs[0].dot(dirs[1]))
        res.append(m)
    return res


def sweep(path, profile, colors="white", closed=True, top=False, bottom=False, angle=40, at=(0, 0, 0), rot=(0, 0, 0)):
    """Runs a profile [(out, z), ...] along a counterclockwise path [(x, y), ...]. Going up on the outside = faces outward.
    colors: one color, a list (one per profile step) or fn(step along the path, profile step). top/bottom: color of the lid."""
    out = outset(path, closed)
    bm = bmesh.new()
    rings = [[bm.verts.new((p[0] + o.x * q, p[1] + o.y * q, z)) for p, o in zip(path, out)] for q, z in profile]
    n, paints = len(path), []
    for k, (a, b) in enumerate(zip(rings, rings[1:])):
        for i in range(n if closed else n - 1):
            j = (i + 1) % n
            bm.faces.new((a[i], a[j], b[j], b[i]))
            paints.append(colors(i, k) if callable(colors) else colors[k] if isinstance(colors, list) else colors)
    if top:
        bm.faces.new(rings[-1])
        paints.append(top)
    if bottom:
        bm.faces.new(rings[0][::-1])
        paints.append(bottom)
    return move(tint_faces(_obj(bm, "white", angle=angle), paints), at, rot)


def tint_faces(o, paints):
    layer = o.data.color_attributes["Col"]
    for p, c in zip(o.data.polygons, paints):
        for i in p.loop_indices:
            layer.data[i].color_srgb = (*rgb(c), 1)
    return o


def faces(quads, color):
    """Loose flat faces from corner points, counterclockwise as seen from the visible side."""
    bm = bmesh.new()
    for q in quads:
        bm.faces.new([bm.verts.new(p) for p in q])
    return _obj(bm, color, smooth=False)


def front(x0, x1, z0, z1, y, color):
    return faces([[(x0, y, z0), (x1, y, z0), (x1, y, z1), (x0, y, z1)]], color)


def hide_back(objs, limit=.6):
    """Drops faces that look away from the square (+Y): nobody can get behind these pieces."""
    for o in flat(objs):
        bm = bmesh.new()
        bm.from_mesh(o.data)
        bm.normal_update()
        bmesh.ops.delete(bm, geom=[f for f in bm.faces if f.normal.y > limit], context="FACES")
        bm.to_mesh(o.data)
        bm.free()
    return objs


def floor(x0, x1, y0, y1, z, color):
    return faces([[(x0, y0, z), (x1, y0, z), (x1, y1, z), (x0, y1, z)]], color)


def box(size, at=(0, 0, 0), color="white", r=.1, rot=(0, 0, 0), **more):
    """rbox with one bevel step, smooth: 44 triangles."""
    return soften(rbox(size, at, color, r, 1, rot, **more), 60)


def bar(size, at, color, rot=0):
    """Box without back and ends hidden in other pieces: front and two sides, 6 triangles, turned around z."""
    w, d, h = (s / 2 for s in size)
    q = [[(-w, d, -h), (-w, -d, -h), (-w, -d, h), (-w, d, h)], [(-w, -d, -h), (w, -d, -h), (w, -d, h), (-w, -d, h)],
         [(w, -d, -h), (w, d, -h), (w, d, h), (w, -d, h)]]
    return move(faces(q, color), at, (0, 0, rot))


def chip(w, h, d, at=(0, 0, 0), color="white", rot=(0, 0, 0), r=.05):
    """Flat block facing -Y with a round front rim: 18 triangles."""
    return soften(plate([(-w / 2, -h / 2), (w / 2, -h / 2), (w / 2, h / 2), (-w / 2, h / 2)], d, at, color, r, 1, rot), 60)


def pane_frame(rect, hole, r, y, depth, color, seg=3, inner=None):  # depth 0: a pane sits right behind it
    """Upright wall piece rect=(x0, x1, z0, z1) with a round-cornered opening hole=(...). Pieces tile without gaps."""
    path = rr(*hole, r, seg)
    n = len(path)
    corner = [(rect[0], rect[2]), (rect[1], rect[2]), (rect[1], rect[3]), (rect[0], rect[3])]
    outer = [corner[i // (seg + 1)] for i in range(n)]
    out = outset(path, True)
    bm = bmesh.new()
    v = lambda p, yy: bm.verts.new((p[0], yy, p[1]))  # noqa: E731
    big = [v(c, y) for c in corner]
    rim = [v((p[0] + o.x * .12, p[1] + o.y * .12), y) for p, o in zip(path, out)]
    lip = [v(p, y + .1) for p in path]
    back = [v(p, y + depth) for p in path] if depth else None
    paints = []
    for i in range(n):
        j = (i + 1) % n
        a, b = big[i // (seg + 1)], big[(j // (seg + 1)) % 4]
        bm.faces.new((a, rim[j], rim[i]) if a is b else (a, b, rim[j], rim[i]))
        paints.append(color)
        for u, w in ((rim, lip), (lip, back)) if depth else ((rim, lip),):
            bm.faces.new((u[i], u[j], w[j], w[i]))
            paints.append(inner or color)
    return tint_faces(_obj(bm, "white", angle=50), paints)


def shine(x, z, y, h=1.6, w=.28):
    """Two slanted light streaks on a pane."""
    q = []
    for dx, ww in ((0, w), (w * 1.9, w * .5)):
        s = h * .4
        q.append([(x + dx - s / 2, y, z - h / 2), (x + dx - s / 2 + ww, y, z - h / 2), (x + dx + s / 2 + ww, y, z + h / 2), (x + dx + s / 2, y, z + h / 2)])
    return faces(q, mix("white", "glass", .15))


def flower(at, color, d=.62, lean=20):
    """Round flower: a cushion with a yellow heart, 30 triangles. Leans towards the visitor."""
    r = d / 2
    o = lathe([(r, 0), (r * .62, r * .5), (r * .46, r * .55), (0, r)], (0, 0, 0), "white", 6, angle=60)
    paint(o, lambda c, n: ("yellow" if color != "yellow" else ORANGE) if math.hypot(c.x, c.y) < r * .4 else color)
    return [move(o, at, (lean, 0, 0))]


def badge(w, depth, at, color="heart", rot=(0, 0, 0), n=16, puff=True, steps=((1, 0), (1, .45), (.84, .8), (.45, 1))):
    """Heart cushion on a wall. Every ring is the outline made smaller around the middle, so nothing folds at the tip."""
    pts = heart_outline(w, n)
    if sum(a[0] * b[1] - b[0] * a[1] for a, b in zip(pts, pts[1:] + pts[:1])) < 0:
        pts = pts[::-1]
    bm = bmesh.new()
    if not puff:
        bm.faces.new([bm.verts.new((x, 0, z)) for x, z in pts])
        return move(_obj(bm, color, smooth=False), at, rot)
    mid = .06 * w
    rings = [[bm.verts.new((x * k, -depth * h, mid + (z - mid) * k)) for x, z in pts] for k, h in steps]
    for a, b in zip(rings, rings[1:]):
        for i in range(n):
            bm.faces.new((a[i], a[(i + 1) % n], b[(i + 1) % n], b[i]))
    c = bm.verts.new((0, -depth * 1.04, mid))
    for i in range(n):
        bm.faces.new((rings[-1][i], rings[-1][(i + 1) % n], c))
    return move(_obj(bm, color, angle=75), at, rot)


SMALL = ((1, 0), (1, .4), (.72, .92))  # steps for hearts that are never seen from close by


def teddy(s=1.0, at=(0, 0, 0), body=True):
    p = [ball((1, .9, .92), (0, 0, 1.45), "bear", 10, 7), ball((.52, .36, .42), (0, -.36, 1.32), "bearlight", 7, 4),
         ball((.18, .14, .14), (0, -.54, 1.42), "line", 5, 3),
         *both([ball((.38, .28, .38), (.36, .02, 1.85), "bear", 6, 5), ball(.13, (.2, -.41, 1.56), "line", 5, 3)])]
    if body:
        p += [ball((1, .86, 1.1), (0, .02, .52), "bear", 10, 6), ball((.62, .3, .66), (0, -.32, .52), "bearlight", 7, 4),
              *both([ball((.36, .8, .38), (.36, -.5, .2), "bear", 6, 5), ball((.32, .36, .64), (.5, -.16, .78), "bear", 5, 4, rot=(-20, -24, 0))])]
    return [move(o, at, scale=s) for o in p]


# ---------------------------------------------------------------- Lobby_Entrance

SKY = 5.95  # underside of the canopy
WALL = 5.0  # front of the glass wall


def tree(color):
    """Column that opens into four branches, one skin of 8 and 6 sides, about 250 triangles."""
    bm = bmesh.new()
    V = bm.verts.new
    ring = lambda r, z: [V((r * math.cos(k * math.pi / 4), r * math.sin(k * math.pi / 4), z)) for k in range(8)]  # noqa: E731
    rings = [ring(.56, .3), ring(.43, 1.3)]
    neck = []
    for k in range(8):  # the last ring: low under every branch, high in the crotch between two
        t = k * math.pi / 4
        neck.append(V(((.52 if k % 2 else .42) * math.cos(t), (.52 if k % 2 else .42) * math.sin(t), 2.55 if k % 2 else 2.95)))
    rings.append(neck)
    for a, b in zip(rings, rings[1:]):
        for i in range(8):
            bm.faces.new((a[i], a[(i + 1) % 8], b[(i + 1) % 8], b[i]))
    ridge = [V((.24 * math.cos(j * math.pi / 2), .24 * math.sin(j * math.pi / 2), 3.12)) for j in range(4)]
    heart_ = V((0, 0, 3.08))
    for j in range(4):
        a = math.radians(j * 90 + 45)
        reach = Vector((math.cos(a) * 1.95 / .7071, math.sin(a) * 1.5 / .7071))
        loop = [neck[j * 2], neck[j * 2 + 1], neck[(j * 2 + 2) % 8], ridge[(j + 1) % 4], heart_, ridge[j]]
        for far, z, w, lean in ((.32, 3.78, .3, .75), (.66, 4.85, .27, .7), (.93, 5.62, .36, .3), (1.02, 5.99, .68, 0)):
            c = Vector((reach.x * far / 1.414, reach.y * far / 1.414, z))
            d = Vector((reach.normalized().x * lean, reach.normalized().y * lean, 1)).normalized()
            side = Vector((0, 0, 1)).cross(Vector((reach.x, reach.y, 0))).normalized()
            up = d.cross(side).normalized()
            if up.dot(Vector((reach.x, reach.y, 0))) > 0:
                up = -up
            new = [V(c + side * math.cos(math.radians(t)) * w + up * math.sin(math.radians(t)) * w) for t in (210, 270, 330, 30, 90, 150)]
            for i in range(6):
                bm.faces.new((loop[i], loop[(i + 1) % 6], new[(i + 1) % 6], new[i]))
            loop = new
    o = _obj(bm, color, angle=85)
    return [o, lathe([(.98, .08), (.92, .32), (.5, .46)], (0, 0, 0), "white", 8)]


def canopy():
    shade = mix("white", "mint", .45)
    path = [(-27, 7.2)] + arc(-22.25, .75, 4.75, 180, 270, 8) + arc(22.25, .75, 4.75, 270, 360, 8) + [(27, 7.2)]
    slab = sweep(path, [(-1.0, SKY), (-.75, SKY - .12), (-.3, SKY - .16), (-.05, SKY - .02), (0, 6.08), (.1, 6.13), (.1, 6.42), (-.02, 6.5), (-.35, 6.74), (-.9, 6.78)],
                 ["white"] * 4 + ["yellow"] * 3 + ["white"] * 2, closed=False, top="white", bottom=shade, angle=60)
    # the awning edge: a row of round scallops under the front rim, only the outside is drawn
    line = arc(-22.25, .75, 4.45, 200, 270, 12) + arc(22.25, .75, 4.45, 270, 340, 12)
    pts = [Vector(p) for p in line]
    length = [0]
    for a, b in zip(pts, pts[1:]):
        length.append(length[-1] + (b - a).length)
    count, seg = 27, 4
    bm, paints, last = bmesh.new(), [], None
    for i in range(count * seg + 1):
        t = (1 - math.cos(math.pi * (i % seg) / seg)) / 2  # close steps at the ends make four pieces look round
        s = length[-1] * (i // seg + t) / count
        k = max(j for j in range(len(length) - 1) if length[j] <= s + 1e-6)
        p = pts[k].lerp(pts[k + 1], (s - length[k]) / (length[k + 1] - length[k]))
        d = (pts[k + 1] - pts[k]).normalized()
        n = Vector((d.y, -d.x))
        low = SKY - .16 - .42 * math.sqrt(max(0, 1 - (2 * t - 1) ** 2))
        now = [bm.verts.new((*(p + n * q), z)) for q, z in ((0, SKY - .05), (0, low), (-.3, low))]
        if last:
            for u in range(2):
                bm.faces.new((last[u + 1], now[u + 1], now[u], last[u]))
                paints.append(BED if ((i - 1) // seg) % 2 else "white")
        last = now
    fringe = tint_faces(_obj(bm, "white", angle=35), paints)
    return slab, fringe


def lamp_disc(x, y, z=SKY, d=2.0):
    o = lathe([(0, -.26), (d * .36, -.16), (d * .47, -.22), (d * .5, 0)], (x, y, z), "white", 10, angle=35)
    return paint(o, lambda c, n: LITE if math.hypot(c.x - x, c.y - y) < d * .33 else "white")


def door():
    p = []
    hole = [(3.2, .1)] + [(x, z) for x, z in arc(1.0, 3.2, 2.2, 0, 90, 6)] + [(x, z) for x, z in arc(-1.0, 3.2, 2.2, 90, 180, 6)] + [(-3.2, .1)]
    # wall around the arch
    n, half = len(hole), len(hole) // 2
    ends = [(6.6, 0)] + [(6.6, SKY)] * (half - 1) + [(-6.6, SKY)] * (half - 1) + [(-6.6, 0)]
    p.append(faces([[(a[0], WALL, a[1]), (b[0], WALL, b[1]), (d[0], WALL, d[1]), (c[0], WALL, c[1])] if a != b else
                    [(a[0], WALL, a[1]), (d[0], WALL, d[1]), (c[0], WALL, c[1])]
                    for a, b, c, d in zip(ends, ends[1:], hole, hole[1:])], BED))
    # frame: yellow inside, white outside, both round
    p.append(sweep(hole, [(.66, 0), (.66, .36), (.5, .5), (.3, .5), (.28, .74), (.1, .86), (-.1, .74), (-.1, -.7)],
                   ["white"] * 3 + ["yellow"] * 4, closed=False, at=(0, WALL, 0), rot=STAND, angle=50))
    p += [badge(1.2, .3, (0, WALL - .88, 5.4), PINK, n=18)]
    # two leaves slid open on a rail in front of the wall
    p.append(chip(13, .3, .4, (0, WALL - .1, 5.62), "yellow", r=.08))
    for s in (-1, 1):
        x = s * 5.15
        path = rr(x - 1.12, x + 1.12, .22, 5.2, .5, 2)
        p.append(sweep(path, [(0, 0), (0, .24), (-.1, .32), (-.26, .32), (-.3, .2)], "white", top="glass", at=(0, WALL - .34, 0), rot=STAND, angle=50))
        p += [shine(x + .1, 3.9, WALL - .57, 1.5), badge(1.0, .22, (x - s * .42, WALL - .6, 2.45), PINK, n=14, steps=SMALL)]
        p.append(chip(.24, 1.5, .16, (x - s * .42, WALL - .62, 2.45), "yellow", r=.04))
    return p


def windows():
    """Open frames left and right of the door; no glass, so the lobby shows."""
    p = []
    for s in (-1, 1):
        for a in (6.6, 10.9):
            x0, x1 = sorted((s * a, s * (a + 4.3)))
            p.append(pane_frame((x0, x1, 0, SKY), (x0 + .32, x1 - .32, .95, 4.85), .7, WALL, .5, BED, seg=2, inner="tealmid"))
            p += [chip(3.9, .3, .5, ((x0 + x1) / 2, WALL - .12, .8), "white", r=.08), front(x0, x1, 0, .4, WALL - .03, "teal")]
        # wall lamps
        x, y = s * 6.85, WALL
        p += [chip(.6, .9, .16, (x, y - .08, 3.9), "yellow", r=.06), paint(lathe([(0, -.72), (.26, -.62), (.38, -.36), (.3, -.02), (.52, 0), (.42, .2), (0, .36)], (x, y - .5, 4.14), "yellow", 9), lambda c, n: LITE if c.z < 4.12 else "yellow")]
    return p


def shops():
    """Shop windows between the lobby and the wings: solid panes, one bright room on each side."""
    p = []
    for s in (-1, 1):
        for i in range(3):
            x0, x1 = sorted((s * (15.2 + i * 3.94), s * (19.14 + i * 3.94)))
            m = (x0 + x1) / 2
            p.append(pane_frame((x0, x1, 0, SKY), (x0 + .3, x1 - .3, 1.15, 5.35), .7, 5.65, 0, "white", seg=2))
            p.append(front(x0 + .1, x1 - .1, 1, 5.5, 5.74, LITE if i == 1 else PANE))
            p.append(front(x0, x1, 0, .85, 5.62, "teal"))
            if i != 1:
                p.append(shine(m - .3, 3.6, 5.71, 2.2, .4))
            elif s < 0:
                p += [ball((1.7, .5, 1.9), (m, 5.72, 2.2), LEAF, 8, 6), *[ball((1, .5, 1), (m + dx, 5.62, z), LEAF2, 7, 4) for dx, z in ((-.6, 3.0), (.55, 3.25))],
                      chip(1.3, .9, .3, (m, 5.55, 1.6), "orange", r=.1)]
            else:
                p += [chip(1.1, 1.1, .3, (m + dx, 5.6, z), c, (0, a, 0), .1) for dx, z, a, c in ((-.6, 1.7, 0, "yellow"), (.6, 1.7, 0, "blue"), (0, 2.82, 12, "orange"))]
                p.append(ball((.9, .5, .9), (m, 5.7, 3.85), "pink", 9, 6))
            if i == 1:
                p += [sheet(lambda u, v, k=k, m=m: (m + k * (1.62 - u * (.75 + .35 * abs(v - .35))), 5.7 - .05 * math.cos(u * 9), 1.1 + v * 4.3), 3, 2, 0, "rose" if s > 0 else "lilac") for k in (-1, 1)]
    return p


def planters():
    p = []
    petals = ["pink", "white", "lilac", "yellow", "rose"]
    for s in (-1, 1):  # long tubs on both ends
        x, y = s * 23.8, .9 - 1.5
        path = rr(x - 2, x + 2, y - .7, y + .7, .68, 2)
        p.append(sweep(path, [(-.12, .02), (0, 1.1), (.14, 1.16), (.14, 1.44), (-.2, 1.5)],
                       ["white", "yellow", "yellow", "yellow"], angle=50))
        p.append(ball((3.8, 1.35, 1.3), (x, y, 1.45), LEAF, 9, 5))
        for i, (dx, dy, z) in enumerate(((-1.45, -.3, 1.95), (-.72, .1, 2.2), (0, -.36, 2.1), (.74, .12, 2.2), (1.45, -.28, 1.95))):
            p += flower((x + dx, y + dy, z), petals[(i + (s > 0) * 2) % 5], .74)
        x, y = s * 9.35, 3.6  # round pots beside the door
        p.append(sweep([(x + .85 * math.cos(a), y + .85 * math.sin(a)) for a in (2 * math.pi * k / 10 for k in range(10))],
                       [(-.3, .1), (-.02, .95), (.1, 1.0), (.1, 1.27), (-.18, 1.3)], [ORANGE if s < 0 else "blue"] + ["white"] * 3, angle=50))
        p += [ball((1.75, 1.75, 1.6), (x, y, 1.75), LEAF2, 9, 5)]
        for i, (dx, dy, z) in enumerate(((-.5, -.62, 1.9), (.12, -.62, 2.25), (.62, -.42, 1.85), (-.1, -.1, 2.55))):
            p += flower((x + dx, y + dy, z), petals[(i * 2 + (s > 0)) % 5], .58)
    return p


def reception():
    back, h = 14.0, SKY
    p = [floor(-15, 15, WALL + .5, back, .09, TILE), floor(-3, 3, WALL + .4, 9.2, .11, "#FFE9B8"),
         front(-15, 15, 0, h, back, "mint"), faces([[(-15, WALL, h - .04), (-15, back, h - .04), (15, back, h - .04), (15, WALL, h - .04)]], mix("white", "mint", .3)),
         faces([[(-15, WALL, 0), (-15, back, 0), (-15, back, h), (-15, WALL, h)]], "#F6E3EE"), faces([[(15, back, 0), (15, WALL, 0), (15, WALL, h), (15, back, h)]], "#FFF0CC"),
         front(-15, 15, 0, 1.4, back - .12, BED), chip(30, .24, .3, (0, back - .12, 1.45), "white", r=.06)]
    # rainbow with the heart of the hospital behind the desk
    p.append(sweep(arc(0, 2.35, 3.45, 0, 180, 13), [(0, 0), (0, .3), (-.42, .3), (-.84, .3), (-1.26, .3), (-1.68, .3), (-1.68, .03)],
                   ["orange", "orange", "yellow", "greenlight", "sky", "sky"], closed=False, top="white", at=(0, back - .04, 0), rot=STAND, angle=35))
    p += [badge(2.6, .45, (0, back - .06, 3.95), PINK, n=18), pulse(1.9, .22, (0, back - .56, 4.02), "white")]
    # desk with a curved front
    plan = [(-4.1, 12.4)] + [(4.1 * math.sin(math.radians(a)), 12.0 - 2.3 * math.cos(math.radians(a))) for a in range(-80, 81, 16)] + [(4.1, 12.4)]
    p.append(sweep(plan, [(-.22, .1), (0, .4), (0, 2.02), (.32, 2.12), (.38, 2.38), (.24, 2.5)], ["teal", "white", "white", "wood", "wood"], closed=False, top="wood", angle=50))
    for i, c in enumerate(("blue", "orange", "pink", "purple", "yellow")):
        a = math.radians((i - 2) * 25)
        n = math.degrees(math.atan2(math.sin(a) * 2.3, math.cos(a) * 4.1))
        at = Vector((4.1 * math.sin(a), 12.0 - 2.3 * math.cos(a), 1.22))
        dot = lathe([(.6, -.05), (.54, .18), (0, .2)], (0, 0, 0), c, 10, STAND)
        p.append(move(dot, at, (0, 0, n)))
        p.append(badge(.6, .06, at + Vector((math.sin(math.radians(n)), -math.cos(math.radians(n)), 0)) * .235, "white", (0, 0, n), n=10, puff=False))
    p += teddy(1.0, (-2.3, 11.1, 2.45))
    p += [chip(1.8, 1.2, .3, (2.1, 11.3, 3.42), "white", r=.1), badge(.6, .06, (2.1, 11.12, 3.4), BED, n=10, puff=False), bar((.4, .3, .4), (2.1, 11.4, 2.7), "steeldark")]
    p += [lathe([(.3, 0), (.36, .5)], (.3, 10.7, 2.5), "yellow", 8), *flower((.1, 10.62, 3.1), "rose", .6, 50), *flower((.55, 10.66, 2.98), "white", .5, 50)]
    # clock
    p += [paint(lathe([(1, 0), (1, .22), (.8, .3), (0, .3)], (7.6, back, 4.2), "white", 14, STAND), lambda c, n: "yellow" if math.hypot(c.x - 7.6, c.z - 4.2) > .75 else "cream"),
          front(7.52, 7.68, 4.2, 4.9, back - .34, "ink"), front(7.52, 8.1, 4.12, 4.28, back - .34, "ink")]
    # chairs in rows of three, one rounded shell each
    side = [(-.78, .8), (.55, .82), (.74, .98), (1.04, 2.64), (.88, 2.85), (.68, 2.74), (.4, 1.26), (.26, 1.18), (-.78, 1.18)]
    for s in (-1, 1):
        p += [bar((6, .5, .3), (s * 11.4, 12.3, .62), "steeldark")] + [bar((.35, .9, .55), (s * (11.4 + d), 12.3, .3), "steeldark") for d in (-2.4, 2.4)]
        for i in range(3):
            c = ("blue", "orange", "pink")[i] if s < 0 else ("purple", "yellow", "blue")[i]
            shape = sweep([(y, z) for y, z in side], [(-.08, 0), (0, .1), (0, 1.62), (-.08, 1.72)], c, top=c, bottom=c, rot=STAND)
            p.append(move(shape, (s * (9.4 + 2 * i) + .86, 12.3, 0), (0, 0, 90)))
    # plants
    for x, y, c in ((-6.3, 12.8, "orange"), (6.3, 12.8, "pink")):
        p.append(lathe([(.42, .1), (.6, 1.05), (.5, 1.1)], (x, y, 0), c, 8))
        p += [ball((.66, .3, 1.9), (x + dx, y + dy, 1.95), col, 4, 5, (0, tilt, 0)) for dx, dy, tilt, col in ((-.45, 0, -26, LEAF), (.45, 0, 26, LEAF), (-.05, -.2, -4, LEAF2))]
    # fish tank behind the left window
    x, y = -12.6, 7.6
    p += [chip(3.4, 1.5, 1.4, (x, y, .8), "purple", r=.12), front(x - 1.6, x + 1.6, 1.5, 3.4, y - .62, "sky"), chip(3.4, .34, 1.4, (x, y, 3.5), "purple", r=.1)]
    for dx, z, c, k in ((-.65, 2.75, "orange", 1), (.6, 2.2, "yellow", -1)):
        p += [ball((.8, .24, .56), (x + dx, y - .66, z), c, 6, 4), front(x + dx + k * .45 - .17, x + dx + k * .45 + .17, z - .26, z + .26, y - .7, c), ball(.13, (x + dx - k * .22, y - .8, z + .06), "ink", 5, 3)]
    # toy corner behind the right window
    p += [chip(1.24, 1.24, 1.24, (dx, dy, z), c, (0, 0, t), .14) for dx, dy, z, c, t in ((11.8, 7.8, .72, "yellow", 8), (13.2, 8.0, .72, "blue", -10), (12.4, 7.9, 1.94, "pink", 16))]
    # hanging lamps
    for x, c in ((-9, "orange"), (9, "purple")):
        p += [bar((.14, .14, .7), (x, 9, h - .35), "white"), paint(lathe([(0, -.75), (.55, -.66), (.8, -.55), (.62, -.15), (0, .05)], (x, 9, h - .65), c, 10), lambda q, n, c=c: LITE if n.z < -.5 else c)]
    return p


def entrance():
    begin("Lobby_Entrance")
    main = [floor(-27, 27, -.05, 5.65, .1, TILE), floor(-3.2, 3.2, -.05, WALL + .4, .125, "#FFE9B8")]
    main += [sweep(rr(-3.3, 3.3, 1.3, 3.9, .5, 2), [(0, .12), (0, .2), (-.08, .26), (-.3, .26)], "teal", top="tealmid"),
             badge(1.5, .08, (0, 2.6, .28), "white", (-90, 0, 0), n=18, puff=False)]
    main += planters() + hide_back(shops())
    # backs of the shop fronts, against the building
    main += [faces([[(b, 7.19, 0), (a, 7.19, 0), (a, 7.19, SKY), (b, 7.19, SKY)]], PANE) for a, b in ((-27.02, -15.2), (15.2, 27.02))]
    main.append(faces([[(-27.02, 7.19, 0), (-27.02, 5.65, 0), (-27.02, 5.65, SKY), (-27.02, 7.19, SKY)], [(27.02, 5.65, 0), (27.02, 7.19, 0), (27.02, 7.19, SKY), (27.02, 5.65, SKY)]], "white"))
    join("Lobby_Entrance", main)
    columns, one = [], tree("white")
    for x, y, c in ((-24.4, .6, "purple"), (-15.5, .6, "blue"), (-7.4, .6, "orange"), (7.4, .6, "pink"), (15.5, .6, "yellow"), (24.4, .6, "blue"),
                    (-20, 3.3, "pink"), (-11.5, 3.3, "yellow"), (11.5, 3.3, "purple"), (20, 3.3, "orange")):
        columns += [copy(one[0], (x, y, 0), color=c), copy(one[1], (x, y, 0))]
    for o in one:
        bpy.data.objects.remove(o)
    join("Lobby_Entrance_Canopy", canopy(), columns, [lamp_disc(x, -1.4) for x in (-19.9, -11.5, -3.8, 3.8, 11.5, 19.9)])
    # the outside of the room keeps the mesh a closed body
    shell_ = faces([[(-15.02, 14, 0), (-15.02, WALL, 0), (-15.02, WALL, SKY), (-15.02, 14, SKY)], [(15.02, WALL, 0), (15.02, 14, 0), (15.02, 14, SKY), (15.02, WALL, SKY)],
                    [(-15.02, WALL, SKY + .02), (15.02, WALL, SKY + .02), (15.02, 14, SKY + .02), (-15.02, 14, SKY + .02)]], "white")
    join("Lobby_Entrance_Lobby", hide_back(door() + windows() + reception()), shell_, pivot=(0, 14, 0))
    finish("Lobby_Entrance")


# ---------------------------------------------------------------- Lobby_Tower (heights are Roblox heights)

FRONT_ARCH = -.9  # face of the emblem wall


def shell(e=0, r=4, seg=8):
    """Front and sides of the tower seen from above, the back stays open."""
    return [(-18, 19)] + arc(-14, 4, r, 180, 270, seg) + arc(14, 4, r, 270, 360, seg) + [(18, 19)]


def tower_body():
    p, path = [], shell()
    lit = {(0, 3), (0, 4), (1, 15), (1, 16), (2, 1), (2, 2), (2, 13), (2, 14), (1, 5), (1, 6)}
    for f, y in enumerate((36, 42, 48)):
        lip = BED if f % 2 else mix(BED, "tealmid", .35)
        p.append(sweep(path, [(-.42, y), (.4, y), (.55, y + .14), (.5, y + .42), (.14, y + .55), (.14, y + 2.3), (-.02, y + 2.62), (-.42, y + 2.7)],
                       [lip] * 4 + ["white"] * 3, closed=False, angle=50))
        p.append(sweep(path, [(-.32, y + 2.6), (-.32, y + 6.05)], lambda i, k, f=f: LITE if (f, i) in lit else PANE, closed=False))
    # crown band with the round parapet and a green roof
    y = 54
    p.append(sweep(path, [(-.42, y), (.4, y), (.55, y + .14), (.5, y + .42), (.14, y + .55), (.14, y + 2.6), (.5, y + 2.85), (.72, y + 3.2), (.72, y + 3.6), (.45, y + 3.95), (-.1, y + 4.0), (-.4, y + 3.7), (-.4, y + 3.4)],
                   [BED] * 4 + ["white"] * 2 + [BED] * 6, closed=False, top=LEAF2, angle=50))
    for s in (-1, 1):
        for a in (22.5, 45, 67.5):
            t = math.radians(a)
            p.append(bar((.36, .5, 18.4), (s * (14 + 3.62 * math.sin(t)), 4 - 3.62 * math.cos(t), 45.3), "white", s * a))
        p += [bar((.36, .5, 18.4), (s * 17.62, yy, 45.3), "white", s * 90) for yy in (8.5, 13.5)]
    return p


def emblem():
    p = []
    top, cx = 51.5, 0
    path = [(8.45, 36.2)] + arc(cx, top, 8.45, 0, 180, 26) + [(-8.45, 36.2)]
    p.append(sweep(path, [(0, -3), (0, .95), (-.18, 1.22), (-.56, 1.22), (-.74, .95), (-.74, .8)], "white", closed=False, rot=STAND, angle=50))
    wall = sweep(path, [(-.6, -FRONT_ARCH), (-.61, -FRONT_ARCH)], BED, closed=False, top=BED, rot=STAND)
    p.append(wall)
    # emblem: light halo, teal ring, white dish, big heart
    ring = [(7.5, .86), (7.45, 1.18), (6.95, 1.2), (6.92, 1.72), (6.6, 2.05), (6.2, 2.05), (5.86, 1.7), (0, 1.95)]
    disc = lathe(ring, (0, 0, top), "white", 36, STAND, angle=50)
    def tone(c, n):
        r = math.hypot(c.x, c.z - top)
        return "mint" if r > 6.96 else "teal" if r > 5.84 else "white"
    p.append(paint(disc, tone))
    p.append(badge(10.3, .35, (0, -1.8, top - .4), "rose", n=32, steps=((1, 0), (1, .6), (.9, 1))))
    p.append(badge(9.3, 1.5, (0, -1.9, top - .4), PINK, n=32, steps=((1, 0), (1, .25), (.93, .62), (.76, .88), (.4, 1))))
    p.append(pulse(7.4, .85, (0, -3.36, top + .1), "white"))
    p += [ball((.62, .5, .62), (6.4 * math.sin(a), -2.05, top + 6.4 * math.cos(a)), LITE, 6, 4) for a in (math.pi * (k + .5) / 9 for k in range(18))]
    p += [chip(.95, .42, .3, (s * 5.25, -1.98, top + .15), BED, r=.1) for s in (-1, 1)]
    return p


def round_windows():
    p, y = [], 39.75
    for x in (-4.9, 0, 4.9):
        ring = lathe([(2.05, .8), (2.0, 1.32), (1.72, 1.44), (1.5, 1.28), (1.5, 1.0), (0, 1.0)], (x, 0, y), "white", 18, STAND, angle=40)
        p.append(paint(ring, lambda c, n, x=x: (PANE if x else LITE) if math.hypot(c.x - x, c.z - y) < 1.3 and n.y < -.9 else "white"))
        if x:
            p += [shine(x + .15, y + .15, -1.03, 1.5, .34)]
            p += [chip(3.3, .75, .95, (x, -1.75, y - 1.75), "yellow" if x < 0 else "orange", r=.14), ball((2.9, .85, .7), (x, -1.75, y - 1.35), LEAF, 8, 5)]
            for i, dx in enumerate((-1.0, 0, 1.0)):
                p += flower((x + dx, -2.0, y - 1.0 + (i == 1) * .12), ["pink", "white", "lilac"][(i + (x > 0)) % 3], .78)
    p += teddy(1.75, (0, -.95, y - 2.75), False)
    return p


def sign_frame():
    p, m = [], 32.95
    pill = rr(-15.9, 15.9, m - 3.4, m + 3.4, 3.35, 7)
    p.append(sweep(pill, [(0, -.3), (0, 1.85), (-.2, 2.12), (-.52, 2.12), (-.7, 1.9), (-.7, 1.5)], "teal", top="tealmid", rot=STAND, angle=50))
    p.append(sweep(rr(-13.08, 13.08, m - 2.33, m + 2.33, .35, 2), [(.42, 1.45), (.42, 1.95), (.3, 2.07), (.12, 2.07), (0, 1.95), (0, 1.5)], "yellow", rot=STAND, angle=50))
    p += [badge(1.4, .4, (s * 14.4, -1.5, m), PINK, n=18) for s in (-1, 1)]
    for x in (-7.6, 0, 7.6):  # lamps that lean over the sign
        p += [tube([(x, -1.2, m + 3.3), (x, -1.5, m + 4.0), (x, -2.7, m + 4.25), (x, -3.3, m + 3.95)], .32, "white", 5, 2, caps=False),
              paint(lathe([(0, -.66), (.4, -.58), (.54, -.4), (.74, -.4), (.56, .05), (0, .25)], (x, -3.35, m + 3.8), "yellow", 11, angle=50), lambda c, n: LITE if c.z < m + 3.38 else "yellow")]
    return p


def fins():
    """Six colored fins like organ pipes, standing on the sign."""
    p = []
    for i, (top, c) in enumerate(((49.5, "purple"), (55.6, "yellow"), (59.4, "blue"), (56.8, "orange"), (60.6, "pink"), (53.4, "purple"))):
        x = -15.5 + i * 1.26
        foot = (33.9, 35.1, 35.8, 36.2, 36.2, 36.2)[i]  # the sign frame is round at its end
        p.append(sweep(rr(x - .42, x + .42, -1.75, .1, .3, 2), [(0, foot + .1), (0, top - .5), (-.1, top - .18), (-.3, top)], c, top=c, angle=60))
        p.append(sweep(rr(x - .42, x + .42, -1.75, .1, .3, 1), [(.12, foot), (.12, 36.9), (0, 37.0)], "white", angle=50, bottom="white"))
    return p


def lift_shaft():
    p, x, y = [], 11.95, -.55
    half = lambda r: arc(x, y, r, 180, 360, 14)  # noqa: E731
    wide = lambda r: [(x - r, .6)] + half(r) + [(x + r, .6)]  # noqa: E731
    p.append(sweep(wide(1.75), [(0, 36.3), (0, 60.2)], "glass", closed=False))
    p.append(sweep(wide(2.3), [(0, 36.2), (.12, 36.4), (.12, 37.1), (-.05, 37.3), (-.6, 37.35)], "yellow", closed=False, angle=50, bottom="yellow"))
    for h in (42, 48, 54):  # rings at floor height
        p.append(sweep(wide(1.75), [(0, h + .06), (.4, h + .1), (.46, h + .22), (.4, h + .42), (0, h + .46)], "white", closed=False, angle=60))
    p += [bar((.42, 1.0, 23.4), (x + s * 2.3, y + .55, 48.3), "white") for s in (-1, 1)]
    p.append(bar((.3, .3, 23.2), (x, y - 1.75, 48.2), "white"))
    p.append(sweep(wide(2.2), [(0, 59.8), (.3, 59.9), (.36, 60.2), (.3, 60.6), (0, 60.75)], "yellow", closed=False, angle=60, top="yellow", bottom="yellow"))
    p.append(lathe([(2.0, 60.7), (1.75, 61.35), (1.0, 61.8), (0, 61.95)], (x, y, 0), "yellow", 14, angle=60))
    return p


def cabin():
    """The lift car as a bubble around the glass tube; its own mesh, so code can slide it up and down."""
    x, y, z = 11.95, -.55, 45.6
    prof = [(.9, -2.5), (1.8, -2.3), (2.4, -1.75), (2.62, -1.1), (2.62, -.75), (2.45, -.7), (2.45, 1.05), (2.62, 1.1), (2.62, 1.4), (2.4, 1.95), (1.8, 2.4), (.9, 2.6)]
    path = lambda r: arc(0, 0, r, 175, 365, 14)  # noqa: E731
    base = path(1.0)
    o = sweep(base, [(r - 1, h) for r, h in prof], [ORANGE] * 5 + [LITE] + [ORANGE] * 5, closed=False, angle=50, top=ORANGE, bottom=ORANGE)
    p = [move(o, (x, y, z))]
    for a in (-60, -20, 20, 60):
        t = math.radians(a)
        p.append(bar((.3, .3, 1.8), (x + 2.46 * math.sin(t), y - 2.46 * math.cos(t), z + .17), "white", a))
    p.append(badge(1.3, .3, (x, y - 2.45, z - 1.32), "white", (0, 0, 0), n=16))
    return p, (x, y, z)


def tree_top(x, y, z, s, a=LEAF, b=LEAF2):
    return [cyl(.55 * s, 1.6 * s, (x, y, z + .8 * s), "#B98248", 6), ball((2.7 * s, 2.7 * s, 2.5 * s), (x, y, z + 2.3 * s), a, 9, 6), ball((1.8 * s,) * 3, (x + .9 * s, y - .4 * s, z + 3.0 * s), b, 7, 5)]


def crown():
    p = []
    # glass garden room on the roof
    k = rr(-12, 12, 4.4, 16, (4, 4, 0, 0), 6)
    lit = {8, 9, 3, 10}
    p.append(sweep(k, [(0, 57.4), (0, 62.4)], lambda i, _: LITE if i in (2, 3, 9, 10) else PANE))
    p.append(sweep(k, [(.25, 57.4), (.25, 58.6), (.1, 58.75), (-.1, 58.75)], "white", angle=50))
    p += [bar((.4, .4, 4), (x, 4.3, 60.4), "white") for x in (-8, -4.4, 4.4, 8)]
    p.append(sweep(k, [(0, 62.1), (1.0, 62.15), (1.3, 62.4), (1.35, 62.75), (1.42, 62.8), (1.42, 63.1), (1.3, 63.15), (1.1, 63.45), (.7, 63.5), (.5, 63.3)],
                   ["white"] * 4 + ["yellow"] * 2 + ["white"] * 3, top=LEAF2, angle=60))
    # gardens: penthouse roof and the two terrace corners
    p += tree_top(-9.6, 5.9, 63.2, 1.25) + tree_top(8.2, 6.0, 63.2, 1.4, LEAF2, LEAF)
    p += [ball((2.4, 1.8, 1.7), (x, 5.2, 63.7), c, 7, 5) for x, c in ((-5.6, LEAF), (5.4, LEAF), (11.2, LEAF))]
    p += tree_top(16.3, 3.6, 57.4, .85, LEAF2, LEAF) + [ball((1.8, 2.4, 2.2), (s * 16.6, yy, 58.4), c, 7, 5) for s, yy, c in ((-1, 3.6, LEAF), (-1, 6.4, LEAF2), (1, 7, LEAF), (1, 10, LEAF2))]
    # spire with a heart, and a pennant
    p.append(paint(lathe([(3.2, 63.2), (3.1, 63.85), (2.1, 63.95), (1.9, 64.7), (.6, 64.95), (.4, 65.5), (.36, 66.4)], (0, 6.4, 0), "white", 16, angle=45),
                   lambda c, n: BED if c.z < 63.98 else "white"))
    p += [lathe([(.3, 65.7), (.85, 65.8), (.95, 66.0), (.85, 66.2), (.3, 66.3)], (0, 6.4, 0), "yellow", 12, angle=60), heart(3.7, 1.0, (0, 6.4, 67.6), PINK, n=22, r=.28)]
    fx = -3.3
    p += [cyl(.3, 5.6, (fx, 6.6, 65.9), "white", 7), ball(.6, (fx, 6.6, 68.8), "yellow", 8, 6)]
    flag = lambda u, v: (fx - .1 - 3.1 * u, 6.6 + .28 * math.sin(u * 5.2), 68.5 - .95 + (v - .5) * 1.9 * (1 - .15 * u) - .25 * u)  # noqa: E731
    p.append(sheet(flag, 6, 1, .3, "blue"))
    p.append(badge(1.0, .1, (fx - 1.5, 6.45, 67.3), "white", n=14, puff=False))
    return p


def tower():
    begin("Lobby_Tower")
    low = lambda l: [move(o, (0, 0, -BASE)) for o in flat(l)]  # noqa: E731
    join("Lobby_Tower", low(hide_back([tower_body(), emblem(), round_windows(), sign_frame(), fins(), lift_shaft(), crown()])))
    car, (x, y, z) = cabin()
    join("Lobby_Tower_Lift", low(hide_back(car)), pivot=(x, y, z - BASE))
    finish("Lobby_Tower")


if __name__ == "__main__":
    which = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    if not which or "entrance" in which:
        entrance()
    if not which or "tower" in which:
        tower()
