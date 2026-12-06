#!/usr/bin/env python3
"""make-wallpaper.py <out.jpg> [seed] — procedural galaxy wallpaper in Catppuccin Mocha.

Layers, back to front: deep-space gradient, a diagonal nebula band (fractal noise in
mauve / blue / pink), a tilted spiral galaxy with a warm core, a star field with a few
glowing stars, and a soft vignette. Pure Pillow, no numpy. Same seed → same image.
"""
import math
import random
import sys

from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageOps

W, H = 2560, 1440
CRUST, MANTLE, BASE = (17, 17, 27), (24, 24, 37), (30, 30, 46)
MAUVE, BLUE, PINK, LAVENDER = (203, 166, 247), (137, 180, 250), (245, 194, 231), (180, 190, 254)
SAPPHIRE, PEACH, ROSEWATER, TEXT = (116, 199, 236), (250, 179, 135), (245, 224, 220), (205, 214, 244)


def smooth_noise(scale, seed):
    """Value noise: random grid at 1/scale resolution, blown up smoothly."""
    random.seed(seed)
    w, h = max(2, W // scale), max(2, H // scale)
    small = Image.new('L', (w, h))
    small.putdata([random.randint(0, 255) for _ in range(w * h)])
    return small.resize((W, H), Image.BICUBIC).filter(ImageFilter.GaussianBlur(scale / 3))


def fractal_noise(seed, octaves=((480, 0.45), (220, 0.28), (96, 0.17), (40, 0.10))):
    out = Image.new('L', (W, H), 0)
    for i, (scale, weight) in enumerate(octaves):
        layer = smooth_noise(scale, seed * 31 + i).point(lambda v, w=weight: v * w)
        out = ImageChops.add(out, layer)
    return ImageOps.autocontrast(out)


def band_mask(angle_deg, width, offset=0.0):
    """Soft diagonal band (like the Milky Way) across the image."""
    m = Image.new('L', (W, H))
    px = m.load()
    a = math.radians(angle_deg)
    nx, ny = -math.sin(a), math.cos(a)
    cx, cy = W / 2, H / 2 + offset * H
    step = 4                                  # compute coarse, then smooth
    small = Image.new('L', (W // step, H // step))
    sp = small.load()
    for y in range(0, H, step):
        for x in range(0, W, step):
            d = abs((x - cx) * nx + (y - cy) * ny) / (width * H)
            sp[x // step, y // step] = int(255 * math.exp(-d * d * 2.2))
    return small.resize((W, H), Image.BICUBIC)


def tint(mask, color):
    return ImageOps.colorize(mask, (0, 0, 0), color)


def screen(a, b):
    return ImageChops.screen(a, b)


def background():
    g = Image.linear_gradient('L').resize((W, H))            # top → bottom, no seams
    return ImageOps.colorize(g, CRUST, BASE)


def nebula(seed):
    band = band_mask(-24, 0.30, offset=0.06)
    wide = band_mask(-24, 0.55, offset=0.06)
    n1, n2, n3 = fractal_noise(seed), fractal_noise(seed + 7), fractal_noise(seed + 13)
    # contrast curve: thin wisps where noise is high, nothing where it is low
    c1 = ImageChops.multiply(n1.point(lambda v: int(min(255, max(0, v - 105) ** 1.35 * 0.55))), band)
    c2 = ImageChops.multiply(n2.point(lambda v: int(min(255, max(0, v - 115) ** 1.35 * 0.55))), band)
    c3 = ImageChops.multiply(n3.point(lambda v: int(min(255, max(0, v - 140) ** 1.4 * 0.6))), band)
    haze = ImageChops.multiply(n1.point(lambda v: v // 3), wide)
    layer = tint(haze.point(lambda v: v * 0.5), BLUE)
    layer = screen(layer, tint(c1.point(lambda v: v * 0.75), MAUVE))
    layer = screen(layer, tint(c2.point(lambda v: v * 0.60), BLUE))
    layer = screen(layer, tint(c3.point(lambda v: v * 0.55), PINK))
    return layer.filter(ImageFilter.GaussianBlur(2))


def galaxy(seed, cx, cy, radius, tilt=0.40, rot=-0.45, arms=2):
    """Spiral galaxy: particles on log-spiral arms, coloured by distance from the core."""
    random.seed(seed)
    zones = [Image.new('L', (W, H)) for _ in range(3)]     # inner / middle / outer arm
    draws = [ImageDraw.Draw(z) for z in zones]
    core = Image.new('L', (W, H)); dc = ImageDraw.Draw(core)
    b, r0 = 0.30, radius * 0.07                # log spiral r = r0·e^(bθ): tightness, start

    def place(r, theta):
        x, y = r * math.cos(theta), r * math.sin(theta) * tilt
        return (cx + x * math.cos(rot) - y * math.sin(rot), cy + x * math.sin(rot) + y * math.cos(rot))

    for _ in range(170000):
        k = random.randrange(arms)
        u = random.random() ** 0.85            # position along the arm
        r = r0 + (radius - r0) * u
        theta = math.log(r / r0) / b + k * 2 * math.pi / arms
        spread = 0.16 + 0.34 * u               # arms get fluffier further out
        r *= 1 + random.gauss(0, spread * 0.22)
        theta += random.gauss(0, spread * 0.65)
        zone = 0 if u < 0.25 else 1 if u < 0.6 else 2
        v = int((40 + 160 * random.random() ** 2) * (1 - 0.55 * u))   # fade outward
        draws[zone].point(place(r, theta), fill=v)
    for _ in range(9000):                      # faint disc between the arms
        r = radius * random.random() ** 0.6
        draws[1].point(place(r, random.random() * 2 * math.pi), fill=int(30 + 40 * random.random()))
    knots = Image.new('L', (W, H)); dk = ImageDraw.Draw(knots)
    for _ in range(70):                        # pink star-forming knots along the arms
        k = random.randrange(arms)
        u = 0.25 + 0.65 * random.random()
        r = r0 + (radius - r0) * u
        theta = math.log(r / r0) / b + k * 2 * math.pi / arms + random.gauss(0, 0.12)
        kx, ky = place(r, theta)
        for _ in range(40):
            dk.point((kx + random.gauss(0, 3), ky + random.gauss(0, 2)), fill=int(90 + 120 * random.random()))
    for _ in range(30000):                     # bulge
        r = abs(random.gauss(0, radius * 0.08))
        dc.point(place(r, random.random() * 2 * math.pi), fill=int(120 + 135 * random.random()))

    def glow(m, gain):
        return screen(m.filter(ImageFilter.GaussianBlur(1.2)),
                      m.filter(ImageFilter.GaussianBlur(10)).point(lambda v: min(255, int(v * gain))))
    out = tint(glow(zones[0], 2.2), LAVENDER)
    out = screen(out, tint(glow(zones[1], 2.0), BLUE))
    out = screen(out, tint(glow(zones[2], 1.6), MAUVE))
    out = screen(out, tint(zones[2].filter(ImageFilter.GaussianBlur(28)).point(lambda v: min(255, v * 2)), PINK))
    out = screen(out, tint(glow(knots, 1.8), PINK))
    core_glow = screen(core.filter(ImageFilter.GaussianBlur(2)),
                       core.filter(ImageFilter.GaussianBlur(22)).point(lambda v: min(255, v * 2)))
    out = screen(out, tint(core_glow.point(lambda v: int(v * 0.85)), PEACH))
    out = screen(out, tint(core.filter(ImageFilter.GaussianBlur(5)).point(lambda v: int(v * 0.8)), ROSEWATER))
    return out


def stars(seed, n=5200):
    random.seed(seed)
    small = Image.new('RGB', (W, H))
    d = ImageDraw.Draw(small)
    palette = [TEXT, TEXT, TEXT, LAVENDER, BLUE, SAPPHIRE, ROSEWATER, PEACH]
    for _ in range(n):
        x, y = random.random() * W, random.random() * H
        c = random.choice(palette)
        k = random.random() ** 2                # most stars faint, some bright
        col = tuple(int(v * (0.30 + 0.70 * k)) for v in c)
        if k > 0.75:
            d.rectangle((x, y, x + 1, y + 1), fill=col)   # a few slightly larger
        else:
            d.point((x, y), fill=col)
    glow = Image.new('RGB', (W, H))
    g = ImageDraw.Draw(glow)
    for _ in range(26):                         # a few bright stars with a glow + sparkle
        x, y = random.random() * W, random.random() * H
        c = random.choice([TEXT, LAVENDER, BLUE, PINK])
        r = random.uniform(1.2, 2.4)
        g.ellipse((x - r, y - r, x + r, y + r), fill=c)
        L = r * random.uniform(5, 9)
        dim = tuple(int(v * 0.5) for v in c)
        g.line((x - L, y, x + L, y), fill=dim, width=1)
        g.line((x, y - L, x, y + L), fill=dim, width=1)
    glow = screen(glow.filter(ImageFilter.GaussianBlur(1)), glow.filter(ImageFilter.GaussianBlur(6)))
    return screen(small, glow)


def vignette(img, strength=0.55):
    m = Image.radial_gradient('L').resize((W, H))       # 0 centre → 255 edge
    m = m.point(lambda v: int(min(255, max(0, (v - 90) * 1.6)) * strength))
    dark = Image.new('RGB', (W, H), CRUST)
    return Image.composite(dark, img, m)


def main(out, seed=42):
    img = background()
    img = screen(img, nebula(seed))
    img = screen(img, galaxy(seed, cx=W * 0.70, cy=H * 0.40, radius=H * 0.34))
    img = screen(img, stars(seed))
    img = vignette(img)
    img.save(out, quality=92, optimize=True, progressive=True)


if __name__ == '__main__':
    main(sys.argv[1], int(sys.argv[2]) if len(sys.argv) > 2 else 42)
