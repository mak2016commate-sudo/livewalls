#!/usr/bin/env python3
"""
Generates original, procedural wallpaper artwork and the app icon for LiveWalls.
Everything here is synthesized with cairo — no photos or third-party artwork.
Run: python3 scripts/generate_wallpapers.py
Outputs PNGs into LiveWalls/Assets.xcassets/<name>.imageset/
"""
import math
import os
import random

import cairocffi as cairo

W, H = 1080, 2340
ICON = 1024

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ASSETS = os.path.join(ROOT, "LiveWalls", "Assets.xcassets")


def new_surface(w, h):
    surface = cairo.ImageSurface(cairo.FORMAT_ARGB32, w, h)
    return surface, cairo.Context(surface)


def lerp(a, b, t):
    return a + (b - a) * t


def set_rgb(ctx, hexcolor, alpha=1.0):
    hexcolor = hexcolor.lstrip("#")
    r = int(hexcolor[0:2], 16) / 255
    g = int(hexcolor[2:4], 16) / 255
    b = int(hexcolor[4:6], 16) / 255
    ctx.set_source_rgba(r, g, b, alpha)


def vertical_gradient(ctx, w, h, stops):
    grad = cairo.LinearGradient(0, 0, 0, h)
    for offset, hexcolor, alpha in stops:
        hexcolor = hexcolor.lstrip("#")
        r = int(hexcolor[0:2], 16) / 255
        g = int(hexcolor[2:4], 16) / 255
        b = int(hexcolor[4:6], 16) / 255
        grad.add_color_stop_rgba(offset, r, g, b, alpha)
    ctx.set_source(grad)
    ctx.rectangle(0, 0, w, h)
    ctx.fill()


def radial_glow(ctx, cx, cy, radius, hexcolor, alpha=0.5):
    grad = cairo.RadialGradient(cx, cy, 0, cx, cy, radius)
    hexcolor = hexcolor.lstrip("#")
    r = int(hexcolor[0:2], 16) / 255
    g = int(hexcolor[2:4], 16) / 255
    b = int(hexcolor[4:6], 16) / 255
    grad.add_color_stop_rgba(0, r, g, b, alpha)
    grad.add_color_stop_rgba(1, r, g, b, 0)
    ctx.set_source(grad)
    ctx.rectangle(cx - radius, cy - radius, radius * 2, radius * 2)
    ctx.fill()


def save(surface, name):
    imageset = os.path.join(ASSETS, f"{name}.imageset")
    os.makedirs(imageset, exist_ok=True)
    png_path = os.path.join(imageset, f"{name}.png")
    surface.write_to_png(png_path)
    contents = f"""{{
  "images" : [
    {{
      "filename" : "{name}.png",
      "idiom" : "universal",
      "scale" : "1x"
    }}
  ],
  "info" : {{
    "author" : "xcode",
    "version" : 1
  }}
}}
"""
    with open(os.path.join(imageset, "Contents.json"), "w") as f:
        f.write(contents)
    print(f"wrote {png_path}")


def wave_path(ctx, w, h, base_y, amplitude, wavelength, phase):
    ctx.move_to(0, base_y + amplitude * math.sin(phase))
    steps = 40
    for i in range(1, steps + 1):
        x = w * i / steps
        y = base_y + amplitude * math.sin(phase + x / wavelength)
        ctx.line_to(x, y)
    ctx.line_to(w, h)
    ctx.line_to(0, h)
    ctx.close_path()


# ---------------------------------------------------------------- designs ---

def aurora_violet():
    surface, ctx = new_surface(W, H)
    vertical_gradient(ctx, W, H, [
        (0.0, "#05030c", 1), (0.45, "#160a2e", 1), (1.0, "#01010a", 1)
    ])
    rnd = random.Random(1)
    bands = [
        ("#8a5cf6", 0.30, 0.30, 520),
        ("#4fd1c5", 0.22, 0.55, 460),
        ("#f472b6", 0.16, 0.40, 500),
    ]
    for hexcolor, alpha, y_frac, wl in bands:
        ctx.save()
        wave_path(ctx, W, H, H * y_frac, 160, wl, rnd.uniform(0, 6))
        set_rgb(ctx, hexcolor, alpha)
        ctx.fill()
        ctx.restore()
    radial_glow(ctx, W * 0.5, H * 0.15, W * 0.9, "#bda6ff", 0.25)
    rnd = random.Random(7)
    for _ in range(120):
        x, y = rnd.uniform(0, W), rnd.uniform(0, H * 0.6)
        r = rnd.uniform(0.6, 2.0)
        set_rgb(ctx, "#ffffff", rnd.uniform(0.2, 0.8))
        ctx.arc(x, y, r, 0, 2 * math.pi)
        ctx.fill()
    save(surface, "wall_aurora_violet")


def midnight_gold():
    surface, ctx = new_surface(W, H)
    vertical_gradient(ctx, W, H, [(0.0, "#07060a", 1), (1.0, "#000000", 1)])
    ctx.save()
    ctx.translate(W * 0.5, H * 0.5)
    ctx.rotate(-0.35)
    ctx.translate(-W * 0.5, -H * 0.5)
    for i in range(14):
        y = i * 220 - 300
        set_rgb(ctx, "#d6ab5c", 0.05 + 0.02 * (i % 3))
        ctx.set_line_width(2)
        ctx.move_to(-400, y)
        ctx.line_to(W + 400, y)
        ctx.stroke()
    ctx.restore()
    radial_glow(ctx, W * 0.78, H * 0.22, W * 0.65, "#e8c073", 0.35)
    radial_glow(ctx, W * 0.15, H * 0.85, W * 0.55, "#8a6a2b", 0.20)
    save(surface, "wall_midnight_gold")


def neon_wave():
    surface, ctx = new_surface(W, H)
    vertical_gradient(ctx, W, H, [(0.0, "#050814", 1), (1.0, "#010103", 1)])
    rnd = random.Random(3)
    for idx, (hexcolor, y_frac) in enumerate([("#38bdf8", 0.35), ("#f472b6", 0.52), ("#a855f7", 0.68)]):
        ctx.save()
        ctx.set_line_width(6)
        set_rgb(ctx, hexcolor, 0.85)
        ctx.move_to(0, H * y_frac)
        steps = 60
        for i in range(1, steps + 1):
            x = W * i / steps
            y = H * y_frac + 120 * math.sin(i / 4.0 + idx * 2) * math.exp(-i / 90)
            ctx.line_to(x, y)
        ctx.stroke()
        ctx.restore()
    radial_glow(ctx, W * 0.5, H * 0.5, W * 1.1, "#1e293b", 0.5)
    save(surface, "wall_neon_wave")


def galaxy_dust():
    surface, ctx = new_surface(W, H)
    vertical_gradient(ctx, W, H, [(0.0, "#020018", 1), (0.5, "#0c0330", 1), (1.0, "#000000", 1)])
    radial_glow(ctx, W * 0.65, H * 0.30, W * 0.9, "#6d28d9", 0.4)
    radial_glow(ctx, W * 0.25, H * 0.65, W * 0.7, "#1d4ed8", 0.3)
    rnd = random.Random(11)
    for _ in range(260):
        x, y = rnd.uniform(0, W), rnd.uniform(0, H)
        r = rnd.uniform(0.5, 2.2)
        set_rgb(ctx, "#ffffff", rnd.uniform(0.15, 0.9))
        ctx.arc(x, y, r, 0, 2 * math.pi)
        ctx.fill()
    for _ in range(6):
        x, y = rnd.uniform(0, W), rnd.uniform(0, H)
        r = rnd.uniform(3, 5)
        set_rgb(ctx, "#c4b5fd", 0.9)
        ctx.arc(x, y, r, 0, 2 * math.pi)
        ctx.fill()
        set_rgb(ctx, "#c4b5fd", 0.25)
        ctx.arc(x, y, r * 3, 0, 2 * math.pi)
        ctx.fill()
    save(surface, "wall_galaxy_dust")


def mono_lines():
    surface, ctx = new_surface(W, H)
    vertical_gradient(ctx, W, H, [(0.0, "#111111", 1), (1.0, "#000000", 1)])
    rnd = random.Random(5)
    for i in range(46):
        y = i * (H / 46.0)
        set_rgb(ctx, "#ffffff", 0.05 + 0.04 * ((i * 7) % 5))
        ctx.set_line_width(1.4)
        ctx.move_to(0, y)
        ctx.curve_to(W * 0.3, y + rnd.uniform(-40, 40), W * 0.7, y + rnd.uniform(-40, 40), W, y)
        ctx.stroke()
    radial_glow(ctx, W * 0.5, H * 0.4, W * 0.7, "#ffffff", 0.06)
    save(surface, "wall_mono_lines")


def sunset_glass():
    surface, ctx = new_surface(W, H)
    vertical_gradient(ctx, W, H, [
        (0.0, "#2b1055", 1), (0.45, "#8c2f6b", 1), (0.75, "#e5633f", 1), (1.0, "#f9a94b", 1)
    ])
    rnd = random.Random(9)
    for _ in range(9):
        cx, cy = rnd.uniform(0, W), rnd.uniform(0, H)
        r = rnd.uniform(90, 230)
        grad = cairo.RadialGradient(cx - r * 0.3, cy - r * 0.3, 0, cx, cy, r)
        grad.add_color_stop_rgba(0, 1, 1, 1, 0.22)
        grad.add_color_stop_rgba(0.6, 1, 1, 1, 0.07)
        grad.add_color_stop_rgba(1, 1, 1, 1, 0.0)
        ctx.set_source(grad)
        ctx.arc(cx, cy, r, 0, 2 * math.pi)
        ctx.fill()
        ctx.set_line_width(1.5)
        set_rgb(ctx, "#ffffff", 0.18)
        ctx.arc(cx, cy, r, 0, 2 * math.pi)
        ctx.stroke()
    save(surface, "wall_sunset_glass")


def emerald_flow():
    surface, ctx = new_surface(W, H)
    vertical_gradient(ctx, W, H, [(0.0, "#021913", 1), (0.6, "#043d2e", 1), (1.0, "#000000", 1)])
    rnd = random.Random(13)
    for idx in range(5):
        ctx.save()
        y0 = H * (0.15 + idx * 0.18)
        wave_path(ctx, W, H, y0, 90, rnd.uniform(380, 520), rnd.uniform(0, 6))
        set_rgb(ctx, "#10b981", 0.10 + idx * 0.03)
        ctx.fill()
        ctx.restore()
    radial_glow(ctx, W * 0.2, H * 0.1, W * 0.8, "#34d399", 0.18)
    save(surface, "wall_emerald_flow")


def ice_crystal():
    surface, ctx = new_surface(W, H)
    vertical_gradient(ctx, W, H, [(0.0, "#0a1a2e", 1), (0.6, "#13293d", 1), (1.0, "#02060c", 1)])
    rnd = random.Random(17)

    def facet(cx, cy, size, rot, alpha):
        ctx.save()
        ctx.translate(cx, cy)
        ctx.rotate(rot)
        ctx.move_to(0, -size)
        for k in range(6):
            a = -math.pi / 2 + k * math.pi / 3
            ctx.line_to(size * math.cos(a), size * math.sin(a))
        ctx.close_path()
        set_rgb(ctx, "#bfe7ff", alpha)
        ctx.fill_preserve()
        set_rgb(ctx, "#ffffff", alpha * 1.3)
        ctx.set_line_width(1.2)
        ctx.stroke()
        ctx.restore()

    for _ in range(22):
        facet(rnd.uniform(0, W), rnd.uniform(0, H), rnd.uniform(30, 120), rnd.uniform(0, math.pi), rnd.uniform(0.04, 0.12))
    radial_glow(ctx, W * 0.5, H * 0.08, W * 0.9, "#eaf6ff", 0.22)
    save(surface, "wall_ice_crystal")


def app_icon():
    surface, ctx = new_surface(ICON, ICON)
    vertical_gradient(ctx, ICON, ICON, [(0.0, "#140a2e", 1), (0.55, "#201046", 1), (1.0, "#05030c", 1)])
    radial_glow(ctx, ICON * 0.72, ICON * 0.22, ICON * 0.85, "#8a5cf6", 0.55)
    radial_glow(ctx, ICON * 0.2, ICON * 0.85, ICON * 0.7, "#38bdf8", 0.35)

    # soft snow dots
    rnd = random.Random(42)
    for _ in range(26):
        x, y = rnd.uniform(0, ICON), rnd.uniform(0, ICON * 0.7)
        r = rnd.uniform(3, 9)
        set_rgb(ctx, "#ffffff", rnd.uniform(0.35, 0.85))
        ctx.arc(x, y, r, 0, 2 * math.pi)
        ctx.fill()

    # simple glyph: a rounded "peak" shape to evoke a wallpaper/mountain horizon
    ctx.save()
    set_rgb(ctx, "#ffffff", 0.92)
    cx, cy = ICON * 0.5, ICON * 0.66
    ctx.move_to(cx - 230, cy + 140)
    ctx.line_to(cx - 60, cy - 150)
    ctx.curve_to(cx - 20, cy - 190, cx + 20, cy - 190, cx + 60, cy - 150)
    ctx.line_to(cx + 230, cy + 140)
    ctx.close_path()
    ctx.fill()
    set_rgb(ctx, "#201046", 0.9)
    ctx.move_to(cx - 10, cy - 60)
    ctx.line_to(cx + 60, cy + 40)
    ctx.line_to(cx - 90, cy + 40)
    ctx.close_path()
    ctx.fill()
    ctx.restore()

    save(surface, "AppIconGlyph")

    # Also export the plain 1024x1024 app-icon asset (no alpha allowed by iOS for AppIcon)
    icon_dir = os.path.join(ASSETS, "AppIcon.appiconset")
    os.makedirs(icon_dir, exist_ok=True)
    flat_surface, flat_ctx = new_surface(ICON, ICON)
    flat_ctx.set_source_surface(surface)
    flat_ctx.paint()
    flat_path = os.path.join(icon_dir, "AppIcon.png")
    flat_surface.write_to_png(flat_path)
    contents = """{
  "images" : [
    {
      "filename" : "AppIcon.png",
      "idiom" : "universal",
      "platform" : "ios",
      "size" : "1024x1024"
    }
  ],
  "info" : {
    "author" : "xcode",
    "version" : 1
  }
}
"""
    with open(os.path.join(icon_dir, "Contents.json"), "w") as f:
        f.write(contents)
    print(f"wrote {flat_path}")


def main():
    os.makedirs(ASSETS, exist_ok=True)
    aurora_violet()
    midnight_gold()
    neon_wave()
    galaxy_dust()
    mono_lines()
    sunset_glass()
    emerald_flow()
    ice_crystal()
    app_icon()


if __name__ == "__main__":
    main()
