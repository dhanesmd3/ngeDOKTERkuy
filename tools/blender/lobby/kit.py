"""Shapes, colors and pictures shared by the Lobby models. 1 unit = 1 stud, front = -Y, up = +Z.

Every shape function returns a mesh object that already carries its color. `join` merges them into the final,
named mesh. `finish` checks the asset with the rules of export_asset.py and saves assets/blender/<Name>.blend.
Run a model script:  blender --background --factory-startup --python-exit-code 1 --python tools/blender/lobby/<file>.py
Pictures:            blender --background --factory-startup --python-exit-code 1 --python tools/blender/lobby/shot.py -- <Name> ...
"""
import math
import sys
from pathlib import Path

import bmesh
import bpy
from mathutils import Euler, Matrix, Vector, noise

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / "tools" / "blender"))
import export_asset  # noqa: E402
from new_asset import blend_path, fail, paint_material, save, setup_scene  # noqa: E402

# Art Bible §3 plus the soft tones the Lobby already uses.
C = dict(
    ink="#143B36", teal="#17655A", tealmid="#35A08F", mint="#BFE6DF", cream="#FFF4DC", white="#FFFFFF",
    steel="#C9DDE2", steeldark="#7D949A", wood="#D9A066", yellow="#FFD23F", green="#2FAE66", greenlight="#A9E5B8",
    amber="#FF9F1C", warmgray="#B8ADA3", glass="#BFE6FF", glassdark="#5D9CC4", charcoal="#2E3A3D",
    blue="#4D7CFF", bluedark="#2F55C9", orange="#FF8A1C", orangedark="#C85F00", pink="#E84393", pinkdark="#A81E63",
    purple="#9A62D8", purpledark="#6D3FA8", gown="#A9DCEC", heart="#FF6FA3", blush="#F59AA8", line="#3A2218",
    lilac="#CDB9F0", rose="#FFC2D6", sky="#8CCBF2",
    skin1="#F7D3B0", skin2="#F2C39B", skin3="#E0A57C", skin4="#C98D62", skin5="#8A5A3C", bear="#C98A4B", bearlight="#F0CFA0",
)


def rgb(color):
    """'yellow', '#FFD23F' or (r, g, b) in 0..1 sRGB."""
    if isinstance(color, str):
        h = C.get(color, color).lstrip("#")
        return tuple(int(h[i:i + 2], 16) / 255 for i in (0, 2, 4))
    return tuple(color[:3])


def mix(a, b, t):
    return tuple(x + (y - x) * t for x, y in zip(rgb(a), rgb(b)))


# ---------------------------------------------------------------- basics

def begin(name):
    """Empty scene for one asset. Call first."""
    setup_scene(name)


def _obj(bm, color, smooth=True, angle=40):
    mesh = bpy.data.meshes.new("piece")
    bm.normal_update()
    bm.to_mesh(mesh)
    bm.free()
    o = bpy.data.objects.new("piece", mesh)
    bpy.context.scene.collection.objects.link(o)
    if smooth:
        soften(o, angle)
    paint(o, color)
    return o


def soften(o, angle=40):
    """Smooth shading, except on edges sharper than `angle` degrees."""
    for p in o.data.polygons:
        p.use_smooth = True
    o.data.set_sharp_from_angle(angle=math.radians(angle))
    return o


def paint(o, color):
    """One color, or a function (center: Vector, normal: Vector) -> color for each face."""
    mesh = o.data
    layer = mesh.color_attributes.get("Col") or mesh.color_attributes.new("Col", "BYTE_COLOR", "CORNER")
    pick = color if callable(color) else None
    flat = None if pick else (*rgb(color), 1)
    for p in mesh.polygons:
        c = flat or (*rgb(pick(p.center, p.normal)), 1)
        for i in p.loop_indices:
            layer.data[i].color_srgb = c
    mesh.color_attributes.active_color = layer
    return o


def move(o, at=(0, 0, 0), rot=(0, 0, 0), scale=(1, 1, 1)):
    """Moves the mesh itself. rot in degrees, order XYZ. Returns the object."""
    s = (scale,) * 3 if isinstance(scale, (int, float)) else scale
    m = Matrix.LocRotScale(Vector(at), Euler([math.radians(a) for a in rot]), Vector(s))
    o.data.transform(m)
    if m.determinant() < 0:
        o.data.flip_normals()
    return o


def copy(o, at=(0, 0, 0), rot=(0, 0, 0), scale=(1, 1, 1), color=None):
    n = o.copy()
    n.data = o.data.copy()
    bpy.context.scene.collection.objects.link(n)
    move(n, at, rot, scale)
    if color:
        paint(n, color)
    return n


def both(objs):
    """The given piece(s) and their mirror image on the other side (x -> -x), as a flat list."""
    objs = flat(objs)
    return objs + [copy(o, scale=(-1, 1, 1)) for o in objs]


def flat(objs):
    if isinstance(objs, bpy.types.Object):
        return [objs]
    return [x for o in objs for x in flat(o)]


def bend(o, fn):
    """Moves every vertex: fn(Vector) -> Vector or tuple. Shade again when the shape changes a lot: soften(o)."""
    for vert in o.data.vertices:
        vert.co = fn(vert.co.copy())
    o.data.update()
    return o


def wobble(o, amount=.03, size=1.0, seed=0):
    """Soft unevenness for cloth, always the same result."""
    normals = [v.normal.copy() for v in o.data.vertices]
    for v, n in zip(o.data.vertices, normals):
        v.co += n * noise.noise(v.co / size + Vector((seed * 7.3, seed * 3.1, seed))) * amount
    o.data.update()
    return o


def modifier(o, kind, **settings):
    m = o.modifiers.new(kind, kind)
    for k, v in settings.items():
        setattr(m, k, v)
    graph = bpy.context.evaluated_depsgraph_get()
    mesh = bpy.data.meshes.new_from_object(o.evaluated_get(graph), depsgraph=graph)
    o.modifiers.clear()
    old = o.data
    o.data = mesh
    bpy.data.meshes.remove(old)
    return o


def tris(objs):
    total = 0
    for o in flat(objs):
        o.data.calc_loop_triangles()
        total += len(o.data.loop_triangles)
    return total


# ---------------------------------------------------------------- shapes (centered on `at`)

def rbox(size, at=(0, 0, 0), color="white", r=.15, seg=2, rot=(0, 0, 0), top=(1, 1), cuts=(0, 0, 0)):
    """Box with round edges. `top` scales the upper face (taper). `cuts` adds loops along x, y, z for bending."""
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1)
    for v in bm.verts:
        k = top if v.co.z > 0 else (1, 1)
        v.co = Vector((v.co.x * size[0] * k[0], v.co.y * size[1] * k[1], v.co.z * size[2]))
    r = min(r, min(size) * .49)
    if r > 0:
        bmesh.ops.bevel(bm, geom=bm.edges[:], offset=r, segments=seg, profile=.5, affect="EDGES", clamp_overlap=True)
    for axis, n in enumerate(cuts):
        for i in range(n):
            co = Vector()
            co[axis] = ((i + 1) / (n + 1) - .5) * (size[axis] - 2 * r)
            no = Vector()
            no[axis] = 1
            bmesh.ops.bisect_plane(bm, geom=bm.verts[:] + bm.edges[:] + bm.faces[:], plane_co=co, plane_no=no)
    return move(_obj(bm, color, angle=60 if seg > 1 else 40), at, rot)


def cyl(d, h, at=(0, 0, 0), color="white", sides=20, r=0, seg=2, rot=(0, 0, 0), d2=None):
    """Upright cylinder; d2 = upper diameter; r = round rim. rot=(90,0,0) lays it along Y, (0,90,0) along X."""
    d2 = d if d2 is None else d2
    if not r:
        return lathe([(0, -h / 2), (d / 2, -h / 2), (d2 / 2, h / 2), (0, h / 2)], at, color, sides, rot)
    r = min(r, h * .49, d * .49, d2 * .49)
    arc = [(math.sin(a), math.cos(a)) for a in (math.pi / 2 * i / seg for i in range(seg + 1))]
    low = [(d / 2 - r + r * s, -h / 2 + r - r * c) for s, c in arc]
    high = [(d2 / 2 - r + r * s, h / 2 - r + r * c) for s, c in reversed(arc)]
    return lathe([(0, -h / 2), *low, *high, (0, h / 2)], at, color, sides, rot)


def lathe(profile, at=(0, 0, 0), color="white", sides=20, rot=(0, 0, 0), angle=40):
    """Turns a profile [(radius, z), ...] listed from bottom to top around Z. Radius 0 closes the end."""
    bm = bmesh.new()
    rings = []
    for radius, z in profile:
        if radius < 1e-5:
            rings.append([bm.verts.new((0, 0, z))])
        else:
            rings.append([bm.verts.new((radius * math.cos(t), radius * math.sin(t), z))
                          for t in (2 * math.pi * i / sides for i in range(sides))])
    for a, b in zip(rings, rings[1:]):
        for i in range(sides):
            j = (i + 1) % sides
            quad = [a[i % len(a)], a[j % len(a)], b[j % len(b)], b[i % len(b)]]
            face = [v for k, v in enumerate(quad) if v not in quad[:k]]
            if len(face) > 2:
                bm.faces.new(face)
    return move(_obj(bm, color, angle=angle), at, rot)


def ball(size, at=(0, 0, 0), color="white", sides=16, rings=10, rot=(0, 0, 0)):
    """Stretched ball. 16 x 10 = 288 triangles; use 10 x 6 for small ones."""
    s = (size,) * 3 if isinstance(size, (int, float)) else size
    bm = bmesh.new()
    bmesh.ops.create_uvsphere(bm, u_segments=sides, v_segments=rings, radius=.5)
    return move(move(_obj(bm, color, angle=80), scale=s), at, rot)


def spline(points, steps=4, closed=False):
    """Smooth path through the points (Catmull-Rom)."""
    p = [Vector(x) for x in points]
    n = len(p)
    out = []
    for i in range(n if closed else n - 1):
        a, b, c, d = ((p[(i + k) % n] if closed else p[min(max(i + k, 0), n - 1)]) for k in (-1, 0, 1, 2))
        for s in range(steps):
            t = s / steps
            out.append(.5 * ((2 * b) + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3))
    return out if closed else out + [p[-1]]


def tube(points, d, color="white", sides=8, smooth=4, closed=False, d2=None, flat_=1.0, caps=True, at=(0, 0, 0), rot=(0, 0, 0)):
    """Round pipe through the points. d2 = width at the end. flat_ < 1 squashes the section (straps, tails)."""
    path = spline(points, smooth, closed) if smooth > 1 and len(points) > 2 else [Vector(x) for x in points]
    n = len(path)
    bm = bmesh.new()
    rings, up = [], None
    for i, p in enumerate(path):
        before = path[i - 1] if i or closed else p
        after = path[(i + 1) % n] if i < n - 1 or closed else p
        way = (after - before).normalized()
        if up is None:
            up = way.orthogonal().normalized() if abs(way.z) > .9 else (Vector((0, 0, 1)) - way * way.z).normalized()
        up = (up - way * up.dot(way)).normalized()
        side = way.cross(up)
        w = (d + ((d if d2 is None else d2) - d) * i / max(1, n - 1)) / 2
        rings.append([bm.verts.new(p + side * math.cos(t) * w + up * math.sin(t) * w * flat_)
                      for t in (2 * math.pi * k / sides for k in range(sides))])
    pairs = list(zip(rings, rings[1:])) + ([(rings[-1], rings[0])] if closed else [])
    for a, b in pairs:
        for i in range(sides):
            j = (i + 1) % sides
            bm.faces.new((a[i], a[j], b[j], b[i]))
    if caps and not closed:
        bm.faces.new(list(reversed(rings[0])))
        bm.faces.new(rings[-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
    return move(_obj(bm, color, angle=50), at, rot)


def plate(outline, depth, at=(0, 0, 0), color="white", r=.05, seg=1, rot=(0, 0, 0), puff=0):
    """Flat shape from a 2D outline [(x, z), ...] facing -Y, `depth` thick, front edge rounded by r.
    puff > 0 lifts the middle of the front like a cushion."""
    area = sum(a[0] * b[1] - b[0] * a[1] for a, b in zip(outline, outline[1:] + outline[:1]))
    pts = outline if area > 0 else outline[::-1]
    bm = bmesh.new()
    front = bm.faces.new([bm.verts.new((x, -depth / 2, z)) for x, z in pts])
    back = bmesh.ops.extrude_face_region(bm, geom=[front])
    bmesh.ops.translate(bm, verts=[g for g in back["geom"] if isinstance(g, bmesh.types.BMVert)], vec=(0, depth, 0))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
    if r > 0:
        rim = [e for e in bm.edges if all(v.co.y < 0 for v in e.verts)]
        bmesh.ops.bevel(bm, geom=rim, offset=min(r, depth * .9), segments=seg, profile=.5, affect="EDGES", clamp_overlap=True)
    if puff:
        bm.faces.ensure_lookup_table()
        face = max((f for f in bm.faces if f.normal.y < -.9), key=lambda f: f.calc_area())
        bmesh.ops.poke(bm, faces=[face], offset=puff)
    bmesh.ops.triangulate(bm, faces=[f for f in bm.faces if len(f.verts) > 4])
    return move(_obj(bm, color, angle=50 if not puff else 70), at, rot)


def heart_outline(w=1.0, n=22):
    pts = [(16 * math.sin(t) ** 3, 13 * math.cos(t) - 5 * math.cos(2 * t) - 2 * math.cos(3 * t) - math.cos(4 * t))
           for t in (2 * math.pi * i / n for i in range(n))]
    return [(x * w / 32, (z + 2.5) * w / 32) for x, z in pts]


def heart(w, depth, at=(0, 0, 0), color="heart", rot=(0, 0, 0), n=22, r=.05, puff=0):
    """The hospital's emblem. Never use a cross."""
    return plate(heart_outline(w, n), depth, at, color, r, 1, rot, puff)


def pulse(w, d, at=(0, 0, 0), color="white", rot=(0, 0, 0)):
    """Heartbeat line in the XZ plane. Wide zigzag, so it never reads as a cross."""
    p = [(-.5, 0), (-.32, 0), (-.17, .2), (.13, -.2), (.28, 0), (.5, 0)]
    return tube([(x * w, 0, z * w) for x, z in p], d, color, 6, 1, at=at, rot=rot)


def cushion(size, at=(0, 0, 0), color="white", rot=(0, 0, 0), n=(8, 8), puff=1.0, pinch=.35):
    """Pillow or mattress: thick in the middle, thin at the seam, corners pulled in a little."""
    bm = bmesh.new()
    nx, ny = n
    layers = []
    for side in (-1, 1):
        grid = []
        for i in range(nx + 1):
            row = []
            for j in range(ny + 1):
                u, v = i / nx * 2 - 1, j / ny * 2 - 1
                e = max(0, (1 - abs(u) ** 3.5) * (1 - abs(v) ** 3.5)) ** .42
                pull = 1 - pinch * .22 * (1 - abs(v)) * abs(u) ** 6
                pull2 = 1 - pinch * .22 * (1 - abs(u)) * abs(v) ** 6
                edge = i in (0, nx) or j in (0, ny)
                if side == 1 and edge:
                    row.append(layers[0][i][j])
                else:
                    row.append(bm.verts.new((u * pull * size[0] / 2, v * pull2 * size[1] / 2, side * e * puff * size[2] / 2)))
            grid.append(row)
        layers.append(grid)
        for i in range(nx):
            for j in range(ny):
                q = [grid[i][j], grid[i + 1][j], grid[i + 1][j + 1], grid[i][j + 1]]
                bm.faces.new(q if side == 1 else q[::-1])
    return move(_obj(bm, color, angle=75), at, rot)


def sheet(fn, nu, nv, thick=.08, color="white", at=(0, 0, 0), rot=(0, 0, 0), angle=60):
    """Cloth from a function fn(u, v) -> (x, y, z), u and v in 0..1, given a thickness. For blankets, collars, folds."""
    bm = bmesh.new()
    g = [[bm.verts.new(fn(i / nu, j / nv)) for j in range(nv + 1)] for i in range(nu + 1)]
    for i in range(nu):
        for j in range(nv):
            bm.faces.new((g[i][j], g[i + 1][j], g[i + 1][j + 1], g[i][j + 1]))
    o = _obj(bm, color, angle=angle)
    if thick:
        modifier(o, "SOLIDIFY", thickness=thick, offset=0)
        soften(o, angle)
        paint(o, color)
    return move(o, at, rot)


def fuse(objs, count, color=None, voxel=.07, smooth=6, factor=.5, symmetric=False, angle=80):
    """Melts overlapping pieces into ONE soft skin with about `count` triangles. The way to get plush and vinyl shapes.
    Only for pieces of one color: fuse skin, clothes and hair separately and let them overlap. Deletes the pieces."""
    objs = flat(objs)
    color = color or tuple(objs[0].data.color_attributes["Col"].data[0].color_srgb[:3])
    o = _merge(objs)
    modifier(o, "REMESH", mode="VOXEL", voxel_size=voxel, adaptivity=0)
    if smooth:
        modifier(o, "SMOOTH", factor=factor, iterations=smooth)
    now = tris(o)
    if now > count:
        modifier(o, "DECIMATE", decimate_type="COLLAPSE", ratio=count / now, use_symmetry=symmetric, symmetry_axis="X")
    soften(o, angle)
    return paint(o, color)


def cut(o, tool, color=None):
    """Takes `tool` out of `o` (boolean difference). Deletes the tool."""
    modifier(o, "BOOLEAN", operation="DIFFERENCE", object=tool, solver="EXACT")
    bpy.data.objects.remove(tool)
    if color:
        paint(o, color)
    return soften(o)


def slim(o, count, angle=60):
    """Fewer triangles, same look."""
    now = tris(o)
    if now > count:
        modifier(o, "DECIMATE", decimate_type="COLLAPSE", ratio=count / now)
    return soften(o, angle)


# ---------------------------------------------------------------- finishing

def _merge(objs):
    bm = bmesh.new()
    mesh = bpy.data.meshes.new("merged")
    for o in objs:
        part = o.data.copy()
        part.transform(o.matrix_basis)
        bm.from_mesh(part)
        bpy.data.meshes.remove(part)
    bm.to_mesh(mesh)
    bm.free()
    out = bpy.data.objects.new("merged", mesh)
    bpy.context.scene.collection.objects.link(out)
    for o in objs:
        bpy.data.objects.remove(o)
    return out


def join(name, *objs, pivot=(0, 0, 0), tint=None):
    """The final mesh `name` in the Export collection. pivot = where its own zero point sits (hinge, wheel axle).
    tint: for white meshes that game code colors; only used for pictures (stored as the object color)."""
    o = _merge(flat(objs))
    o.name = o.data.name = name
    bm = bmesh.new()
    bm.from_mesh(o.data)
    bmesh.ops.triangulate(bm, faces=[f for f in bm.faces if len(f.verts) > 4])
    bmesh.ops.dissolve_degenerate(bm, dist=1e-4, edges=bm.edges[:])
    bm.to_mesh(o.data)
    bm.free()
    layer = o.data.color_attributes.get("Col")
    o.data.color_attributes.active_color = layer
    o.data.materials.clear()
    o.data.materials.append(paint_material())
    modifier(o, "WEIGHTED_NORMAL", keep_sharp=True, weight=50)
    o.data.name = name
    o.data.transform(Matrix.Translation(-Vector(pivot)))
    o.location = pivot
    o.color = (*[c ** 2.2 for c in rgb(tint)], 1) if tint else (1, 1, 1, 1)
    if tint:
        o["tint"] = tint if isinstance(tint, str) else "#%02X%02X%02X" % tuple(round(c * 255) for c in tint)
    for c in list(o.users_collection):
        c.objects.unlink(o)
    bpy.data.collections["Export"].objects.link(o)
    return o


def finish(name):
    """Checks the rules (names, budget, red, normals) and saves. Prints triangles per mesh."""
    loose = [o.name for o in bpy.context.scene.collection.objects]
    if loose:
        fail(f"{len(loose)} pieces were never joined: {loose[:5]}")
    bpy.context.view_layer.update()
    objects, total, size = export_asset.check(name)
    save(name)
    print(f"SAVED {blend_path(name).name}: {total} triangles, {size[0]:.2f} x {size[1]:.2f} x {size[2]:.2f} (x, y, z)")
    for o in objects:
        print(f"   {o.name}: {tris(o)}")
    return total
