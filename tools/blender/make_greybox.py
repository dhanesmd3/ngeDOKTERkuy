"""Membuat mesin greybox L01-L03 + kubus kalibrasi: satu .blend dan satu .fbx per aset.

blender --background --factory-startup --python-exit-code 1 --python tools/blender/make_greybox.py -- [Nama ...] [--preview FOLDER] [--force]
Tanpa nama: semua. Tanpa --force, .blend yang sudah ada tidak ditimpa supaya kerja tangan tidak hilang.
Koordinat dalam stud. Depan mesin (tempat dokter berdiri) = -Y.
"""
import math
import sys
from pathlib import Path

import bmesh
import bpy
from mathutils import Matrix, Vector

sys.path.insert(0, str(Path(__file__).resolve().parent))
import export_asset  # noqa: E402
import new_asset  # noqa: E402

# Palet resmi, sama dengan docs/04-Seni/Art-Bible.md.
INK, TEAL, MINT, WHITE, CREAM = "143B36", "1FA39A", "BFE6DF", "FFFFFF", "FFF4DC"
STEEL, STEEL_DARK, WOOD, TAN = "C9DDE2", "7D949A", "D9A066", "F4C597"
YELLOW, GREEN, GREEN_LIGHT, ORANGE, SKY = "FFD23F", "2FAE66", "A9E5B8", "FF9F1C", "5BC0EB"
POTION_BLUE, POTION_YELLOW, POTION_PINK = "3D6BFF", "FFC21A", "FF6FB1"
WATER, MINT_DARK = "2F8FD0", "7CCFC2"


class Shape:
    """Mengumpulkan bentuk dasar berwarna jadi satu mesh."""

    def __init__(self, name, location=(0, 0, 0)):
        self.name, self.location = name, Vector(location)
        self.bm = bmesh.new()
        self.col = self.bm.loops.layers.color.new("Col")

    def _add(self, piece, color, matrix):
        """Pindahkan satu bentuk tertutup ke mesh utama, normal keluar, satu warna."""
        bmesh.ops.transform(piece, matrix=matrix, verts=piece.verts)
        bmesh.ops.recalc_face_normals(piece, faces=piece.faces)
        rgb = [int(color[i:i + 2], 16) / 255 for i in (0, 2, 4)]
        made = {v: self.bm.verts.new(v.co) for v in piece.verts}
        for f in piece.faces:
            face = self.bm.faces.new([made[v] for v in f.verts])
            face.smooth = True
            for loop in face.loops:
                loop[self.col] = (*rgb, 1)
        piece.free()
        return self

    def box(self, w, d, h, x, y, z, color, bevel=0.18, tilt=0.0, turn=0.0):
        """Kotak bersudut tumpul. x, y = tengah, z = alas. tilt = putar sumbu X, turn = putar sumbu Z (derajat)."""
        b = bmesh.new()
        bmesh.ops.create_cube(b, size=1, matrix=Matrix.Diagonal((w, d, h, 1)))
        bevel = min(bevel, w * 0.45, d * 0.45, h * 0.45)
        if bevel > 0:
            bmesh.ops.bevel(b, geom=b.edges[:], offset=bevel, segments=2 if bevel > 0.15 else 1, profile=0.5, affect="EDGES")
        rot = Matrix.Rotation(math.radians(turn), 4, "Z") @ Matrix.Rotation(math.radians(tilt), 4, "X")
        return self._add(b, color, Matrix.Translation((x, y, z + h / 2)) @ rot)

    def cyl(self, r, h, x, y, z, color, top=None, seg=20, tilt=0.0, turn=0.0, bevel=0.08):
        """Silinder atau kerucut. top = jari-jari atas."""
        b = bmesh.new()
        top = r if top is None else top
        bmesh.ops.create_cone(b, cap_ends=True, segments=seg, radius1=r, radius2=top, depth=h)
        bevel = min(bevel, h * 0.4, min(r, top) * 0.4)
        if bevel > 0.01:
            rims = [e for e in b.edges if abs(e.verts[0].co.z - e.verts[1].co.z) < 1e-5]
            bmesh.ops.bevel(b, geom=rims, offset=bevel, segments=1, affect="EDGES")
        rot = Matrix.Rotation(math.radians(turn), 4, "Z") @ Matrix.Rotation(math.radians(tilt), 4, "X")
        return self._add(b, color, Matrix.Translation((x, y, z + h / 2)) @ rot)

    def ball(self, r, x, y, z, color, squash=1.0):
        """Bola. z = tengah."""
        b = bmesh.new()
        bmesh.ops.create_uvsphere(b, u_segments=16 if r > 0.4 else 10, v_segments=8 if r > 0.4 else 5, radius=r)
        return self._add(b, color, Matrix.Translation((x, y, z)) @ Matrix.Diagonal((1, 1, squash, 1)))

    def icon(self, points, x, y, z, size, color, h=0.06):
        """Gambar datar dari titik 2D (kisaran -1..1), untuk ikon lantai dan atap."""
        b = bmesh.new()
        base = [b.verts.new((px, py, 0)) for px, py in points]
        up = [b.verts.new((px, py, 1)) for px, py in points]
        b.faces.new(base[::-1])
        b.faces.new(up)
        for i in range(len(points)):
            j = (i + 1) % len(points)
            b.faces.new((base[i], base[j], up[j], up[i]))
        return self._add(b, color, Matrix.Translation((x, y, z)) @ Matrix.Diagonal((size, size, h, 1)))

    def arrow(self, x, y, z, size, color, turn=0, h=0.06):
        """Panah. turn 0 = ke belakang (+Y)."""
        a = math.radians(turn)
        points = [(0, 1), (0.95, 0), (0.4, 0), (0.4, -1), (-0.4, -1), (-0.4, 0), (-0.95, 0)]
        points = [(px * math.cos(a) - py * math.sin(a), px * math.sin(a) + py * math.cos(a)) for px, py in points]
        return self.icon(points, x, y, z, size, color, h)

    def mat(self, w, d, y, color, rim=INK):
        """Keset lantai: tempat dokter berdiri. Warnanya sama dengan warna atap mesin."""
        self.box(w, d, 0.06, 0, y, 0, rim, 0.02)
        return self.box(w - 0.3, d - 0.3, 0.05, 0, y, 0.05, color, 0.02)

    def bottle(self, kind, x, y, z, s=1.0):
        """Botol ramuan. Bentuknya beda per warna (docs/01-Desain/Mesin.md), terbaca juga oleh pemain buta warna."""
        if kind == "blue":  # bulat
            self.ball(0.62 * s, x, y, z + 0.6 * s, POTION_BLUE)
        elif kind == "yellow":  # kerucut
            self.cyl(0.78 * s, 1.15 * s, x, y, z, POTION_YELLOW, top=0.24 * s, seg=16, bevel=0.06)
        else:  # kotak
            self.box(1.15 * s, 1.15 * s, 1.15 * s, x, y, z, POTION_PINK, 0.14 * s)
        self.cyl(0.24 * s, 0.35 * s, x, y, z + 1.1 * s, WHITE, seg=10, bevel=0.03)
        return self.cyl(0.3 * s, 0.25 * s, x, y, z + 1.4 * s, WOOD, seg=10, bevel=0.04)

    def build(self, collection):
        self.bm.normal_update()
        mesh = bpy.data.meshes.new(self.name)
        self.bm.to_mesh(mesh)
        self.bm.free()
        mesh.set_sharp_from_angle(angle=math.radians(40))
        mesh.materials.append(new_asset.paint_material())
        mesh.color_attributes.active_color = mesh.color_attributes["Col"]
        obj = bpy.data.objects.new(self.name, mesh)
        obj.location = self.location
        collection.objects.link(obj)
        return obj


def ring(cx, cy, r, seg=16):
    return [(cx + r * math.cos(2 * math.pi * i / seg), cy + r * math.sin(2 * math.pi * i / seg)) for i in range(seg)]


def bed():
    s = Shape("Bed")
    s.box(8.6, 4.2, 0.5, 0, 0, 1.0, MINT_DARK)
    for x in (-3.6, 3.6):
        for y in (-1.6, 1.6):
            s.cyl(0.3, 1.1, x, y, 0, STEEL_DARK, seg=10)
    s.box(8.2, 3.8, 0.7, 0, 0, 1.45, WHITE, 0.3)
    s.box(0.5, 4.4, 2.6, -4.3, 0, 0.7, MINT_DARK, 0.22)
    s.box(0.45, 4.4, 1.6, 4.3, 0, 0.7, MINT_DARK, 0.2)
    s.box(1.7, 2.9, 0.5, -3.0, 0, 2.05, MINT, 0.24)
    s.box(2.5, 4.05, 0.75, 2.75, 0, 1.5, MINT_DARK, 0.25)  # selimut terlipat, menandai ujung kaki
    s.box(0.45, 4.1, 0.8, 1.5, 0, 1.5, MINT, 0.2)
    return [s]


def potion_cabinet():
    """Tiga pintu, masing-masing 3 stud, supaya tiap warna jadi target Aksi sendiri."""
    s = Shape("PotionCabinet")
    s.mat(9.4, 1.8, -2.8, TEAL)
    s.box(9.6, 3.4, 2.2, 0, 0, 0, CREAM)
    s.box(9.8, 3.6, 0.35, 0, 0, 2.1, TEAL, 0.12)  # warna atap = ciri mesin
    s.box(9.6, 0.6, 2.3, 0, 1.5, 2.3, CREAM)
    s.box(10.0, 0.9, 0.35, 0, 1.5, 4.5, TEAL, 0.12)
    for x, kind, color in ((-3, "blue", POTION_BLUE), (0, "yellow", POTION_YELLOW), (3, "pink", POTION_PINK)):
        s.box(2.5, 2.2, 0.14, x, -0.5, 2.42, color, 0.06)
        s.box(2.1, 1.8, 0.1, x, -0.5, 2.52, WHITE, 0.04)
        s.bottle(kind, x, -0.5, 2.6, 1.25)
        s.box(2.5, 0.14, 1.4, x, -1.72, 0.45, color, 0.06)  # daun pintu
        s.icon(ICON[kind], x, -2.8, 0.1, 0.62, WHITE)
    return [s]


def exit_door():
    s = Shape("ExitDoor")
    s.mat(8.0, 3.2, -2.2, GREEN)  # area antar 3 x 8 stud
    s.arrow(0, -2.2, 0.1, 1.3, WHITE)
    s.arrow(-2.7, -2.2, 0.1, 0.8, GREEN_LIGHT)
    s.arrow(2.7, -2.2, 0.1, 0.8, GREEN_LIGHT)
    for x in (-3.9, 3.9):
        s.box(0.9, 1.3, 5.2, x, 0, 0, GREEN)
        s.box(1.1, 1.5, 0.5, x, 0, 0, INK, 0.12)
    s.box(9.0, 1.7, 1.0, 0, 0, 5.0, GREEN)
    s.box(5.0, 1.2, 0.14, 0, 0, 5.98, WHITE, 0.05)
    s.arrow(0, 0, 6.1, 0.5, GREEN)
    for x in (-1.6, 1.6):
        s.arrow(x, 0, 6.1, 0.5, GREEN)
    s.box(6.9, 1.0, 0.1, 0, 0, 0, INK, 0.03)
    leaves = []
    for name, side in (("ExitDoor_LeafL", -1), ("ExitDoor_LeafR", 1)):  # pivot di engsel
        leaf = Shape(name, (side * 3.4, 0, 0))
        leaf.box(3.3, 0.35, 4.7, -side * 1.68, 0, 0.15, WHITE, 0.12)
        leaf.box(1.9, 0.45, 1.8, -side * 1.68, 0, 2.4, SKY, 0.12)
        leaf.box(0.3, 0.7, 0.9, -side * 2.9, 0, 1.5, YELLOW, 0.1)
        leaves.append(leaf)
    return [s, *leaves]


def potion_machine():
    s = Shape("PotionMachine")
    s.mat(6.4, 1.9, -3.6, ORANGE)
    s.arrow(0, -3.6, 0.1, 0.65, WHITE)
    s.arrow(-1.9, -3.6, 0.1, 0.65, WHITE, 90)
    s.arrow(1.9, -3.6, 0.1, 0.65, WHITE, -90)
    s.box(7.2, 5.0, 2.4, 0, 0, 0, CREAM, 0.3)
    s.box(7.4, 5.2, 0.35, 0, 0, 2.3, ORANGE, 0.14)  # warna atap = ciri mesin
    # kuali besar di kiri: lingkaran cairan jadi ciri utama dari atas
    s.cyl(1.95, 1.5, -1.45, 0.55, 2.6, STEEL, top=2.1, seg=24)
    s.cyl(2.2, 0.35, -1.45, 0.55, 3.9, INK, seg=24)
    liquid = Shape("PotionMachine_Liquid", (-1.45, 0.55, 4.1))  # putih: diwarnai kode lewat MeshPart.Color
    liquid.cyl(1.8, 0.2, 0, 0, 0, WHITE, seg=24)
    for x, y, r in ((-0.65, 0.35, 0.45), (0.45, -0.45, 0.32), (0.5, 0.8, 0.25)):
        liquid.ball(r, x, y, 0.22, WHITE, 0.7)
    s.cyl(0.16, 3.2, -0.75, 1.2, 3.6, WOOD, seg=8, tilt=-28, turn=-30)
    # tiga tabung warna di kanan belakang
    for y, color in ((1.8, POTION_BLUE), (0.65, POTION_YELLOW), (-0.5, POTION_PINK)):
        s.cyl(0.5, 1.7, 2.5, y, 2.6, color, seg=14)
        s.cyl(0.6, 0.2, 2.5, y, 2.6, INK, seg=14)
    s.box(0.35, 3.2, 0.35, 1.6, 0.65, 3.2, STEEL_DARK, 0.1)
    # papan tombol panah miring ke arah dokter
    s.box(4.0, 1.5, 0.35, -1.2, -2.0, 2.75, INK, 0.12, tilt=25)
    for i, turn in enumerate((90, 0, 180, -90)):
        s.box(0.75, 0.75, 0.2, -2.6 + i * 0.93, -2.05, 3.0, YELLOW, 0.08, tilt=25)
    s.box(1.7, 1.2, 0.2, 2.5, -2.0, 2.65, INK, 0.08)
    s.cyl(0.55, 0.12, 2.5, -2.0, 2.82, STEEL, seg=16)  # tempat botol jadi keluar
    return [s, liquid]


def mop_station():
    s = Shape("MopStation")
    s.mat(4.2, 1.6, -2.5, SKY)
    s.icon(ICON["drop"], 0, -2.55, 0.1, 0.6, WHITE)
    s.cyl(1.45, 1.7, 0, 0, 0.35, SKY, top=1.7, seg=24)
    s.cyl(1.8, 0.3, 0, 0, 1.9, WHITE, seg=24)
    s.cyl(1.5, 0.1, 0, 0, 2.14, WATER, seg=24)
    for x, y, r in ((-0.7, -0.6, 0.35), (-0.15, -0.95, 0.24), (-0.95, 0.05, 0.2)):
        s.ball(r, x, y, 2.25, WHITE, 0.6)
    for x in (-1.0, 1.0):
        for y in (-0.9, 0.9):
            s.ball(0.32, x, y, 0.32, INK)
    s.box(1.9, 1.0, 0.7, 0.55, 0.75, 1.95, YELLOW, 0.16)  # pemeras
    mop = Shape("MopStation_Mop", (0.55, 0.5, 2.3))  # diambil pemain, jadi mesh terpisah
    mop.cyl(0.17, 4.4, 0.0, 1.0, -0.2, WOOD, seg=10, tilt=-28)
    mop.ball(0.28, 0.0, 2.05, 3.95, YELLOW)
    for i in range(5):
        mop.box(0.42, 1.1, 0.5, -0.84 + i * 0.42, -0.35, 0.25, CREAM if i % 2 else WHITE, 0.18)
    mop.box(2.1, 0.5, 0.4, 0, 0.1, 0.55, YELLOW, 0.12)
    return [s, mop]


def calibration():
    """Kubus tepat 4 x 4 x 4 stud. Kuning = depan (-Y), biru = kanan (+X), hijau = atas."""
    s = Shape("Prop_Calibration")
    for normal, color in (((0, -1, 0), YELLOW), ((0, 1, 0), INK), ((1, 0, 0), POTION_BLUE), ((-1, 0, 0), POTION_PINK),
                          ((0, 0, 1), GREEN), ((0, 0, -1), WHITE)):
        n = Vector(normal)
        rot = n.to_track_quat("Z", "Y").to_matrix().to_4x4()
        rgb = [int(color[i:i + 2], 16) / 255 for i in (0, 2, 4)]
        corners = [Vector((0, 0, 2)) + rot @ Vector((x, y, 2)) for x, y in ((-2, -2), (2, -2), (2, 2), (-2, 2))]
        face = s.bm.faces.new([s.bm.verts.new(c) for c in corners])
        for loop in face.loops:
            loop[s.col] = (*rgb, 1)
    bmesh.ops.remove_doubles(s.bm, verts=s.bm.verts, dist=1e-4)
    return [s]


ICON = {
    "blue": ring(0, 0, 0.9),
    "yellow": [(r * math.sin(math.radians(i * 36)), r * math.cos(math.radians(i * 36))) for i in range(10) for r in (1.1 if i % 2 == 0 else 0.5,)],
    "pink": [(-0.8, -0.8), (0.8, -0.8), (0.8, 0.8), (-0.8, 0.8)],
    "drop": [(0, 1.1)] + [(0.75 * math.cos(math.radians(a)), -0.25 + 0.75 * math.sin(math.radians(a))) for a in range(30, -211, -20)],
}
ASSETS = {
    "Bed": bed,
    "PotionCabinet": potion_cabinet,
    "ExitDoor": exit_door,
    "PotionMachine": potion_machine,
    "MopStation": mop_station,
    "Prop_Calibration": calibration,
}


def make(name):
    collection = new_asset.setup_scene(name)
    for shape in ASSETS[name]():
        shape.build(collection)
    new_asset.save(name)
    export_asset.export(name)


def render(folder, filename, target, width, height, stud_high=None, distance=60, tilt=58):
    """tilt 90 = lurus dari atas (ortografis). 58 = sudut kamera game."""
    scene = bpy.context.scene
    camera = scene.camera
    a = math.radians(tilt)
    offset = Vector((0, -math.cos(a), math.sin(a))) * distance
    camera.location = Vector(target) + offset
    camera.rotation_euler = (-offset).to_track_quat("-Z", "Y").to_euler() if tilt < 90 else (0, 0, 0)
    camera.data.type = "ORTHO" if tilt == 90 else "PERSP"
    camera.data.sensor_fit = "VERTICAL"
    if tilt == 90:
        camera.data.ortho_scale = stud_high
    else:
        camera.data.angle_y = 2 * math.atan(stud_high / 2 / distance)
    scene.render.resolution_x, scene.render.resolution_y = width, height
    scene.render.filepath = str(Path(folder) / filename)
    bpy.ops.render.render(write_still=True)


def preview(names, folder):
    """Render dari berkas .blend yang sudah tersimpan, jadi kerja tangan juga ikut terlihat."""
    Path(folder).mkdir(parents=True, exist_ok=True)
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    scene.view_settings.view_transform = "Standard"
    scene.world = bpy.data.worlds.new("World")
    if not scene.world.node_tree:
        scene.world.use_nodes = True
    background = next(n for n in scene.world.node_tree.nodes if n.type == "BACKGROUND")
    background.inputs[0].default_value = (0.8, 0.93, 1, 1)
    background.inputs[1].default_value = 0.45
    sun = bpy.data.objects.new("Sun", bpy.data.lights.new("Sun", "SUN"))
    sun.data.energy, sun.data.angle = 2.2, 0.1
    sun.rotation_euler = (math.radians(32), math.radians(-24), 0)
    camera = bpy.data.objects.new("Camera", bpy.data.cameras.new("Camera"))
    camera.data.clip_end = 500
    scene.collection.objects.link(sun)
    scene.collection.objects.link(camera)
    scene.camera = camera

    ground = Shape("Ground")
    ground.box(200, 120, 1, 0, 0, -1.01, "E8F2F0", 0)
    ground.build(scene.collection)

    groups, x = {}, 0
    for name in names:
        with bpy.data.libraries.load(str(new_asset.blend_path(name))) as (_src, dst):
            dst.collections = ["Export"]
        collection = dst.collections[0]
        scene.collection.children.link(collection)
        bpy.context.view_layer.update()
        corners = [o.matrix_world @ Vector(c) for o in collection.objects for c in o.bound_box]
        width = max(c.x for c in corners) - min(c.x for c in corners)
        x += width / 2
        for o in collection.objects:
            o.location.x += x
        groups[name] = x
        # orang-orangan seukuran avatar di depan mesin, warna dokter
        person = Shape(f"Person{len(groups)}", (x + width / 2 + 1.6, -3.2, 0))
        color = ("4D7CFF", "FF8A1C", "E84393", "9A62D8")[len(groups) % 4]
        person.cyl(1.35, 0.06, 0, 0, 0.02, color, seg=24).box(2, 1, 2, 0, 0, 0, color).box(3.6, 1, 2, 0, 0, 2, color)
        person.ball(1.0, 0, 0, 4.7, "F2C39B").ball(1.04, 0, 0.12, 4.95, color, 0.8)
        person.build(scene.collection)
        x += width / 2 + 3.6
    for name, cx in groups.items():
        render(folder, f"{name}_top.png", (cx, -1, 0), 480, 480, 13, tilt=90)
        render(folder, f"{name}_game.png", (cx, -1, 1), 480, 480, 13)
    middle = (x - 3.6) / 2
    render(folder, "lineup_phone.png", (middle, -1, 1), 844, 390, 30)  # ukuran logis layar HP


def main():
    args = new_asset.cli_args()
    folder = None
    if "--preview" in args:
        i = args.index("--preview")
        if i + 1 >= len(args):
            new_asset.fail("--preview butuh nama folder.")
        folder = args[i + 1]
        del args[i:i + 2]
    names = [a for a in args if not a.startswith("--")] or list(ASSETS)
    for name in names:
        if name not in ASSETS:
            new_asset.fail(f"greybox '{name}' belum ada. Pilihan: {', '.join(ASSETS)}.")
    for name in names:
        if new_asset.blend_path(name).exists() and "--force" not in args:
            print(f"LEWATI: {name}.blend sudah ada (pakai --force untuk menimpa).")
        else:
            make(name)
    if folder:
        preview(names, folder)


if __name__ == "__main__":
    main()
