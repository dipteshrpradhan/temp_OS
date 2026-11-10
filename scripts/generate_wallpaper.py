#!/usr/bin/env python3
"""
generate_wallpaper.py - Generates the ARENA OS Crimson & Obsidian 4K Desktop Wallpaper
Theme: Deep Obsidian Black (#06080C) with Crimson Red (#DC2626 & #EF4444) geometric lighting.
"""

from PIL import Image, ImageDraw, ImageFilter
from pathlib import Path

WALLPAPER_DIR = Path(__file__).resolve().parent.parent / "src" / "desktop" / "wallpaper"
WALLPAPER_DIR.mkdir(parents=True, exist_ok=True)

def create_crimson_wallpaper(width=3840, height=2160):
    img = Image.new("RGBA", (width, height), (6, 8, 12, 255)) # Deep Obsidian #06080C
    draw = ImageDraw.Draw(img)

    # 1. Atmospheric Crimson Ambient Bloom
    glow = Image.new("RGBA", (width, height), (0, 0, 0, 0))
    glow_draw = ImageDraw.Draw(glow)
    cx, cy = int(width * 0.5), int(height * 0.46)
    radius = int(height * 0.65)
    for r in range(radius, 0, -25):
        alpha = int(95 * (1.0 - (r / radius) ** 1.6))
        # Crimson gradient: (220, 38, 38) -> #DC2626
        glow_draw.ellipse([cx - r, cy - r, cx + r, cy + r], fill=(220, 38, 38, alpha))
    glow = glow.filter(ImageFilter.GaussianBlur(90))
    img.alpha_composite(glow)

    draw = ImageDraw.Draw(img)

    # 2. Geometric Perspective Cyber Grid (Crimson Neon)
    horizon = int(height * 0.65)
    for x in range(-500, width + 500, 110):
        draw.line([(width // 2, horizon - 160), (x, height)], fill=(239, 68, 68, 70), width=3)
    for y in range(horizon, height, 70):
        intensity = int(120 * ((y - horizon) / (height - horizon)))
        draw.line([(0, y), (width, y)], fill=(220, 38, 38, intensity), width=3)

    # 3. Monolithic ARENA OS Apex Symbol in Center
    scx, scy = width // 2, int(height * 0.44)
    size = 280

    # Crimson Outer Hex Shield
    hex_outer = [
        (scx, scy - size - 40),
        (scx + size + 35, scy - (size // 2) - 20),
        (scx + size + 35, scy + (size // 2) + 20),
        (scx, scy + size + 40),
        (scx - size - 35, scy + (size // 2) + 20),
        (scx - size - 35, scy - (size // 2) - 20)
    ]
    draw.polygon(hex_outer, outline=(239, 68, 68, 220), width=8)

    # Inner Obsidian Core
    hex_inner = [
        (scx, scy - size),
        (scx + size, scy - (size // 2)),
        (scx + size, scy + (size // 2)),
        (scx, scy + size),
        (scx - size, scy + (size // 2)),
        (scx - size, scy - (size // 2))
    ]
    draw.polygon(hex_inner, fill=(11, 14, 20, 240), outline=(220, 38, 38, 255), width=6)

    # Bold ARENA 'A' Glyph
    p1 = (scx, scy - int(size * 0.65))
    p2 = (scx - int(size * 0.55), scy + int(size * 0.60))
    p3 = (scx + int(size * 0.55), scy + int(size * 0.60))
    draw.line([p1, p2], fill=(255, 255, 255, 255), width=18)
    draw.line([p1, p3], fill=(255, 255, 255, 255), width=18)
    bar_y = scy + int(size * 0.15)
    draw.line([(scx - int(size * 0.35), bar_y), (scx + int(size * 0.35), bar_y)], fill=(239, 68, 68, 255), width=16)

    # 4. Cinematic Dark Vignette at Edges
    vignette = Image.new("RGBA", (width, height), (0, 0, 0, 0))
    vig_draw = ImageDraw.Draw(vignette)
    for y in range(0, height):
        for x in [0, width - 1]:
            pass
    # Soft corner darkener
    for r in range(0, int(height * 0.5), 10):
        alpha = int(180 * (1.0 - (r / (height * 0.5))))
        vig_draw.rectangle([0, 0, width, r], fill=(6, 8, 12, int(alpha * 0.8)))
        vig_draw.rectangle([0, height - r, width, height], fill=(6, 8, 12, int(alpha * 0.8)))
    vignette = vignette.filter(ImageFilter.GaussianBlur(50))
    img.alpha_composite(vignette)

    # Typography
    final_draw = ImageDraw.Draw(img)
    final_draw.text((scx - 170, scy + size + 70), "ARENA OS", fill=(255, 255, 255, 230), font_size=42)
    final_draw.text((scx - 145, scy + size + 125), "DESKTOP WORKSTATION", fill=(239, 68, 68, 230), font_size=20)

    target_path = WALLPAPER_DIR / "arena-crimson-4k.png"
    img.save(str(target_path), "PNG")
    print(f"[SUCCESS] Generated 4K Crimson Wallpaper: {target_path}")

if __name__ == "__main__":
    create_crimson_wallpaper()
