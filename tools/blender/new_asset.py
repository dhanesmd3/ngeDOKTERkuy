"""Membuat berkas .blend awal untuk satu aset.

blender --background --factory-startup --python-exit-code 1 --python tools/blender/new_asset.py -- XRay
Tambahkan --force untuk menimpa berkas yang sudah ada.
Satuan: 1 unit Blender = 1 stud. Depan aset = -Y (numpad 1). Atas = +Z.
"""
import sys
from pathlib import Path

import bpy

ROOT = Path(__file__).resolve().parents[2]
CHARACTER = (4, 1, 5)  # lebar, tebal, tinggi avatar R6 dalam stud


def fail(message):
    print(f"\nGAGAL: {message}\n")
    sys.stdout.flush()
    sys.exit(1)


def cli_args():
    return sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []


def paint_material():
    """Satu-satunya material. Warnanya putih karena warna asli ada di vertex color."""
    m = bpy.data.materials.get("VertexPaint")
    if m:
        return m
    m = bpy.data.materials.new("VertexPaint")
    if not m.node_tree:
        m.use_nodes = True
    m.diffuse_color = (1, 1, 1, 1)
    tree = m.node_tree
    bsdf = next(n for n in tree.nodes if n.type == "BSDF_PRINCIPLED")
    bsdf.inputs["Base Color"].default_value = (1, 1, 1, 1)
    bsdf.inputs["Roughness"].default_value = 0.6
    color = tree.nodes.new("ShaderNodeVertexColor")
    color.layer_name = "Col"
    tree.links.new(color.outputs["Color"], bsdf.inputs["Base Color"])
    return m


def setup_scene(name):
    """Scene kosong berisi koleksi Export dan Guide."""
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.context.preferences.filepaths.save_version = 0  # tanpa .blend1, hanya untuk sesi ini
    scene = bpy.context.scene
    scene.name = name
    scene.unit_settings.system = "NONE"
    scene.unit_settings.scale_length = 1.0

    export = bpy.data.collections.new("Export")
    guide = bpy.data.collections.new("Guide")
    guide.hide_render = True
    scene.collection.children.link(export)
    scene.collection.children.link(guide)

    pivot = bpy.data.objects.new("Guide_Pivot", None)
    pivot.empty_display_type = "ARROWS"
    pivot.empty_display_size = 2
    front = bpy.data.objects.new("Guide_Front", None)
    front.empty_display_type = "SINGLE_ARROW"
    front.empty_display_size = 3
    front.rotation_euler = (1.5707963, 0, 0)  # panah menunjuk -Y

    w, d, h = CHARACTER
    x = 8
    verts = [(x + sx * w / 2, sy * d / 2, z) for z in (0, h) for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
    faces = [(3, 2, 1, 0), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)]
    mesh = bpy.data.meshes.new("Guide_Character")
    mesh.from_pydata(verts, [], faces)
    character = bpy.data.objects.new("Guide_Character", mesh)
    character.display_type = "WIRE"
    for obj in (pivot, front, character):
        obj.hide_select = True
        guide.objects.link(obj)

    paint_material().use_fake_user = True
    return export


def blend_path(name):
    return ROOT / "assets" / "blender" / f"{name}.blend"


def save(name):
    path = blend_path(name)
    path.parent.mkdir(parents=True, exist_ok=True)
    bpy.ops.wm.save_as_mainfile(filepath=str(path), compress=True)
    return path


def main():
    import export_asset  # aturan nama ada di satu tempat

    args = cli_args()
    names = [a for a in args if not a.startswith("--")]
    if len(names) != 1:
        fail("sebutkan tepat satu nama aset, contoh: ... --python tools/blender/new_asset.py -- XRay")
    name = names[0]
    export_asset.asset_type(name)
    if blend_path(name).exists() and "--force" not in args:
        fail(f"{blend_path(name)} sudah ada. Pakai --force kalau memang mau menimpanya.")
    export = setup_scene(name)

    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata(
        [(sx, sy, z) for z in (0, 2) for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))],
        [],
        [(3, 2, 1, 0), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)],
    )
    layer = mesh.color_attributes.new("Col", "BYTE_COLOR", "CORNER")
    for c in layer.data:
        c.color_srgb = (1, 1, 1, 1)
    mesh.materials.append(paint_material())
    export.objects.link(bpy.data.objects.new(name, mesh))
    print(f"\nBERHASIL: {save(name)}\nGanti kubus '{name}' di koleksi Export dengan bentuk aslinya.\n")


if __name__ == "__main__":
    sys.path.insert(0, str(Path(__file__).resolve().parent))
    main()
