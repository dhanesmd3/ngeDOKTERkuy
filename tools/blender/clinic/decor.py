"""Clinic decorations for L01 to L05. Things on a wall have their zero point on the floor line of that wall (y = 0).

Nothing here looks like something a player can pick up: no bottles, no carts, no beds.
Run:  blender --background --factory-startup --python-exit-code 1 --python tools/blender/clinic/decor.py -- [plant clock ...]
"""
import math
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "lobby"))
from kit import *  # noqa: E402,F403
from beds import arc, badge, rrect, tag  # noqa: E402

GOLD = math.pi * (3 - math.sqrt(5))


def disc(d, n=16):
    return [(d / 2 * math.cos(t), d / 2 * math.sin(t)) for t in (2 * math.pi * i / n for i in range(n))]


def star(d, n=5, k=.5):
    return [(d / 2 * (1 if i % 2 == 0 else k) * math.sin(math.pi * i / n), d / 2 * (1 if i % 2 == 0 else k) * math.cos(math.pi * i / n)) for i in range(2 * n)]


def leaf(length, width, color, yaw, lean, at):
    """Fat paddle leaf that starts at `at` and bows outwards."""
    def fn(u, v):
        w = math.sin(math.pi * min(.97, u * .88 + .1)) ** .7 * width / 2
        s = (v - .5) * 2
        bow = math.radians(lean) * (.45 + .9 * u)
        return (length * u * math.sin(bow), s * w, length * u * math.cos(bow) + .12 * abs(s) * w)
    return move(sheet(fn, 5, 2, .1, color, angle=80), at, (0, 0, yaw))


def pot(d, h, color, sides=14):
    return [lathe([(0, 0), (d * .36, 0), (d * .46, h * .7), (d * .52, h * .72), (d * .52, h), (d * .43, h), (d * .41, h * .86), (0, h * .86)], (0, 0, 0),
                  lambda c, n: mix("wood", "line", .55) if n.z > .9 and c.z < h * .9 else "white" if c.z > h * .71 else color, sides)]


def plant():
    name = "Prop_ClinicPlant"  # for a corner of the room
    begin(name)
    parts = pot(2.3, 1.5, "yellow")
    for i in range(9):
        k = i / 8
        parts.append(leaf(3.0 - 1.0 * k, 1.25 - .2 * k, mix("green", "greenlight", .15 + .5 * (i % 3) / 2), math.degrees(i * GOLD), 24 + 42 * k, (0, 0, 1.25)))
    join(name, parts)
    finish(name)


def flowers():
    name = "Prop_ClinicFlowers"  # planter box, 3 wide, fits in front of a side wall or at a counter's end
    begin(name)
    parts = [rbox((3, 1.1, .95), (0, 0, .48), "white", .16, 2, top=(1.04, 1.08)), rbox((2.7, .8, .1), (0, 0, .95), mix("wood", "line", .5), 0)]
    parts.append(badge(.5, .08, (0, -.57, .5), "heart", n=14))
    for i, color in enumerate(("lilac", "yellow", "rose", "sky", "yellow")):
        x, y, z = -1.12 + i * .56, .16 * (-1) ** i, 1.62 + .2 * (i % 2)
        parts.append(ball((.8, .7, .5), (x, y * .6, 1.1), mix("green", "greenlight", .3 * (i % 2)), 7, 5))
        parts.append(cyl(.1, z - 1, (x, y, (z + 1) / 2), "green", 5))
        petals = [((.31 + .1 * math.cos(5 * t)) * math.cos(t), (.31 + .1 * math.cos(5 * t)) * math.sin(t)) for t in (2 * math.pi * k / 15 for k in range(15))]
        parts.append(tag(petals, .1, (x, y, z), color, .05, (-90, 0, 0), .05))
        parts.append(ball((.28, .28, .22), (x, y, z + .14), "amber" if color == "yellow" else "cream", 6, 4))
    join(name, parts)
    finish(name)


def clock():
    name = "Prop_ClinicClock"  # smiling clock, for show only: the round timer is in the HUD
    begin(name)
    z = 4.95
    parts = [cyl(2.3, .36, (0, -.18, z), "amber", 24, .12, 2, (90, 0, 0)), cyl(1.86, .06, (0, -.37, z), "white", 24, 0, 1, (90, 0, 0))]
    for s in (-1, 1):
        parts.append(ball((.74, .5, .62), (s * .8, -.16, z + 1.02), "amber", 10, 6, (0, s * 38, 0)))
    for i in range(12):
        a = math.pi / 6 * i
        parts.append(tag(disc(.2 if i % 3 == 0 else .12, 6), .03, (.74 * math.sin(a), -.4, z + .74 * math.cos(a)), "teal", .005))
    for a, length, w in ((-52, .42, .15), (48, .6, .12)):
        t = math.radians(a)
        parts.append(rbox((w, .06, length), (math.sin(t) * length / 2, -.44, z + math.cos(t) * length / 2), "ink", .03, 1, (0, a, 0)))
    parts.append(cyl(.2, .1, (0, -.46, z), "amber", 10, 0, 1, (90, 0, 0)))
    parts.append(tube([(-.26, -.41, z - .28), (0, -.41, z - .43), (.26, -.41, z - .28)], .08, "ink", 5, 3))
    join(name, parts)
    finish(name)


def board():
    name = "Prop_ClinicBoard"  # whiteboard with drawings, never words
    begin(name)
    z, w, h = 4.65, 5, 2.5
    parts = [tag(rrect(w, h, .3, 3), .22, (0, 0, z), "tealmid", .06), tag(rrect(w - .4, h - .4, .16, 3), .04, (0, -.2, z), "white", .01)]
    parts.append(rbox((w - .9, .34, .16), (0, -.3, z - h / 2 + .02), "steel", .06, 1))
    for x, color in ((-1.4, "blue"), (-.95, "green"), (-.5, "amber")):
        parts.append(rbox((.36, .15, .15), (x, -.36, z - h / 2 + .16), color, .05, 1))
    parts.append(heart(1.15, .05, (-1.35, -.27, z + .22), "heart", n=16, r=.01))
    parts.append(pulse(2.1, .12, (.75, -.27, z + .38), "tealmid"))
    # stick patient, arrow, smile: what a clinic does
    parts.append(tag(disc(.46, 10), .03, (.0, -.24, z - .42), "skin1", .005))
    parts.append(tube([(.5, -.27, z - .42), (1.05, -.27, z - .42)], .1, "amber", 5, 1))
    parts.append(tag([(0, .2), (-.0, -.2), (.3, 0)], .04, (1.05, -.25, z - .42), "amber", .005))
    parts.append(tag(star(.66), .03, (1.72, -.24, z - .42), "yellow", .005, puff=.03))
    join(name, parts)
    finish(name)


def posters():
    name = "Prop_ClinicPosters"  # three framed pictures in a row
    begin(name)
    z = 4.7
    parts = []
    for x, frame, back in ((-1.95, "lilac", "cream"), (0, "yellow", "glass"), (1.95, "sky", "cream")):
        dz = .14 if x == 0 else -.06
        parts += [tag(rrect(1.7, 2.1, .22, 2), .2, (x, 0, z + dz), frame, .06), tag(rrect(1.3, 1.7, .1, 2), .03, (x, -.19, z + dz), back, .005)]
    parts.append(badge(.92, .1, (-1.95, -.21, z), "heart", n=14))
    for r, color in ((.56, "amber"), (.42, "yellow"), (.28, "greenlight")):
        pts = [(r * math.cos(t), r * math.sin(t)) for t in (math.pi * i / 10 for i in range(11))]
        parts.append(tag(pts, .03 + (.56 - r) * .2, (0, -.21, z - .12), color, .005))
    parts.append(tag([(.15 * math.cos(t), .15 * math.sin(t)) for t in (math.pi * i / 6 for i in range(7))], .1, (0, -.21, z - .12), "glass", .005))
    for s in (-1, 1):
        parts.append(ball((.42, .14, .26), (s * .4, -.26, z - .14), "white", 8, 5))
    x = 1.95  # a smiling bear
    parts += [ball((.9, .16, .82), (x, -.22, z - .1), "bear", 12, 6), ball((.42, .12, .3), (x, -.31, z - .24), "bearlight", 8, 5), ball((.13, .08, .1), (x, -.38, z - .17), "line", 6, 4)]
    for s in (-1, 1):
        parts += [ball((.32, .14, .32), (x + s * .36, -.2, z + .28), "bear", 8, 5), ball((.1, .08, .13), (x + s * .2, -.31, z + .03), "line", 6, 4)]
    join(name, parts)
    finish(name)


def giraffe():
    name = "Prop_ClinicGiraffe"  # height chart on the wall
    begin(name)
    fur, spot = mix("yellow", "cream", .25), mix("wood", "amber", .35)
    parts = [tag(rrect(1.15, 4.3, .35, 2), .24, (0, 0, 2.75), fur, .08)]
    parts += [tag(rrect(2.1, 1.5, .5, 3), .3, (.35, 0, .98), fur, .1)]
    for x in (-.35, 1.05):
        parts.append(rbox((.42, .3, .5), (x, -.14, .25), spot, .08, 1))
    for i in range(7):
        z = 1.9 + i * .48
        parts.append(rbox((.62 if i % 2 == 0 else .36, .08, .11), (-.27 if i % 2 == 0 else -.4, -.26, z), "teal", 0))
    for x, z, d in ((.28, 2.2, .46), (.26, 3.1, .4), (.3, 3.95, .36), (.55, 1.1, .5), (1.05, 1.25, .36)):
        parts.append(tag(disc(d, 8), .05, (x, -.23 if z > 1.6 else -.29, z), spot, .01))
    head = 5.35
    parts += [ball((1.5, .7, 1.15), (0, -.3, head), fur, 12, 6), ball((1.05, .5, .6), (0, -.55, head - .28), "cream", 10, 5)]
    for s in (-1, 1):
        parts += [cyl(.14, .5, (s * .32, -.25, head + .72), spot, 5), ball(.3, (s * .32, -.25, head + 1.0), spot, 6, 4),
                  ball((.56, .2, .3), (s * .9, -.22, head + .28), fur, 6, 4, (0, -s * 24, 0)),
                  ball((.17, .12, .26), (s * .34, -.64, head + .12), "line", 6, 4)]
    parts.append(tube([(-.24, -.8, head - .36), (0, -.84, head - .47), (.24, -.8, head - .36)], .07, "line", 5, 3))
    join(name, parts)
    finish(name)


def shelf():
    name = "Prop_ClinicShelf"  # books and toys
    begin(name)
    parts = [rbox((4.2, .95, .22), (0, -.45, 3.55), mix("wood", "cream", .25), .08, 2)]
    for x in (-1.5, 1.5):
        parts.append(rbox((.24, .6, .5), (x, -.3, 3.24), "white", .08, 1))
    x = -1.85
    for w, h, color in ((.34, 1.15, "sky"), (.28, 1.35, "lilac"), (.4, 1.05, "yellow"), (.3, 1.25, "greenlight")):
        parts += [rbox((w, .7, h), (x + w / 2, -.45, 3.66 + h / 2), color, 0), rbox((w + .01, .72, .1), (x + w / 2, -.45, 3.66 + h * .75), "white", 0)]
        x += w + .03
    parts += [ball((.95, .8, .85), (.35, -.45, 4.05), "bear", 8, 5), ball((.84, .74, .76), (.35, -.47, 4.72), "bear", 8, 5), ball((.4, .3, .28), (.35, -.82, 4.62), "bearlight", 6, 4),
              ball((.12, .08, .1), (.35, -.97, 4.68), "line", 6, 4)]
    for s in (-1, 1):
        parts += [ball(.3, (.35 + s * .33, -.45, 5.05), "bear", 6, 4), ball((.1, .08, .13), (.35 + s * .17, -.82, 4.84), "line", 4, 3), ball((.34, .3, .5), (.35 + s * .45, -.62, 4.05), "bear", 6, 4, (0, s * 25, 0))]
    for i, (w, color) in enumerate(((.95, "amber"), (.75, "yellow"), (.55, "green"), (.36, "sky"))):
        parts.append(cyl(w, .27, (1.45, -.45, 3.8 + i * .27), color, 9, .08, 1))
    parts.append(ball(.32, (1.45, -.45, 4.92), "lilac", 6, 4))
    join(name, parts)
    finish(name)


def fan():
    name = "Prop_ClinicFan"  # wall fan; the blades turn around their own Y axis
    begin(name)
    z, y = 5.1, -.95
    parts = [cyl(.9, .2, (0, -.1, z - .55), "white", 12, .06, 1, (90, 0, 0)), tube([(0, -.15, z - .55), (0, -.5, z - .5), (0, -.6, z)], .24, "steel", 8, 3),
             cyl(.8, .55, (0, -.55, z), "tealmid", 12, .1, 1, (90, 0, 0))]
    for yy, d in ((y - .2, 2.3), (y + .2, 2.3)):
        parts.append(tube([(d / 2 * math.cos(t), yy, z + d / 2 * math.sin(t)) for t in (2 * math.pi * i / 16 for i in range(16))], .12, "white", 4, 1, True))
    for i in range(6):
        a = math.pi / 3 * i
        c, s = math.cos(a), math.sin(a)
        parts.append(tube([(.2 * c, y - .3, z + .2 * s), (1.15 * c, y - .2, z + 1.15 * s), (1.15 * c, y + .2, z + 1.15 * s)], .07, "white", 4, 1, caps=False))
    parts.append(cyl(.5, .12, (0, y - .32, z), "yellow", 12, .04, 1, (90, 0, 0)))
    join(name, parts)
    blades = [cyl(.42, .24, (0, y, z), "white", 10, 0, 1, (90, 0, 0))]
    for i in range(3):
        blades.append(move(rbox((.52, .07, .78), (0, 0, .58), "sky", .03, 1, (0, 0, 24), top=(1.35, 1)), (0, y, z), (0, 120 * i, 0)))
    join(name + "_Blades", blades, pivot=(0, y, z))
    finish(name)


def bench():
    name = "Prop_ClinicBench"  # waiting seats back to back: 6 wide, 4 deep, 2.5 tall, so throws go over
    begin(name)
    parts = [rbox((5.7, .3, .2), (0, 0, .55), "steel", .06, 1)]
    for x in (-2.2, 2.2):
        parts += [rbox((.28, 3.1, .2), (x, 0, .55), "steel", .06, 1)]
        for s in (-1, 1):
            parts.append(rbox((.34, .34, .48), (x, s * 1.35, .24), "steeldark", .08, 1))
    for s in (-1, 1):
        for i, color in enumerate(("sky", "yellow", "lilac") if s < 0 else ("lilac", "sky", "yellow")):
            x = (i - 1) * 1.95
            parts.append(rbox((1.75, 1.5, .4), (x, s * 1.15, .84), color, .16, 1))
            parts.append(rbox((1.75, .36, 1.45), (x, s * .3, 1.72), color, .14, 1, (s * 7, 0, 0)))
    join(name, parts)
    finish(name)


if __name__ == "__main__":
    only = export_asset.cli_args()
    for key, make in dict(plant=plant, flowers=flowers, clock=clock, board=board, posters=posters, giraffe=giraffe, shelf=shelf, fan=fan, bench=bench).items():
        if not only or key in only:
            make()
