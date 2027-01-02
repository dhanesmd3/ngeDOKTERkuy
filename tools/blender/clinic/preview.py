"""Writes the shapes of saved models as JSON, so the clinic can be tried in Studio before anything is uploaded.

blender --background --factory-startup --python-exit-code 1 --python tools/blender/clinic/preview.py -- Bed Map_ClinicWall ...
Result: build/klinik-pratinjau/<mesh>.json (not in git), read by src/clinic/client/Models.luau. Turned half a turn,
because that is what Studio's importer does, so nothing has to change after the real import.
"""
import json
import sys
from pathlib import Path

import bpy

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from new_asset import ROOT, cli_args  # noqa: E402

OUT = ROOT / "build" / "klinik-pratinjau"


def turned(p):
    """Blender (x, y, z) is Roblox (x, z, -y); then half a turn."""
    return (-p[0], p[2], p[1])


def write(o):
    mesh = o.evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh()
    mesh.calc_loop_triangles()
    points = [turned(o.matrix_world @ v.co) for v in mesh.vertices]
    low, high = [min(a) for a in zip(*points)], [max(a) for a in zip(*points)]
    middle = [(a + b) / 2 for a, b in zip(low, high)]
    paint = mesh.color_attributes["Col"].data
    normals, colors, triangles = {}, {}, []
    for t in mesh.loop_triangles:
        triangles += t.vertices
        for loop in t.loops:
            key = tuple(round(v, 2) for v in turned(mesh.corner_normals[loop].vector))
            triangles.append(normals.setdefault(key, len(normals)))
        for loop in t.loops:
            key = tuple(round(v * 255) for v in paint[loop].color_srgb[:3])
            triangles.append(colors.setdefault(key, len(colors)))
    shape = {
        "size": [round(b - a, 3) for a, b in zip(low, high)],
        "offset": [round(v, 3) for v in middle],
        "v": [round(p[i] - middle[i], 3) for p in points for i in range(3)],
        "n": [v for key in normals for v in key],
        "c": [v for key in colors for v in key],
        "t": triangles,
    }
    (OUT / f"{o.name}.json").write_text(json.dumps(shape, separators=(",", ":")), encoding="utf8")


OUT.mkdir(parents=True, exist_ok=True)
for name in cli_args():
    bpy.ops.wm.open_mainfile(filepath=str(ROOT / f"assets/blender/{name}.blend"))
    for part in bpy.data.collections["Export"].all_objects:
        write(part)
print("BERHASIL:", len(list(OUT.glob("*.json"))), "mesh di", OUT)
