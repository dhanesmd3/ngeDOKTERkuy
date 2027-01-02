"""Pictures of whole clinic rooms, put together from the saved pieces and the floor plans of L01 and L02.

blender --background --factory-startup --python-exit-code 1 --python tools/blender/clinic/room_shot.py -- L01 game [L02 game ...]
  game = the game's camera on a PC (58 degrees down, FOV 35), phone = 42 studs wide, near = lower and closer, for looking at details
"""
import math
import sys
from pathlib import Path

import bpy
from mathutils import Matrix, Vector

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "lobby"))
import kit  # noqa: E402
import shot  # noqa: E402

OUT = kit.ROOT / "build" / "blender" / "klinik"
library = {}


def put(name, x, z, yaw=0, stretch=1, up=0):
    """x and z like the tables in docs/02-Level (Roblox studs); yaw 0 = front towards the camera. Stretch along X."""
    if name not in library:
        library[name] = shot.load(name)
        for o in library[name]:
            bpy.context.scene.collection.objects.unlink(o)
            o.data.materials.clear()
            o.data.materials.append(bpy.data.materials["Shot"])
    place = Matrix.Translation((x, -z, up)) @ Matrix.Rotation(math.radians(yaw), 4, "Z") @ Matrix.Diagonal((stretch, 1, 1, 1))
    for o in library[name]:
        n = o.copy()
        n.matrix_world = place @ o.matrix_basis
        bpy.context.scene.collection.objects.link(n)


def shell(back, left, right):
    """Pieces from left to right (back wall) and from back to front (side walls)."""
    put("Map_ClinicFloor", 0, 0)
    width = lambda n: 4 if n.endswith(("Half", "Door")) else 8  # noqa: E731
    x = -32
    for n in back:
        put("Map_Clinic" + n, x + width(n) / 2, -20)
        x += width(n)
    for side, yaw, names in ((-32, 90, left), (32, -90, right)):
        z = -20
        for n in names:
            put("Map_Clinic" + n, side, z + width(n) / 2, yaw)
            z += width(n)
    for i in range(8):
        put("Map_ClinicCurb", -28 + 8 * i, 20, 180)
    for s in (-1, 1):
        put("Map_ClinicPost", s * 32.5, -20.5)
        put("Map_ClinicPostLow", s * 32.5, 20.5)


def counter(x0, z0, x1, z1, ends=(True, True)):
    """Counter along X or Z between two points on its middle line, with a closed end where `ends` says so."""
    length = abs(x1 - x0) + abs(z1 - z0)
    dx, dz = (x1 - x0) / length, (z1 - z0) / length
    yaw = math.degrees(math.atan2(-dz, dx))
    a, b = (1 if ends[0] else 0), length - (1 if ends[1] else 0)
    n = max(1, round((b - a) / 4))
    step = (b - a) / n
    for i in range(n):
        m = a + step * (i + .5)
        put("Map_ClinicCounter", x0 + dx * m, z0 + dz * m, yaw, step / 4)
    if ends[0]:
        put("Map_ClinicCounterEnd", x0 + dx, z0 + dz, yaw + 180)
    if ends[1]:
        put("Map_ClinicCounterEnd", x1 - dx, z1 - dz, yaw)


def decor(*things):
    for name, x, z, yaw in things:
        put("Prop_Clinic" + name, x, z, yaw)


def l01():
    shell(("Wall", "WallWindow", "Wall", "Wall", "WallWindow", "Wall", "Wall", "WallWindow"),
          ("SideWindow", "Side", "Side", "Side", "Door", "SideHalf"), ("Side", "SideWindow", "Side", "Side", "Side"))
    counter(-4, -20, -4, -4, (False, True))
    counter(-4, 4, -4, 16)
    decor(("Clock", -4, -20, 0), ("Posters", -28, -20, 0), ("Board", -12, -20, 0), ("Giraffe", 10, -20, 0), ("Plant", 29.4, 17.4, 0), ("Plant", 29.2, -17.4, 0),
          ("Flowers", 30.9, -8, -90), ("Fan", 22.9, -20, 0))
    for z in (-18, -10, -2, 6):
        put("Bed", -28, z)
    put("PotionCabinet", 17, -18)
    put("ExitDoor", 30, 2, -90)


def l02():
    shell(("Wall", "WallWindow", "Wall", "Wall", "WallWindow", "Wall", "Wall", "Wall"),
          ("Side", "SideWindow", "Side", "Side", "Door", "SideHalf"), ("SideWindow", "Side", "Side", "Side", "Side"))
    counter(-16, -20, -16, -12, (False, False))
    put("Map_ClinicCounterCorner", -16, -10)
    counter(-14, -10, 2, -10, (False, True))
    decor(("Bench", -7, 6, 0), ("Bench", -1, 6, 0), ("Posters", -28, -20, 0), ("Clock", -12, -20, 0), ("Board", 13, -20, 0), ("Shelf", 28.8, -20, 0),
          ("Flowers", 30.9, 0, -90), ("Flowers", 14, 18.9, 0), ("Plant", 29.4, 17.4, 0))
    for z in (-18, -10, -2, 6):
        put("Bed", -28, z)
    put("PotionMachine", -3, -18)
    put("PotionCabinet", 21, -18)
    put("ExitDoor", 30, 8, -90)


def people():
    """Doctors and patients as simple figures, for the size."""
    for x, z, color in ((-20, -3, "blue"), (4, 2, "orange"), (11, -12, "pink"), (20, 6, "purple")):
        for piece in (kit.rbox((2, 1, 2), (x, -z, 3), color, .25), kit.ball(1.3, (x, -z, 4.6), "skin2"), kit.rbox((2, .95, 2), (x, -z, 1), color, .2),
                      *[kit.rbox((.8, .8, 2), (x + s * 1.45, -z, 3), color, .25) for s in (-1, 1)]):
            piece.data.materials.append(bpy.data.materials["Shot"])


def light():
    scene = bpy.context.scene
    world = bpy.data.worlds.new("Sky")
    world.use_nodes = True
    world.node_tree.nodes["Background"].inputs[0].default_value = (.8, .9, 1, 1)
    world.node_tree.nodes["Background"].inputs[1].default_value = .55
    scene.world = world
    for rot, power, color in (((38, 0, -32), 2.1, (1, .96, .9)), ((55, 0, 130), .35, (.8, .9, 1))):
        data = bpy.data.lights.new("Sun", "SUN")
        data.energy, data.color, data.angle = power, color, .1
        sun = bpy.data.objects.new("Sun", data)
        sun.rotation_euler = [math.radians(a) for a in rot]
        scene.collection.objects.link(sun)


def camera(view):
    w, h = {"game": (1600, 900), "phone": (1266, 585), "near": (1280, 720), "left": (1280, 720), "right": (1280, 720)}[view]
    scene = bpy.context.scene
    scene.render.resolution_x, scene.render.resolution_y = w, h
    cam = bpy.data.objects.new("Camera", bpy.data.cameras.new("Camera"))
    cam.data.sensor_fit, cam.data.angle_y = "VERTICAL", math.radians(35)
    cam.data.clip_end = 1000
    half = math.tan(math.radians(17.5))
    down = math.radians(58)
    if view == "phone":
        target, distance = Vector((-9, 7, 0)), 42 / (2 * half * w / h)
    elif view == "game":
        target = Vector((0, .6, 0))
        distance = max(70 / (2 * half * w / h), (46 * math.sin(down) + 4) / (2 * half)) + 10
    else:
        target, distance, down = {"near": (Vector((-2, 12, 2)), 46, math.radians(30)), "left": (Vector((-22, 4, 1)), 40, math.radians(38)),
                                  "right": (Vector((20, 8, 1.5)), 40, math.radians(34))}[view]
    back = Vector((0, -math.cos(down), math.sin(down)))
    cam.location = target + back * distance
    cam.rotation_euler = back.to_track_quat("Z", "Y").to_euler()
    scene.collection.objects.link(cam)
    scene.camera = cam


def main():
    args = kit.export_asset.cli_args()
    OUT.mkdir(parents=True, exist_ok=True)
    for level, view in zip(args[::2], args[1::2]):
        library.clear()
        bpy.ops.wm.read_factory_settings(use_empty=True)
        scene = bpy.context.scene
        scene.render.engine = "CYCLES"
        scene.cycles.samples, scene.cycles.use_denoising, scene.cycles.max_bounces = 14, True, 3
        scene.render.threads_mode, scene.render.threads = "FIXED", 5
        scene.view_settings.view_transform = "Standard"
        shot.material()
        light()
        {"L01": l01, "L02": l02}[level]()
        people()
        camera(view)
        ground = kit.rbox((400, 400, .1), (0, 0, -.56), "#A8D5A2", 0)
        ground.data.materials.append(bpy.data.materials["Shot"])
        pieces = [o for o in scene.objects if o.type == "MESH"]
        scene.render.filepath = str(OUT / f"{level}_{view}.png")
        bpy.ops.render.render(write_still=True)
        room = [o for o in pieces if o.name.startswith(("Map_", "Prop_"))]
        print("PICTURE", scene.render.filepath, "| room triangles", kit.tris(room), "| room meshes", len(room))


main()
