"""Clinic room set for L01 to L05: floor, walls, arrival door, curb, posts and the low counter. 1 unit = 1 stud.

A wall piece stands on the line y = 0 with its front (-Y) in the room and its back at y = 1, so the walls stay outside
the 64 x 40 floor. Walls are 8 or 4 wide, like the grid of the level plans. Back walls are 7 tall, side walls 5, the
curb near the camera 1 (Art Bible §2).
Run:  blender --background --factory-startup --python-exit-code 1 --python tools/blender/clinic/room.py -- [wall floor ...]
"""
import math
import sys
from pathlib import Path

import bmesh

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "lobby"))
from kit import *  # noqa: E402,F403
from kit import _obj  # noqa: E402
from beds import arc, badge, loft, rrect, tag  # noqa: E402

WALL = mix("mint", "white", .25)       # upper part
PANEL = mix("mint", "tealmid", .38)    # lower part
PANEL_LIGHT = mix("mint", "tealmid", .2)
BASE = mix("teal", "tealmid", .5)
TILE_A, TILE_B = mix("cream", "white", .25), mix("cream", "wood", .1)
TILE_EDGE = mix("mint", "cream", .35)
DOT = mix("mint", "tealmid", .45)
TOP = mix("wood", "cream", .3)
BACK, SIDE = 7, 5


def strip(width, profile, color, x=0):
    """Straight bar along X from a section [(y, z), ...]. The ends stay flat so pieces line up."""
    bm = bmesh.new()
    a, b = ([bm.verts.new((x + s * width / 2, y, z)) for y, z in profile] for s in (-1, 1))
    n = len(profile)
    for i in range(n):
        bm.faces.new((a[i], a[(i + 1) % n], b[(i + 1) % n], b[i]))
    bm.faces.new(a)
    bm.faces.new(b)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
    return _obj(bm, color, angle=50)


def rounded(y0, y1, z0, z1, r, low=False):
    """Section of a bar with round upper edges (and lower ones too)."""
    pts = arc(y1 - r, z1 - r, r, 0, 90, 3) + arc(y0 + r, z1 - r, r, 90, 180, 3)
    return pts + (arc(y0 + r, z0 + r, r, 180, 270, 2) + arc(y1 - r, z0 + r, r, 270, 360, 2) if low else [(y0, z0), (y1, z0)])


def body(width, height):
    """Base board, paneled lower part, rail, upper part and white cap."""
    rail = 2.7 if height > 6 else 2.1
    out = [
        strip(width, [(0, 0), (1, 0), (1, height - .4), (0, height - .4)], WALL),
        strip(width, [(-.1, .4), (.05, .4), (.05, rail), (-.1, rail)], PANEL),
        strip(width, rounded(-.24, .05, 0, .55, .12), BASE),
        strip(width, rounded(-.28, .05, rail - .12, rail + .26, .13, True), "white"),
        strip(width, rounded(-.3, 1.15, height - .55, height, .22, True), "white"),
    ]
    n = round(width / 2)
    for i in range(n):
        x = (i - (n - 1) / 2) * 2
        out.append(tag(rrect(1.62, rail - 1.05, .22, 2), .1, (x, -.1, (rail + .42) / 2), PANEL_LIGHT, .07))
    return out


def window(w, h, z, curtain):
    """Sky, hills and a cloud behind a fat white frame. Nothing is see-through."""
    sky = mix("glass", "sky", .45)
    out = [tag(rrect(w + .7, h + .7, .6, 4), .26, (0, 0, z), "white", .1),
           tag(rrect(w, h, .36, 4), .03, (0, -.26, z), sky, .01)]
    low = z - h / 2 + .04
    hill = lambda cx, half, top: [(cx + half * math.cos(t), low - z + top * math.sin(t))  # noqa: E731
                                  for t in (math.pi * i / 8 for i in range(9))]
    clip = w / 2 - .12
    for cx, half, top, color in ((-w * .2, w * .36, h * .4, "greenlight"), (w * .24, w * .3, h * .3, mix("greenlight", "green", .35))):
        pts = [(max(-clip, min(clip, x)), y) for x, y in hill(cx, half, top)]
        out.append(tag(pts, .03, (0, -.29 - (.02 if cx > 0 else 0), z), color, .005))
    for dx, dz, d in ((-.34, 0, .5), (0, .1, .68), (.36, 0, .46)):
        out.append(tag([(d / 2 * math.cos(t), d / 2 * math.sin(t)) for t in (math.pi / 5 * i for i in range(10))], .04,
                       (w * .2 + dx, -.3, z + h * .2 + dz), "white", .01))
    out.append(rbox((.16, .12, h), (0, -.33, z), "white", .04, 1))
    out.append(strip(w + 1.1, [(y, v + z - h / 2 - .36) for y, v in rounded(-.75, .05, -.14, .14, .1, True)], "white"))
    if not curtain:
        return out
    # curtains: gathered cloth at both sides and a scalloped band above
    for s in (-1, 1):
        out.append(sheet(lambda u, v, s=s: (s * (w / 2 + .5 - u * (.62 + .5 * v * v)), -.42 - .09 * math.cos(u * 4 * math.pi),
                                            z - h / 2 - .1 + v * (h + .5)), 8, 3, 0, curtain))
        if s < 0:
            out[-1].data.flip_normals()
    top = z + h / 2 + .5
    n = max(4, round((w + 1.4) / .9))
    step = (w + 1.4) / n
    for i in range(n):
        x = (i - (n - 1) / 2) * step
        pts = [(step / 2, .3)] + [(-step / 2, .3)] + [(step / 2 * math.cos(t), -.3 - .28 * math.sin(t)) for t in (math.pi * k / 5 for k in range(5, -1, -1))]
        out.append(tag(pts, .12, (x, -.46, top - .15), curtain if i % 2 else "white", .03))
    return out


def wall(name, width, height, glass=None):
    begin(name)
    parts = body(width, height)
    if glass:
        parts += window(*glass)
    join(name, parts)
    finish(name)


def walls():
    wall("Map_ClinicWall", 8, BACK)
    wall("Map_ClinicWallHalf", 4, BACK)
    wall("Map_ClinicWallWindow", 8, BACK, (4.6, 2.1, 4.55, "yellow"))
    wall("Map_ClinicSide", 8, SIDE)
    wall("Map_ClinicSideHalf", 4, SIDE)
    wall("Map_ClinicSideWindow", 8, SIDE, (4, 1.3, 3.35, None))


def floor():
    """64 x 40 in one mesh: 4 x 4 tiles with a small diamond where four of them meet."""
    name = "Map_ClinicFloor"
    begin(name)
    bm = bmesh.new()
    verts = {}

    def v(x, y):
        key = (round(x, 3), round(y, 3))
        if key not in verts:
            verts[key] = bm.verts.new((*key, 0))
        return verts[key]

    nx, ny, c = 16, 10, .5
    inside = lambda x, y: abs(x) < 31.9 and abs(y) < 19.9  # noqa: E731
    for i in range(nx):
        for j in range(ny):
            x0, y0 = -32 + 4 * i, -20 + 4 * j
            ring = []
            for cx, cy, a, b in ((x0, y0, (0, c), (c, 0)), (x0 + 4, y0, (-c, 0), (0, c)), (x0 + 4, y0 + 4, (0, -c), (-c, 0)), (x0, y0 + 4, (c, 0), (0, -c))):
                ring += [v(cx + a[0], cy + a[1]), v(cx + b[0], cy + b[1])] if inside(cx, cy) else [v(cx, cy)]
            # points that a neighbor puts on this tile's border are corners of both, so there are no gaps
            bm.faces.new(ring)
            if inside(x0, y0):
                bm.faces.new((v(x0 - c, y0), v(x0, y0 - c), v(x0 + c, y0), v(x0, y0 + c)))
    rim = [(-32, -20), (32, -20), (32, 20), (-32, 20)]
    for (ax, ay), (bx, by) in zip(rim, rim[1:] + rim[:1]):
        bm.faces.new((v(ax, ay), bm.verts.new((ax, ay, -.5)), bm.verts.new((bx, by, -.5)), v(bx, by)))

    def color(p, n):
        if n.z < .5:
            return BASE
        fx, fy = (p.x + 32) / 4, (p.y + 20) / 4
        if abs(fx - round(fx)) < .01 and abs(fy - round(fy)) < .01:
            return DOT
        i, j = int(fx), int(fy)
        if i in (0, nx - 1) or j in (0, ny - 1):
            return TILE_EDGE if (i + j) % 2 else mix(TILE_EDGE, "white", .3)
        return TILE_A if (i + j) % 2 else TILE_B

    join(name, _obj(bm, color, smooth=False))
    finish(name)


def curb():
    """Low edge near the camera. Seen from outside and from above, so both sides look the same."""
    name = "Map_ClinicCurb"
    begin(name)
    parts = [strip(8, [(.08, 0), (.92, 0), (.92, .8), (.08, .8)], PANEL),
             strip(8, rounded(-.06, 1.06, .62, 1, .17, True), "white")]
    for x in (-3, -1, 1, 3):
        parts.append(tag(rrect(1.5, .34, .15, 2), .06, (x, .92, .33), PANEL_LIGHT, .04, (0, 0, 180)))
    join(name, parts)
    finish(name)


def post(name, height):
    begin(name)
    parts = [lathe([(0, 0), (.98, 0), (.98, .5), (.8, .62), (.8, height - 1.15), (.98, height - 1.05), (1, height - .8), (.86, height - .66), (0, height - .6)],
                   (0, 0, 0), lambda c, n: BASE if c.z < .5 else "white" if c.z > height - 1.16 else WALL, 16),
             ball(1.05, (0, 0, height - .5), "yellow", 14, 8)]
    join(name, parts)
    finish(name)


def posts():
    """Corner posts: between back and side wall, and where the side wall meets the curb."""
    post("Map_ClinicPost", 8)
    post("Map_ClinicPostLow", 5.9)


def door():
    """Arrival door for a side wall, 4 wide. The two leaves slide apart along X."""
    name = "Map_ClinicDoor"
    begin(name)
    h = 5.9
    outer = [(2, 0)] + [(x, z) for x, z in arc(.9, h - 1.1, 1.1, 0, 90, 4)] + [(x, z) for x, z in arc(-.9, h - 1.1, 1.1, 90, 180, 4)] + [(-2, 0)]
    inner = [(1.58, 0)] + [(x, z) for x, z in arc(.88, 4.0, .7, 0, 90, 4)] + [(x, z) for x, z in arc(-.88, 4.0, .7, 90, 180, 4)] + [(-1.58, 0)]
    bm = bmesh.new()
    rows = [[bm.verts.new((x, y, z)) for x, z in pts] for pts, y in ((outer, 1.1), (outer, -.28), (inner, -.4), (inner, .5))]
    for a, b in zip(rows, rows[1:]):
        for i in range(len(a) - 1):
            bm.faces.new((a[i], a[i + 1], b[i + 1], b[i]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
    frame = _obj(bm, "white", angle=35)
    parts = [frame, tag(inner, .02, (0, .52, 0), BASE, .001)]
    # round sign: a patient's happy face
    parts += [cyl(1.5, .3, (0, -.36, h - .62), "yellow", 20, .08, 1, (90, 0, 0)),
              cyl(1.16, .1, (0, -.52, h - .62), "skin1", 18, 0, 1, (90, 0, 0))]
    for s in (-1, 1):
        parts.append(ball((.15, .1, .24), (s * .23, -.58, h - .54), "line", 8, 5))
    parts.append(tube([(-.28, -.59, h - .8), (0, -.59, h - .95), (.28, -.59, h - .8)], .09, "line", 5, 3))
    # mat with arrows that point into the room
    parts.append(tag(rrect(3.5, 2.5, .4, 3), .05, (0, -1.5, .02), BASE, .03, (-90, 0, 0)))
    parts.append(tag(rrect(3.14, 2.14, .28, 3), .03, (0, -1.5, .07), "sky", .01, (-90, 0, 0)))
    for y in (-1.05, -1.75):
        for s in (-1, 1):  # two halves that meet in a point
            half = [(0, -.38), (s * .72, .12), (s * .72, .42), (0, -.06)]
            parts.append(tag(half, .03, (0, y, .1), "white", 0, (-90, 0, 0)))
    join(name, parts)
    for s, side in ((-1, "L"), (1, "R")):
        leaf = [rbox((1.56, .22, 4.5), (s * .79, .2, 2.27), "sky", .07, 1),
                tag([(.46 * math.cos(t), .46 * math.sin(t)) for t in (math.pi / 8 * i for i in range(16))], .09, (s * .79, .1, 3.25), "white", .04),
                tag([(.33 * math.cos(t), .33 * math.sin(t)) for t in (math.pi / 8 * i for i in range(16))], .03, (s * .79, .01, 3.25), "glass", .01),
                rbox((.16, .16, 1), (s * .24, .04, 1.9), "white", .06, 1),
                rbox((1.5, .06, .5), (s * .79, .08, .32), "steel", .02, 1)]
        join(f"{name}_Leaf{side}", leaf, pivot=(s * .79, .2, 0))
    finish(name)


# ---------------------------------------------------------------- counter: 4 deep, 2.8 tall, throws go over it

H = 2.8
LAYERS = (  # inset, z, for the three parts of the counter
    (BASE, ((.42, 0), (.42, .42)), False),
    ("cream", ((.22, .34), (.22, 2.4)), False),
    (TOP, ((.2, 2.3), (.03, 2.4), (0, 2.5), (0, 2.66), (.05, 2.76), (.16, H)), True),
)


def rings(outline, layers):
    return [loft([[(x, y, z) for x, y in outline(inset)] for inset, z in levels], color, top=top) for color, levels, top in layers]


def groove(outline):
    """Glass strip in the middle of the top with a dark edge."""
    flat_ = lambda inset, z: [(x, y, z) for x, y in outline(inset)]  # noqa: E731
    return [loft([flat_(0, H - .02), flat_(.04, H + .04)], BASE, top=True),
            loft([flat_(.16, H + .03), flat_(.19, H + .07)], mix("glass", "sky", .3), top=True)]


def panel(x, y, w, yaw, color=PANEL_LIGHT):
    return tag(rrect(w, 1.3, .25, 2), .09, (x, y, 1.38), color, .06, (0, 0, yaw))


def counter():
    name = "Map_ClinicCounter"  # 4 long along X; may be stretched a little to fit
    begin(name)
    box = lambda w: lambda i: [(2, -w + i), (2, w - i), (-2, w - i), (-2, -w + i)]  # noqa: E731
    parts = rings(box(2), LAYERS) + groove(box(.6))
    for s in (-1, 1):
        parts += [panel(x, s * 1.78, 1.7, 0 if s < 0 else 180) for x in (-1, 1)]
    join(name, parts)
    finish(name)

    name = "Map_ClinicCounterEnd"  # 1 long, closes the counter at +X; zero point at the joint
    begin(name)

    def end(length, half, r):
        def outline(i):
            q = max(.05, r - i)
            return [(0, -half + i)] + arc(length - i - q, -half + i + q, q, 270, 360, 4) + arc(length - i - q, half - i - q, q, 0, 90, 4) + [(0, half - i)]
        return outline

    parts = rings(end(1, 2, .7), LAYERS) + groove(end(.4, .6, .36))
    parts.append(badge(.95, .1, (.78, 0, 1.4), "heart", (0, 0, 90), 14))
    join(name, parts)
    finish(name)

    name = "Map_ClinicCounterCorner"  # 4 x 4, joins a counter at +X and one at +Y
    begin(name)

    def corner(half, r):
        def outline(i):
            q = max(.05, r - i)
            a = half - i
            return [(2, -a)] + [(2, a), (a, a), (a, 2)] + [(-a, 2)] + arc(-a + q, -a + q, q, 180, 270, 5)
        return outline

    parts = []
    for color, levels, top in LAYERS:
        shell = [[(x, y, z) for x, y in corner(2, 1.3)(max(inset, .001))] for inset, z in levels]
        parts.append(loft(shell, color, top=top))
    parts += groove(corner(.6, .55))
    parts += [panel(.45, -1.78, 1.9, 0), panel(-1.78, .45, 1.9, -90)]
    join(name, parts)
    finish(name)


if __name__ == "__main__":
    only = export_asset.cli_args()
    for key, make in dict(wall=walls, floor=floor, curb=curb, post=posts, door=door, counter=counter).items():
        if not only or key in only:
            make()
