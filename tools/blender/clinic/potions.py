"""The three bottles a doctor carries and throws. Held around the belly, as tall as a practice doll, so they fly and tumble like one.

Each color has its own shape and sign (docs/01-Desain/Mesin.md).
Run:  blender --background --factory-startup --python-exit-code 1 --python tools/blender/clinic/potions.py
"""
import math
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "lobby"))
from kit import *  # noqa: E402,F403
from beds import rrect, tag  # noqa: E402

LOW = -.85


def neck(z):
    return [cyl(.52, .42, (0, 0, z + .18), "white", 10), cyl(.78, .2, (0, 0, z + .38), "white", 10, .05, 1), cyl(.56, .4, (0, 0, z + .64), "wood", 10, .08, 1)]


def sign(points, y, z=-.05, tilt=0):
    return [move(tag([(1.45 * a, 1.45 * b) for a, b in points], .05, (0, 0, 0), "white", .01, puff=.02), (0, y, z), (-tilt, 0, 0))]


def circle(r, n=12):
    return [(r * math.cos(2 * math.pi * i / n), r * math.sin(2 * math.pi * i / n)) for i in range(n)]


def star(r):
    return [(r * (1 if i % 2 == 0 else .5) * math.sin(math.pi * i / 5), r * (1 if i % 2 == 0 else .5) * math.cos(math.pi * i / 5)) for i in range(10)]


def both_sides(make, y):
    front, back = make(-y), make(-y)
    return front + [move(o, rot=(0, 0, 180)) for o in back]


def blue():
    begin("Item_PotionBlue")
    join("Item_PotionBlue", [ball((1.7, 1.7, 1.6), (0, 0, LOW + .8), "#3D6BFF", 14, 8), *neck(LOW + 1.5), *both_sides(lambda y: sign(circle(.26), y), .83)])
    finish("Item_PotionBlue")


def yellow():
    begin("Item_PotionYellow")
    body = lathe([(0, LOW), (.82, LOW), (.92, LOW + .14), (.86, LOW + .32), (.3, LOW + 1.6), (0, LOW + 1.6)], (0, 0, 0), "#FFC21A", 16)
    join("Item_PotionYellow", [body, *neck(LOW + 1.5), *both_sides(lambda y: sign(star(.3), y, -.3, 23), .73)])
    finish("Item_PotionYellow")


def pink():
    begin("Item_PotionPink")
    join("Item_PotionPink", [rbox((1.5, 1.5, 1.55), (0, 0, LOW + .78), "#FF6FB1", .2, 2), *neck(LOW + 1.5), *both_sides(lambda y: sign(rrect(.46, .46, .04, 1), y), .76)])
    finish("Item_PotionPink")


if __name__ == "__main__":
    for make in (blue, yellow, pink):
        make()
