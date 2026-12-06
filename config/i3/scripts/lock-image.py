#!/usr/bin/env python3
"""lock-image.py <out.png> — render the lock screen background.

Blurred, darkened screenshot of every monitor, with (per monitor) a lock icon,
the date, "Locked at <time>", the user's name and an unlock hint. Shown by
lock-saver.sh while the screen is locked and nobody is typing.
"""
import datetime, os, pwd, subprocess, sys
from PIL import Image, ImageDraw, ImageFilter, ImageFont, ImageGrab

MAUVE, TEXT, SUB, DIM = (203, 166, 247), (205, 214, 244), (166, 173, 200), (108, 112, 134)

def font(pattern, size):
    path = subprocess.run(['fc-match', '-f', '%{file}', pattern], capture_output=True, text=True).stdout
    try:
        return ImageFont.truetype(path, size)
    except OSError:
        return ImageFont.load_default(size)

def monitors():
    """(x, y, w, h) of each connected monitor, from xrandr."""
    out = subprocess.run(['xrandr', '--listactivemonitors'], capture_output=True, text=True).stdout
    mons = []
    for line in out.splitlines()[1:]:
        geo = line.split()[2]                       # e.g. 1366/309x768/173+0+0
        w, rest = geo.split('/', 1)[0], geo.split('x', 1)[1]
        h = rest.split('/', 1)[0]
        x, y = rest.split('+')[1:3]
        mons.append((int(x), int(y), int(w), int(h)))
    return mons

def centered(draw, cx, y, text, fnt, fill):
    w = draw.textlength(text, font=fnt)
    draw.text((cx - w / 2, y), text, font=fnt, fill=fill)

def main(out):
    shot = ImageGrab.grab(xdisplay=None).convert('RGB')
    # cheap strong blur: shrink, blur, grow back
    small = shot.resize((shot.width // 8, shot.height // 8), Image.BILINEAR)
    bg = small.filter(ImageFilter.GaussianBlur(3)).resize(shot.size, Image.BICUBIC)
    bg = Image.blend(bg, Image.new('RGB', shot.size, (17, 17, 27)), 0.68)   # darken toward crust

    d = ImageDraw.Draw(bg)
    now = datetime.datetime.now()
    entry = pwd.getpwuid(os.getuid())
    name = entry.pw_gecos.split(',')[0] or entry.pw_name

    for x, y, w, h in monitors() or [(0, 0, *shot.size)]:
        cx, cy = x + w / 2, y + h / 2
        s = h / 768                                  # scale everything to the monitor height
        icon = font('JetBrainsMono Nerd Font Propo', int(54 * s))
        big = font('JetBrainsMono Nerd Font:style=Bold', int(30 * s))
        mid = font('JetBrainsMono Nerd Font:style=Bold', int(15 * s))
        small_f = font('JetBrainsMono Nerd Font', int(12 * s))

        top = cy - 130 * s                           # one centred group
        centered(d, cx, top, chr(0xF033E), icon, MAUVE)
        centered(d, cx, top + 80 * s, now.strftime('%A, %d %B'), big, TEXT)
        centered(d, cx, top + 124 * s, now.strftime('Locked at %I:%M %p'), mid, SUB)
        centered(d, cx, top + 190 * s, name, mid, TEXT)
        centered(d, cx, top + 218 * s, 'Start typing to unlock', small_f, DIM)

    bg.save(out, optimize=False, compress_level=1)

if __name__ == '__main__':
    main(sys.argv[1])
