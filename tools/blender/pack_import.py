"""Menggabungkan beberapa .blend jadi satu FBX, supaya di Studio cukup satu kali impor. Mesh tetap terpisah.

blender --background --factory-startup --python-exit-code 1 --python tools/blender/pack_import.py -- Lobby_Pack Wear_DoctorSuit Lobby_WardBed ...
Hasil: build/impor/<nama paket>.fbx dan .json (ukuran dan geseran tiap mesh, dibaca tools/read-import.mjs).
"""
import json
import sys
from pathlib import Path

import bpy
from mathutils import Vector

sys.path.insert(0, str(Path(__file__).resolve().parent))
from export_asset import ROOT, check, read_back  # noqa: E402
from new_asset import cli_args, fail  # noqa: E402


def roblox_box(objects):
    points = [o.matrix_world @ Vector(c) for o in objects for c in o.bound_box]
    points = [(p.x, p.z, -p.y) for p in points]
    return [min(a) for a in zip(*points)], [max(a) for a in zip(*points)]


def main():
    pack, *names = cli_args()
    if not names:
        fail("tulis nama paket lalu nama asetnya.")
    everything, sizes = [], {}
    for name in names:
        bpy.ops.wm.open_mainfile(filepath=str(ROOT / f"assets/blender/{name}.blend"))
        check(name)
        everything.append((name, [o.name for o in bpy.data.collections["Export"].all_objects]))

    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    scene.unit_settings.system, scene.unit_settings.scale_length = "NONE", 1
    export = bpy.data.collections.new("Export")
    scene.collection.children.link(export)
    paint = None
    for name, parts in everything:
        with bpy.data.libraries.load(str(ROOT / f"assets/blender/{name}.blend")) as (_, target):
            target.objects = list(parts)
        for o in target.objects:
            export.objects.link(o)
            paint = paint or o.data.materials[0]
            o.data.materials[0] = paint
    bpy.context.view_layer.update()
    for o in export.objects:
        low, high = roblox_box([o])
        sizes[o.name] = {
            "size": [round(h - l, 3) for h, l in zip(high, low)],
            "offset": [round((h + l) / 2, 3) for h, l in zip(high, low)],
            "pivot": [round(v, 3) for v in (o.location.x, o.location.z, -o.location.y)],
            "triangles": sum(len(p.vertices) - 2 for p in o.data.polygons),
        }
    if len(sizes) != sum(len(parts) for _, parts in everything):
        fail("ada nama mesh yang sama di dua aset.")

    # Side by side in rows, so everything can be seen in Studio. The sizes above are from before the move.
    x = y = depth = 0.0
    for _, parts in sorted(everything, key=lambda e: -max(sizes[n]["size"][0] for n in e[1])):
        group = [bpy.data.objects[n] for n in parts]
        low, high = roblox_box(group)
        width, deep = high[0] - low[0], high[2] - low[2]
        if x and x + width > 60:
            x, y, depth = 0.0, y + depth + 4, 0.0
        for o in group:
            o.location.x += x - low[0]
            o.location.y += y + high[2]
        x, depth = x + width + 3, max(depth, deep)
    bpy.context.view_layer.update()

    folder = ROOT / "build/impor"
    folder.mkdir(parents=True, exist_ok=True)
    path = folder / f"{pack}.fbx"
    # Same settings as export_asset.export
    bpy.ops.export_scene.fbx(
        filepath=str(path), collection="Export", object_types={"MESH"}, apply_scale_options="FBX_SCALE_UNITS",
        axis_forward="-Z", axis_up="Y", bake_space_transform=True, use_mesh_modifiers=True, use_triangles=True,
        mesh_smooth_type="FACE", colors_type="SRGB", prioritize_active_color=True, add_leaf_bones=False,
        bake_anim=False, path_mode="COPY", embed_textures=True,
    )
    low, high = roblox_box(export.objects)
    want = [h - l for h, l in zip(high, low)]
    got = read_back(path)
    if any(abs(a - b) > 0.02 for a, b in zip(got, want)):
        fail(f"ukuran di FBX {got} tidak sama dengan di Blender {want}.")
    (folder / f"{pack}.json").write_text(json.dumps(sizes, indent=1), encoding="utf8")
    total = sum(s["triangles"] for s in sizes.values())
    print(f"BERHASIL: {path.name}  {len(names)} aset, {len(sizes)} mesh, {total} segitiga, {path.stat().st_size // 1024} KB")


if __name__ == "__main__":
    main()
