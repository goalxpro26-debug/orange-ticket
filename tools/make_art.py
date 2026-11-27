#!/usr/bin/env python3
"""Orange Ticket - all art drawn in code with PIL. No AI images, no
downloads. Cold-colour gouache night street in Java: deep blue sky,
stars, pale moon, dark blue shop fronts, a cold grey-blue street, and
one big ORANGE night bus. Props hide the passengers: bin, bench,
kiosk, planter. Passengers in four coat colours, a cat, a fare
inspector, an orange ticket. Side view, 1136x640. PIL y is down.
"""
import math
import os
import random

from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
ART = os.path.join(os.path.dirname(HERE), "art")
os.makedirs(ART, exist_ok=True)

rng = random.Random(20261127)

OUT = (12, 20, 44, 255)
SKY_TOP = (8, 14, 36, 255)
SKY_BOT = (30, 48, 88, 255)
WHITE = (235, 238, 245, 255)
ORANGE = (255, 140, 30, 255)
ORANGE_D = (210, 100, 15, 255)
GOLD = (255, 205, 60, 255)


def save(img, name):
    p = os.path.join(ART, name)
    img.save(p, "PNG")
    print("wrote", p, img.size)


def circle(d, cx, cy, r, fill, outline=None, width=1):
    d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=fill,
              outline=outline, width=width)


def rrect(d, box, rad, fill, outline=None, width=1):
    d.rounded_rectangle(box, radius=rad, fill=fill, outline=outline, width=width)


def background():
    W, H = 1136, 640
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    for y in range(330):
        t = y / 330.0
        d.line([(0, y), (W, y)], fill=tuple(
            int(SKY_TOP[i] + (SKY_BOT[i] - SKY_TOP[i]) * t) for i in range(3)) + (255,))
    for _ in range(150):
        x = rng.randint(0, W - 1)
        y = rng.randint(0, 280)
        r = rng.choice((1, 1, 2))
        a = rng.randint(140, 255)
        circle(d, x, y, r, (220, 230, 255, a))
    circle(d, 990, 66, 48, (200, 215, 255, 55))
    circle(d, 990, 66, 34, (235, 240, 255, 255), OUT, 2)
    circle(d, 978, 56, 6, (200, 210, 235, 255))
    circle(d, 1002, 76, 4, (200, 210, 235, 255))
    # dark blue shop fronts along the street (PIL 180..330)
    for x0, w, h in ((0, 190, 150), (210, 170, 120), (400, 200, 150),
                     (620, 180, 110), (820, 160, 140), (1000, 136, 120)):
        d.rectangle([x0, 330 - h, x0 + w, 330], fill=(22, 32, 62, 255), outline=OUT, width=3)
        d.rectangle([x0, 330 - h, x0 + w, 330 - h + 14], fill=(16, 24, 48, 255), outline=OUT, width=2)
        for wx in range(x0 + 18, x0 + w - 30, 52):
            d.rectangle([wx, 330 - h + 34, wx + 34, 330 - h + 78],
                        fill=(140, 170, 220, 255), outline=OUT, width=2)
            d.line([(wx + 17, 330 - h + 34), (wx + 17, 330 - h + 78)], fill=OUT, width=2)
        d.rectangle([x0 + w // 2 - 16, 290, x0 + w // 2 + 16, 330],
                    fill=(40, 52, 84, 255), outline=OUT, width=3)
    # sidewalk band (PIL 330..400) and street (400..640)
    d.rectangle([0, 330, W, 400], fill=(52, 62, 88, 255), outline=OUT, width=3)
    d.rectangle([0, 330, W, 342], fill=(70, 80, 108, 255))
    d.rectangle([0, 400, W, 640], fill=(30, 36, 58, 255), outline=OUT, width=3)
    d.rectangle([0, 400, W, 410], fill=(44, 50, 74, 255))
    for x in range(20, W, 90):
        d.rectangle([x, 520, x + 48, 528], fill=(180, 190, 220, 255))
    # cold lamp posts
    for x in (120, 560, 1000):
        d.line([(x, 400), (x, 250)], fill=OUT, width=5)
        d.line([(x, 250), (x + 34, 250)], fill=OUT, width=4)
        circle(d, x + 38, 258, 12, (220, 230, 255, 255), OUT, 2)
        circle(d, x + 38, 258, 20, (190, 205, 255, 60))
    save(img, "background.png")


def bus():
    W, H = 380, 150
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    d.ellipse([16, 128, 364, 144], fill=(0, 0, 0, 90))
    rrect(d, [14, 18, 366, 122], 22, ORANGE, OUT, 4)
    d.rectangle([14, 96, 366, 104], fill=ORANGE_D)
    # windows: driver + passengers, cold blue glass
    for x in range(40, 330, 52):
        rrect(d, [x, 34, x + 40, 78], 6, (150, 190, 235, 255), OUT, 3)
    # driver window slightly darker
    rrect(d, [40, 34, 80, 78], 6, (110, 155, 210, 255), OUT, 3)
    # door in the middle (the boarding door)
    rrect(d, [196, 30, 248, 122], 6, (255, 175, 70, 255), OUT, 3)
    d.line([(222, 30), (222, 122)], fill=OUT, width=3)
    circle(d, 210, 78, 5, OUT)
    circle(d, 234, 78, 5, OUT)
    # headlights + grille
    circle(d, 352, 104, 10, (255, 240, 180, 255), OUT, 2)
    circle(d, 28, 104, 10, (255, 240, 180, 255), OUT, 2)
    # wheels
    for cx in (90, 300):
        circle(d, cx, 124, 16, (30, 32, 44, 255), OUT, 3)
        circle(d, cx, 124, 7, (200, 205, 215, 255), OUT, 2)
    # route sign
    rrect(d, [150, 4, 230, 18], 4, (20, 26, 50, 255), OUT, 2)
    save(img, "bus.png")


def prop_bin():
    W, H = 130, 150
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    d.ellipse([14, 132, 116, 144], fill=(0, 0, 0, 90))
    rrect(d, [28, 30, 102, 134], 10, (58, 74, 96, 255), OUT, 4)
    rrect(d, [22, 18, 108, 38], 8, (44, 58, 78, 255), OUT, 4)
    d.line([(28, 66), (102, 66)], fill=(38, 50, 68, 255), width=4)
    d.line([(28, 100), (102, 100)], fill=(38, 50, 68, 255), width=4)
    save(img, "prop_bin.png")


def prop_bench():
    W, H = 150, 150
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    d.ellipse([10, 132, 140, 144], fill=(0, 0, 0, 90))
    d.rectangle([16, 62, 134, 78], fill=(96, 76, 56, 255), outline=OUT, width=3)
    d.rectangle([16, 86, 134, 100], fill=(112, 90, 66, 255), outline=OUT, width=3)
    d.rectangle([22, 100, 32, 134], fill=(50, 54, 66, 255), outline=OUT, width=3)
    d.rectangle([118, 100, 128, 134], fill=(50, 54, 66, 255), outline=OUT, width=3)
    d.rectangle([22, 30, 32, 62], fill=(50, 54, 66, 255), outline=OUT, width=3)
    d.rectangle([118, 30, 128, 62], fill=(50, 54, 66, 255), outline=OUT, width=3)
    save(img, "prop_bench.png")


def prop_kiosk():
    W, H = 150, 170
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    d.ellipse([12, 152, 138, 164], fill=(0, 0, 0, 90))
    d.polygon([(8, 44), (75, 12), (142, 44)], fill=(210, 100, 15, 255), outline=OUT)
    d.rectangle([20, 44, 130, 154], fill=(66, 84, 116, 255), outline=OUT, width=4)
    d.rectangle([34, 62, 116, 106], fill=(150, 190, 235, 255), outline=OUT, width=3)
    d.line([(34, 84), (116, 84)], fill=OUT, width=2)
    d.rectangle([56, 118, 94, 154], fill=(40, 50, 70, 255), outline=OUT, width=3)
    save(img, "prop_kiosk.png")


def prop_planter():
    W, H = 140, 150
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    d.ellipse([14, 132, 126, 144], fill=(0, 0, 0, 90))
    d.polygon([(30, 70), (110, 70), (100, 134), (40, 134)],
              fill=(150, 90, 55, 255), outline=OUT)
    d.rectangle([24, 62, 116, 74], fill=(120, 68, 40, 255), outline=OUT, width=3)
    for cx, cy, r in ((45, 44, 20), (70, 34, 24), (96, 46, 18)):
        circle(d, cx, cy, r, (52, 96, 62, 255), OUT, 2)
    circle(d, 70, 30, 10, (70, 120, 78, 255), OUT, 2)
    save(img, "prop_planter.png")


def passenger(coat, name):
    W, H = 110, 150
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    d.ellipse([14, 134, 96, 144], fill=(0, 0, 0, 90))
    # legs
    d.rectangle([42, 104, 52, 134], fill=(30, 34, 48, 255), outline=OUT, width=2)
    d.rectangle([58, 104, 68, 134], fill=(30, 34, 48, 255), outline=OUT, width=2)
    # coat body
    rrect(d, [28, 52, 82, 110], 14, coat, OUT, 3)
    d.line([(55, 56), (55, 108)], fill=OUT, width=2)
    # arms
    d.rectangle([20, 58, 30, 96], fill=coat, outline=OUT, width=2)
    d.rectangle([80, 58, 90, 96], fill=coat, outline=OUT, width=2)
    # head + hair
    circle(d, 55, 36, 18, (235, 200, 170, 255), OUT, 3)
    d.arc([37, 18, 73, 44], 180, 360, fill=(40, 32, 28, 255), width=8)
    circle(d, 48, 36, 2, OUT)
    circle(d, 62, 36, 2, OUT)
    d.arc([48, 40, 62, 50], 0, 180, fill=OUT, width=2)
    save(img, name)


def cat():
    W, H = 110, 120
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    d.ellipse([12, 102, 98, 112], fill=(0, 0, 0, 90))
    d.ellipse([22, 58, 88, 104], fill=(70, 72, 84, 255), outline=OUT, width=3)
    circle(d, 74, 44, 20, (70, 72, 84, 255), OUT, 3)
    d.polygon([(60, 30), (66, 14), (74, 28)], fill=(70, 72, 84, 255), outline=OUT)
    d.polygon([(78, 28), (88, 14), (92, 30)], fill=(70, 72, 84, 255), outline=OUT)
    circle(d, 68, 42, 2, OUT)
    circle(d, 80, 42, 2, OUT)
    d.arc([86, 58, 104, 78], 270, 90, fill=OUT, width=5)
    d.line([(88, 60), (98, 44)], fill=OUT, width=4)
    save(img, "cat.png")


def inspector():
    W, H = 110, 150
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    d.ellipse([14, 134, 96, 144], fill=(0, 0, 0, 90))
    d.rectangle([42, 104, 52, 134], fill=(24, 26, 36, 255), outline=OUT, width=2)
    d.rectangle([58, 104, 68, 134], fill=(24, 26, 36, 255), outline=OUT, width=2)
    rrect(d, [28, 52, 82, 110], 14, (36, 40, 54, 255), OUT, 3)
    rrect(d, [48, 66, 62, 80], 3, GOLD, OUT, 2)
    d.rectangle([20, 58, 30, 96], fill=(36, 40, 54, 255), outline=OUT, width=2)
    d.rectangle([80, 58, 90, 96], fill=(36, 40, 54, 255), outline=OUT, width=2)
    circle(d, 55, 36, 18, (225, 195, 168, 255), OUT, 3)
    d.rectangle([34, 14, 76, 24], fill=(24, 26, 36, 255), outline=OUT, width=2)
    d.rectangle([30, 22, 80, 28], fill=(24, 26, 36, 255), outline=OUT, width=2)
    circle(d, 48, 36, 2, OUT)
    circle(d, 62, 36, 2, OUT)
    save(img, "inspector.png")


def ticket():
    W, H = 90, 60
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    rrect(d, [6, 10, 84, 50], 6, ORANGE, OUT, 3)
    d.line([(20, 10), (20, 50)], fill=OUT, width=2)
    for y in (20, 30, 40):
        d.line([(30, y), (74, y)], fill=(255, 255, 255, 255), width=3)
    save(img, "ticket.png")


def clock():
    W, H = 90, 90
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    circle(d, 45, 45, 40, (240, 238, 228, 255), OUT, 4)
    for k in range(12):
        a = math.radians(k * 30)
        x1 = 45 + 32 * math.cos(a)
        y1 = 45 + 32 * math.sin(a)
        x2 = 45 + 37 * math.cos(a)
        y2 = 45 + 37 * math.sin(a)
        d.line([(x1, y1), (x2, y2)], fill=OUT, width=3)
    d.line([(45, 45), (45, 22)], fill=OUT, width=4)
    d.line([(45, 45), (62, 52)], fill=OUT, width=4)
    circle(d, 45, 45, 5, (200, 50, 40, 255), OUT, 2)
    save(img, "clock.png")


def star():
    W, H = 90, 90
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    cx, cy, r1, r2 = 45, 45, 40, 17
    pts = []
    for k in range(10):
        r = r1 if k % 2 == 0 else r2
        a = -math.pi / 2 + k * math.pi / 5
        pts.append((cx + r * math.cos(a), cy + r * math.sin(a)))
    d.polygon(pts, fill=GOLD, outline=OUT)
    save(img, "star.png")


def lock():
    W, H = 60, 80
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    d.arc([14, 6, 46, 40], 180, 360, fill=OUT, width=7)
    rrect(d, [8, 34, 52, 74], 6, (120, 120, 130, 255), OUT, 3)
    circle(d, 30, 52, 6, (40, 40, 44, 255))
    d.rectangle([27, 52, 33, 64], fill=(40, 40, 44, 255))
    save(img, "lock.png")


def particle():
    W, H = 32, 32
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    circle(d, 16, 16, 13, (255, 255, 255, 255))
    circle(d, 16, 16, 7, (255, 240, 180, 255))
    save(img, "particle.png")


background()
bus()
prop_bin()
prop_bench()
prop_kiosk()
prop_planter()
passenger((255, 140, 30, 255), "pass_orange.png")
passenger((70, 110, 180, 255), "pass_blue.png")
passenger((120, 124, 134, 255), "pass_grey.png")
passenger((70, 140, 90, 255), "pass_green.png")
cat()
inspector()
ticket()
clock()
star()
lock()
particle()
print("art done")
