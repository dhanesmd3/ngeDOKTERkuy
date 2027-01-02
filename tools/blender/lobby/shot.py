"""Pictures of saved models with the same light every time.

blender --background --factory-startup --python-exit-code 1 --python tools/blender/lobby/shot.py -- Lobby_Bed [More ...]
  --out FOLDER     default build/blender/shots
  --view NAME      hero (default), front, back, side, top, or yaw,pitch in degrees; repeat for more pictures
  --size WxH       default 1000x800     --zoom 1.3     --look x,y,z     --samples 24
  --row GAP        all assets side by side in one picture, GAP studs apart     --name FILE
  --person         a 5 stud tall mannequin next to the model
  --tint A=#hex    color for a white mesh whose name contains A; repeat
"""
import math
import sys
from pathlib import Path

import bpy
from mathutils import Vector

sys.path.insert(0, str(Path(__file__).resolve().parent))
import kit  # noqa: E402

VIEWS = {"hero": (32, 20), "front": (0, 8), "back": (180, 12), "side": (90, 8), "top": (0, 88), "left": (-32, 20)}


def options(args):
    o = dict(names=[], out=None, view=[], size="1000x800", zoom=1.0, look=None, samples=24, row=None, name=None, person=False, tint=[])
    i = 0
    while i < len(args):
        a = args[i]
        if a == "--person":
            o["person"] = True
        elif a.startswith("--"):
            i += 1
            key = a[2:]
            if isinstance(o[key], list):
                o[key].append(args[i])
            else:
                o[key] = args[i]
        else:
            o["names"].append(a)
        i += 1
    return o


def material():
    """Vertex color times object color, like MeshPart.Color in Roblox."""
    m = bpy.data.materials.new("Shot")
    m.use_nodes = True
    t = m.node_tree
    b = next(n for n in t.nodes if n.type == "BSDF_PRINCIPLED")
    b.inputs["Roughness"].default_value = .55
    b.inputs["Specular IOR Level"].default_value = .3
    c = t.nodes.new("ShaderNodeVertexColor")
    c.layer_name = "Col"
    i = t.nodes.new("ShaderNodeObjectInfo")
    x = t.nodes.new("ShaderNodeMix")
    x.data_type, x.blend_type = "RGBA", "MULTIPLY"
    x.inputs["Factor"].default_value = 1
    rgba = [s for s in x.inputs if s.type == "RGBA"]
    t.links.new(c.outputs["Color"], rgba[0])
    t.links.new(i.outputs["Color"], rgba[1])
    t.links.new(next(s for s in x.outputs if s.type == "RGBA"), b.inputs["Base Color"])
    return m


def load(name):
    path = kit.blend_path(name)
    if not path.exists():
        kit.fail(f"{path} does not exist")
    with bpy.data.libraries.load(str(path)) as (src, dst):
        dst.collections = ["Export"]
    objects = list(dst.collections[0].all_objects)
    for o in objects:
        bpy.context.scene.collection.objects.link(o)
    bpy.data.collections.remove(dst.collections[0])
    return objects


def main():
    opt = options(kit.export_asset.cli_args())
    out = Path(opt["out"]) if opt["out"] else kit.ROOT / "build" / "blender" / "shots"
    out.mkdir(parents=True, exist_ok=True)
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    scene.render.engine = "CYCLES"
    scene.cycles.samples = int(opt["samples"])
    scene.cycles.use_denoising = True
    scene.cycles.max_bounces = 4
    scene.render.threads_mode, scene.render.threads = "FIXED", 5  # several people render at the same time
    w, h = map(int, opt["size"].split("x"))
    scene.render.resolution_x, scene.render.resolution_y = w, h
    scene.view_settings.view_transform = "Standard"
    world = bpy.data.worlds.new("Sky")
    world.use_nodes = True
    world.node_tree.nodes["Background"].inputs[0].default_value = (.72, .86, 1, 1)
    world.node_tree.nodes["Background"].inputs[1].default_value = .5
    scene.world = world
    shot = material()
    groups = [load(n) for n in opt["names"]] if opt["row"] else None
    jobs = [("_".join(opt["names"][:1]) if not opt["name"] else opt["name"], groups)] if groups else [(n, None) for n in opt["names"]]
    for sun_rot, power, color in (((48, 0, -38), 2.3, (1, .95, .87)), ((60, 0, 130), .45, (.8, .9, 1))):
        data = bpy.data.lights.new("Sun", "SUN")
        data.energy, data.color, data.angle = power, color, .12
        sun = bpy.data.objects.new("Sun", data)
        sun.rotation_euler = [math.radians(a) for a in sun_rot]
        scene.collection.objects.link(sun)
    floor = kit.cyl(400, .02, (0, 0, -.011), "#B7D3CF", 48)
    floor.data.materials.append(shot)
    camera = bpy.data.objects.new("Camera", bpy.data.cameras.new("Camera"))
    camera.data.angle = math.radians(26)
    scene.collection.objects.link(camera)
    scene.camera = camera
    for file, sets in jobs:
        made = []
        if sets is None:
            sets = [load(file)]
        gap, x = float(opt["row"] or 0), 0
        for objects in sets:
            bpy.context.view_layer.update()
            pts = [o.matrix_world @ Vector(c) for o in objects for c in o.bound_box]
            lo, hi = min(p.x for p in pts), max(p.x for p in pts)
            for o in objects:
                if opt["row"]:
                    o.location.x += x - lo
                o.data.materials.clear()
                o.data.materials.append(shot)
                for t in opt["tint"]:
                    part, color = t.split("=")
                    if part in o.name:
                        o.color = (*[c ** 2.2 for c in kit.rgb(color)], 1)
                made.append(o)
            x += hi - lo + gap
        if opt["person"]:
            bpy.context.view_layer.update()
            right = max((o.matrix_world @ Vector(c)).x for o in made for c in o.bound_box) + 1.6
            body = [kit.rbox((2, 1, 2), (right, 0, 3), "steel", .2), kit.ball(1.25, (right, 0, 4.6), "steel"),
                    *[kit.rbox((.92, .95, 2), (right + s * .5, 0, 1), "steeldark", .2) for s in (-1, 1)],
                    *[kit.rbox((.8, .8, 2), (right + s * 1.45, 0, 3), "steeldark", .2) for s in (-1, 1)]]
            for o in body:
                o.data.materials.append(shot)
            made += body
        bpy.context.view_layer.update()
        pts = [o.matrix_world @ Vector(c) for o in made for c in o.bound_box]
        low = Vector([min(p[i] for p in pts) for i in range(3)])
        high = Vector([max(p[i] for p in pts) for i in range(3)])
        floor.location.z = min(0, low.z)
        center = Vector(map(float, opt["look"].split(","))) if opt["look"] else (low + high) / 2
        for view in opt["view"] or ["hero"]:
            yaw, pitch = VIEWS[view] if view in VIEWS else map(float, view.split(","))
            a, b = math.radians(yaw), math.radians(pitch)
            back = Vector((math.sin(a) * math.cos(b), -math.cos(a) * math.cos(b), math.sin(b)))
            q = back.to_track_quat("Z", "Y")
            right, up = q @ Vector((1, 0, 0)), q @ Vector((0, 1, 0))
            tan = math.tan(camera.data.angle / 2)
            tx, ty = (tan, tan * h / w) if w >= h else (tan * w / h, tan)
            middle = (low + high) / 2
            corners = [Vector((x_, y_, z_)) for x_ in (low.x, high.x) for y_ in (low.y, high.y) for z_ in (low.z, high.z)]
            distance = max(max(abs((c - middle).dot(right)) / tx, abs((c - middle).dot(up)) / ty) + (c - middle).dot(back) for c in corners)
            camera.location = center + back * distance * 1.1 / float(opt["zoom"])
            camera.rotation_euler = q.to_euler()
            camera.data.clip_end = 2000
            scene.render.filepath = str(out / f"{file}_{view.replace(',', '_')}.png")
            bpy.ops.render.render(write_still=True)
            print("PICTURE", scene.render.filepath)
        for o in made:
            bpy.data.objects.remove(o)


if __name__ == "__main__":
    main()
