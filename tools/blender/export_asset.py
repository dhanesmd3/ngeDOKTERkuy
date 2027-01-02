"""Memeriksa satu .blend lalu mengekspornya ke assets/models/<Nama>.fbx.

blender --background --factory-startup assets/blender/Bed.blend --python-exit-code 1 --python tools/blender/export_asset.py
Tambahkan "-- --check" untuk memeriksa saja tanpa mengekspor.
"""
import colorsys
import re
import sys
from pathlib import Path

import bmesh
import bpy
from mathutils import Vector

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(Path(__file__).resolve().parent))
from new_asset import cli_args, fail  # noqa: E402

ROBLOX_MAX_TRIS = 20000  # per mesh, create.roblox.com/docs/art/modeling/specifications
MAX_STUDS = 2048
# Anggaran segitiga per berkas dan tinggi maksimum (stud). Nilai awal, lihat docs/04-Seni/Pipeline-Blender.md.
BUDGET = {
    "Machine": (3000, 8),
    "Item": (500, 4),
    "Tool": (2000, 4),
    "Prop": (1000, 8),
    "Patient": (4000, 8),
    "Wear": (800, 4),
    "Map": (40000, 40),
    "Lobby": (15000, 40),
}
# Budget for one file that needs another number than its kind: seen from close by in the Lobby, or many small copies.
BUDGET_FOR = {
    "Wear_DoctorSuit": 2600,
    **dict.fromkeys(("Item_DollSleepy", "Item_DollLaugh", "Item_DollBrave", "Item_DollCool", "Item_DollBunny", "Item_DollGrumpy"), 1600),
    "Lobby_WardBed": 2200,
    "Lobby_BounceBed": 2800,
    "Lobby_Bassinet": 700,
    "Lobby_Ambulance": 7000,
    "Lobby_AmbulanceSmall": 2500,
    "Lobby_HeartMascot": 3200,
    "Lobby_Teddy": 1800,
    "Lobby_Wheelchair": 2600,
    "Lobby_Helicopter": 3500,
    "Lobby_Entrance": 9000,
    "Lobby_Tower": 9000,
}
SAFE_NAME = r"[A-Z][A-Za-z0-9]*"


def machine_ids():
    text = (ROOT / "docs/00-Dasar/Kontrak-Inti.md").read_text(encoding="utf8")
    section = text.split("\n## 6. ")[1].split("\n## ")[0]
    return re.findall(r"^\| `(\w+)`", section, re.M)


def asset_type(name):
    """Jenis aset dari namanya. Mesin memakai ID kontrak tanpa awalan."""
    if name in machine_ids():
        return "Machine"
    m = re.fullmatch(rf"({'|'.join(k for k in BUDGET if k != 'Machine')})_{SAFE_NAME}", name)
    if not m:
        kinds = ", ".join(f"{k}_" for k in BUDGET if k != "Machine")
        fail(f"nama '{name}' tidak dikenal. Pakai ID mesin dari Kontrak Inti §6, atau awalan {kinds} diikuti PascalCase, contoh Item_PotionBlue.")
    return m.group(1)


def is_red(r, g, b):
    h, s, v = colorsys.rgb_to_hsv(r, g, b)
    return s > 0.6 and v > 0.45 and (h < 12 / 360 or h > 348 / 360)


def check(name):
    """Mengembalikan (daftar objek, jumlah segitiga, ukuran). Berhenti dengan semua masalah sekaligus."""
    kind = asset_type(name)
    budget, max_height = BUDGET[kind]
    budget = BUDGET_FOR.get(name, budget)
    bad = []
    units = bpy.context.scene.unit_settings
    if units.system != "NONE" or abs(units.scale_length - 1) > 1e-6:
        bad.append("satuan scene harus None dengan Unit Scale 1 (Scene Properties > Units). 1 unit = 1 stud.")
    collection = bpy.data.collections.get("Export")
    if not collection or not collection.all_objects:
        fail("koleksi 'Export' tidak ada atau kosong. Taruh semua yang mau diekspor di sana.")

    objects = list(collection.all_objects)
    names = [o.name for o in objects]
    if name not in names:
        bad.append(f"harus ada satu objek utama bernama persis '{name}' (sekarang: {', '.join(names)}).")

    depsgraph = bpy.context.evaluated_depsgraph_get()
    total, low, high = 0, [1e9] * 3, [-1e9] * 3
    for o in objects:
        if o.type != "MESH":
            bad.append(f"'{o.name}' bertipe {o.type}. Hanya mesh yang boleh ada di Export.")
            continue
        if not re.fullmatch(rf"{re.escape(name)}(_{SAFE_NAME})?", o.name):
            bad.append(f"'{o.name}' salah nama. Pakai '{name}' atau '{name}_Bagian', tanpa spasi dan tanpa .001.")
        if o.parent:
            bad.append(f"'{o.name}' punya parent. Lepas dulu: Alt+P > Clear and Keep Transformation.")
        if any(abs(s - 1) > 1e-4 for s in o.scale):
            bad.append(f"skala '{o.name}' belum di-apply ({', '.join(f'{s:.3f}' for s in o.scale)}). Ctrl+A > Scale.")
        if any(abs(r) > 1e-4 for r in o.rotation_euler):
            bad.append(f"rotasi '{o.name}' belum di-apply. Ctrl+A > Rotation.")
        if o.name == name and o.location.length > 1e-4:
            bad.append(f"objek utama '{name}' harus di titik 0,0,0. Geser mesh di Edit Mode, bukan objeknya.")

        evaluated = o.evaluated_get(depsgraph)
        mesh = evaluated.to_mesh()
        mesh.calc_loop_triangles()
        tris = len(mesh.loop_triangles)
        total += tris
        if not tris:
            bad.append(f"'{o.name}' tidak punya permukaan.")
        if tris > ROBLOX_MAX_TRIS:
            bad.append(f"'{o.name}' {tris} segitiga. Batas Roblox {ROBLOX_MAX_TRIS} per mesh.")
        for v in mesh.vertices:
            p = o.matrix_world @ v.co
            for i in range(3):
                low[i], high[i] = min(low[i], p[i]), max(high[i], p[i])

        slots = [s.material for s in o.material_slots if s.material]
        if len(slots) != 1 or slots[0].name != "VertexPaint":
            bad.append(f"'{o.name}' harus memakai tepat satu material: VertexPaint.")
        layer = mesh.color_attributes.get("Col")
        if not layer or layer.domain != "CORNER" or layer.data_type != "BYTE_COLOR":
            bad.append(f"'{o.name}' belum punya color attribute 'Col' (Face Corner, Byte Color).")
        elif not o.get("allow_red") and any(is_red(*c.color_srgb[:3]) for c in layer.data):
            bad.append(f"'{o.name}' memakai merah. Merah hanya untuk bahaya. Kalau memang tanda bahaya, beri custom property allow_red = 1.")

        bm = bmesh.new()
        bm.from_mesh(mesh)
        if tris and bm.calc_volume(signed=True) < 0:
            bad.append(f"normal '{o.name}' terbalik, di Roblox jadi tembus pandang. Edit Mode > A > Shift+N.")
        bm.free()
        evaluated.to_mesh_clear()

    size = [h - l for h, l in zip(high, low)]
    if total > budget:
        bad.append(f"total {total} segitiga, anggaran {name if name in BUDGET_FOR else kind} {budget}.")
    if max(size) > MAX_STUDS:
        bad.append(f"sisi terpanjang {max(size):.0f} stud, batas {MAX_STUDS}. Kemungkinan satuannya salah.")
    if size[2] > max_height:
        bad.append(f"tinggi {size[2]:.1f} stud, maksimum {kind} {max_height} supaya tidak menutupi pemain.")
    if kind in ("Machine", "Patient") and abs(low[2]) > 0.02:
        bad.append(f"titik terendah ada di Z={low[2]:.2f}, harus 0 (menempel lantai).")
    if kind == "Prop" and low[2] < -0.02:
        bad.append(f"titik terendah ada di Z={low[2]:.2f}, tembus lantai. Hiasan boleh menggantung, tapi tidak di bawah 0.")
    if bad:
        fail(f"{name} punya {len(bad)} masalah:\n  - " + "\n  - ".join(bad))
    return objects, total, size


def read_back(path):
    """Ukuran mentah di dalam FBX, (x, y, z) = (lebar, tinggi, dalam). Menangkap salah skala sebelum ke Studio."""
    from io_scene_fbx import parse_fbx

    root, _version = parse_fbx.parse(str(path))
    find = lambda node, key: [e for e in node.elems if e and e.id == key]  # noqa: E731
    low, high = [1e9] * 3, [-1e9] * 3
    models = {}
    links = [e.props[1:3] for e in find(find(root, b"Connections")[0], b"C") if e.props[0] == b"OO"]
    node_objects = find(root, b"Objects")[0]
    for model in find(node_objects, b"Model"):
        props = {p.props[0]: p.props[4:] for p in find(find(model, b"Properties70")[0], b"P")}
        if any(abs(s - 1) > 1e-4 for s in props.get(b"Lcl Scaling", (1, 1, 1))) or any(
            abs(r) > 1e-3 for r in props.get(b"Lcl Rotation", (0, 0, 0))
        ):
            fail("FBX berisi rotasi atau skala di objeknya. Setelan ekspor berubah, jangan diimpor.")
        models[model.props[0]] = props.get(b"Lcl Translation", (0, 0, 0))
    for geometry in find(node_objects, b"Geometry"):
        if not find(geometry, b"LayerElementColor"):
            fail("vertex color tidak ikut ke FBX.")
        offset = next(models[b] for a, b in links if a == geometry.props[0] and b in models)
        flat = find(geometry, b"Vertices")[0].props[0]
        for i, value in enumerate(flat):
            axis = i % 3
            value += offset[axis]
            low[axis], high[axis] = min(low[axis], value), max(high[axis], value)
    return [h - l for h, l in zip(high, low)]


def assets_line(o):
    """size dan offset dalam sumbu Roblox. MeshPart berpusat di tengah kotaknya, jadi jarak dari pivot dicatat di sini."""
    box = [o.matrix_world @ Vector(c) for c in o.evaluated_get(bpy.context.evaluated_depsgraph_get()).bound_box]
    points = [(p.x, p.z, -p.y) for p in box]
    low, high = [min(a) for a in zip(*points)], [max(a) for a in zip(*points)]
    vec = lambda values: "Vector3.new(" + ", ".join(f"{v + 0.0:.3f}".rstrip("0").rstrip(".") for v in values) + ")"  # noqa: E731
    size = vec([h - l for h, l in zip(high, low)])
    offset = vec([round((h + l) / 2, 3) + 0.0 for h, l in zip(high, low)])
    return f'{o.name} = {{ id = "", size = {size}, offset = {offset} }},'


def export(name):
    objects, total, size = check(name)
    path = ROOT / "assets" / "models" / f"{name}.fbx"
    path.parent.mkdir(parents=True, exist_ok=True)
    bpy.ops.export_scene.fbx(
        filepath=str(path),
        collection="Export",
        object_types={"MESH"},
        apply_scale_options="FBX_SCALE_UNITS",
        axis_forward="-Z",
        axis_up="Y",
        bake_space_transform=True,  # rotasi masuk ke vertex, jadi MeshPart tidak miring 90 derajat
        use_mesh_modifiers=True,
        use_triangles=True,
        mesh_smooth_type="FACE",
        colors_type="SRGB",
        prioritize_active_color=True,
        add_leaf_bones=False,
        bake_anim=False,
        path_mode="COPY",
        embed_textures=True,
    )
    got = read_back(path)
    want = [size[0], size[2], size[1]]
    if any(abs(a - b) > 0.01 for a, b in zip(got, want)):
        path.unlink()
        fail(f"ukuran di FBX {got} tidak sama dengan di Blender {want}. FBX dihapus.")
    print(f"BERHASIL: {path.name}  {total} segitiga, {len(objects)} mesh, {got[0]:.2f} x {got[1]:.2f} x {got[2]:.2f} stud (lebar x tinggi x dalam)")
    print("Baris untuk src/shared/Assets.luau (isi id setelah impor):")
    for o in objects:
        print("  " + assets_line(o))
    return path


def main():
    if not bpy.data.filepath:
        fail("tidak ada .blend yang terbuka. Tulis jalur .blend sebelum --python, dan pastikan berkasnya ada.")
    name = Path(bpy.data.filepath).stem
    if "--check" in cli_args():
        _, total, size = check(name)
        print(f"LOLOS: {name}  {total} segitiga, {size[0]:.2f} x {size[2]:.2f} x {size[1]:.2f} stud (lebar x tinggi x dalam)")
    else:
        export(name)


if __name__ == "__main__":
    main()
